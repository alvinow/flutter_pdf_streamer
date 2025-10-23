import 'dart:js' as js;
import 'dart:html' as html;
import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';

/// Service for JavaScript interop communication with html_core PDF engine
///
/// Implements the html_core message bridge protocol for bidirectional
/// communication between Flutter Web and the html_core JavaScript engine.
class JsInteropService {
  static JsInteropService? _instance;
  static JsInteropService get instance => _instance ??= JsInteropService._();

  JsInteropService._();

  /// Message request ID counter for request-response correlation
  int _messageIdCounter = 0;

  /// Pending requests waiting for responses
  final Map<int, Completer<Map<String, dynamic>>> _pendingRequests = {};

  /// Event callback functions for JavaScript → Flutter communication
  final Map<String, Function> _eventCallbacks = {};

  /// Whether the html_core bridge is ready
  bool _isBridgeReady = false;

  /// Initialize the JavaScript interop service
  static void initialize() {
    instance._setupHtmlCoreBridge();
  }

  /// Set up the html_core JavaScript bridge for communication
  void _setupHtmlCoreBridge() {
    try {
      // Set up Flutter message handler that html_core expects
      js.context['flutter_handler'] = js.JsObject.jsify({
        'postMessage': js.JsFunction.withThis((thisArg, [message]) {
          _handleHtmlCoreMessage(message);
        }),
      });

      // Alternative message handlers for different platforms
      html.window.addEventListener('message', (html.Event event) {
        final messageEvent = event as html.MessageEvent;
        if (messageEvent.data != null &&
            (messageEvent.origin == 'null' || messageEvent.data['source'] == 'html_core')) {
          _handleHtmlCoreMessage(messageEvent.data);
        }
      });

      // Wait for html_core to signal it's ready
      _waitForBridgeReady();

      if (kDebugMode) {
        print('html_core bridge initialized, waiting for BRIDGE_READY signal');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing html_core bridge: $e');
      }
    }
  }

  /// Wait for html_core bridge ready signal
  void _waitForBridgeReady() {
    // Send ping to html_core to trigger BRIDGE_READY response
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_isBridgeReady) {
        timer.cancel();
        return;
      }

      // Send ping message to html_core
      _sendMessageToHtmlCore({
        'type': 'BRIDGE_PING',
        'payload': {},
        'id': _getNextMessageId(),
      });
    });
  }

  /// Handle incoming messages from html_core
  void _handleHtmlCoreMessage(dynamic messageData) {
    try {
      Map<String, dynamic> message;

      if (messageData is String) {
        message = jsonDecode(messageData);
      } else if (messageData is Map) {
        message = Map<String, dynamic>.from(messageData);
      } else {
        if (kDebugMode) {
          print('Invalid message format from html_core: $messageData');
        }
        return;
      }

      final String type = message['type'] ?? '';
      final Map<String, dynamic> payload = message['payload'] ?? {};
      final int? id = message['id'];

      if (kDebugMode) {
        print('Received html_core message: $type');
      }

      switch (type) {
        case 'BRIDGE_READY':
          _handleBridgeReady(payload);
          break;
        case 'RESPONSE':
          _handleResponse(id, payload);
          break;
        case 'PAGE_CHANGED':
          _handlePageChanged(payload);
          break;
        case 'ZOOM_CHANGED':
          _handleZoomChanged(payload);
          break;
        case 'SIDEBAR_TOGGLED':
          _handleSidebarToggled(payload);
          break;
        case 'PDF_LOADED':
          _handlePdfLoaded(payload);
          break;
        case 'PDF_LOAD_ERROR':
          _handlePdfLoadError(payload);
          break;
        case 'DOWNLOAD_REQUESTED':
          _handleDownloadRequested(payload);
          break;
        default:
          if (kDebugMode) {
            print('Unknown message type from html_core: $type');
          }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error handling html_core message: $e');
      }
    }
  }

  /// Message handlers for html_core events
  void _handleBridgeReady(Map<String, dynamic> payload) {
    _isBridgeReady = true;
    if (kDebugMode) {
      print('html_core bridge is ready! Version: ${payload['version']}');
    }
    _callEventCallback('onBridgeReady', payload);
  }

  void _handleResponse(int? id, Map<String, dynamic> payload) {
    if (id != null && _pendingRequests.containsKey(id)) {
      final completer = _pendingRequests.remove(id);
      completer?.complete(payload);
    }
  }

  void _handlePageChanged(Map<String, dynamic> payload) {
    _callEventCallback('onPageChanged', payload);
  }

  void _handleZoomChanged(Map<String, dynamic> payload) {
    _callEventCallback('onZoomChanged', payload);
  }

  void _handleSidebarToggled(Map<String, dynamic> payload) {
    _callEventCallback('onSidebarToggled', payload);
  }

  void _handlePdfLoaded(Map<String, dynamic> payload) {
    _callEventCallback('onPdfLoaded', payload);
  }

  void _handlePdfLoadError(Map<String, dynamic> payload) {
    _callEventCallback('onPdfLoadError', payload);
  }

  void _handleDownloadRequested(Map<String, dynamic> payload) {
    _callEventCallback('onDownloadRequested', payload);
  }

  /// Call an event callback if registered
  void _callEventCallback(String eventType, Map<String, dynamic> data) {
    final callback = _eventCallbacks[eventType];
    if (callback != null) {
      try {
        callback(data);
      } catch (e) {
        if (kDebugMode) {
          print('Error in event callback $eventType: $e');
        }
      }
    }
  }

  /// Register an event callback for html_core events
  void registerEventCallback(String eventType, Function callback) {
    _eventCallbacks[eventType] = callback;
  }

  /// Unregister an event callback
  void unregisterEventCallback(String eventType) {
    _eventCallbacks.remove(eventType);
  }

  /// Send a message to html_core and optionally wait for response
  Future<Map<String, dynamic>?> _sendMessageToHtmlCore(
    Map<String, dynamic> message, {
    bool waitForResponse = false,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    try {
      final messageJson = jsonEncode(message);

      // Try multiple methods to send message to html_core
      bool sent = false;

      // Method 1: flutter_inappwebview
      if (js.context.hasProperty('flutter_inappwebview')) {
        try {
          js.context['flutter_inappwebview'].callMethod('callHandler', [
            'jsToFlutter',
            messageJson,
          ]);
          sent = true;
        } catch (e) {
          if (kDebugMode) {
            print('flutter_inappwebview method failed: $e');
          }
        }
      }

      // Method 2: WebKit messageHandlers
      if (!sent && js.context.hasProperty('webkit')) {
        try {
          js.context['webkit']['messageHandlers']['jsToFlutter']
              .callMethod('postMessage', [messageJson]);
          sent = true;
        } catch (e) {
          if (kDebugMode) {
            print('WebKit messageHandlers method failed: $e');
          }
        }
      }

      // Method 3: Window postMessage
      if (!sent) {
        try {
          html.window.parent?.postMessage(message, '*');
          sent = true;
        } catch (e) {
          if (kDebugMode) {
            print('Window postMessage method failed: $e');
          }
        }
      }

      if (!sent) {
        if (kDebugMode) {
          print('Failed to send message to html_core: no communication method available');
        }
        return null;
      }

      // If waiting for response, set up completer
      if (waitForResponse && message['id'] != null) {
        final completer = Completer<Map<String, dynamic>>();
        _pendingRequests[message['id']] = completer;

        return completer.future.timeout(timeout);
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error sending message to html_core: $e');
      }
      return null;
    }
  }

  /// Get next message ID for request correlation
  int _getNextMessageId() {
    return ++_messageIdCounter;
  }

  /// Initialize the PDF viewer with configuration
  Future<bool> initializePdfViewer({
    required String apiBaseUrl,
    String theme = 'light',
    bool enableDebugLogging = false,
  }) async {
    try {
      if (!_isBridgeReady) {
        if (kDebugMode) {
          print('Bridge not ready, cannot initialize PDF viewer');
        }
        return false;
      }

      final response = await _sendMessageToHtmlCore({
        'type': 'INIT_VIEWER',
        'payload': {
          'apiBaseUrl': apiBaseUrl,
          'theme': theme,
          'enableDebugLogging': enableDebugLogging,
        },
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      if (response != null && response['success'] == true) {
        if (kDebugMode) {
          print('PDF viewer initialized successfully');
        }
        return true;
      }

      if (kDebugMode) {
        print('Failed to initialize PDF viewer: ${response?['error'] ?? 'Unknown error'}');
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing PDF viewer: $e');
      }
      return false;
    }
  }

  /// Load a PDF document by ID
  Future<bool> loadPdf(String pdfId) async {
    try {
      if (!_isBridgeReady) {
        if (kDebugMode) {
          print('Bridge not ready, cannot load PDF');
        }
        return false;
      }

      final response = await _sendMessageToHtmlCore({
        'type': 'LOAD_PDF',
        'payload': {'pdfId': pdfId},
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      return response != null && response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading PDF: $e');
      }
      return false;
    }
  }

  /// Set current page
  Future<bool> setCurrentPage(int page) async {
    try {
      if (!_isBridgeReady) return false;

      final response = await _sendMessageToHtmlCore({
        'type': 'SET_PAGE',
        'payload': {'page': page},
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      return response != null && response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Error setting current page: $e');
      }
      return false;
    }
  }

  /// Set zoom level
  Future<bool> setZoomLevel(double zoom) async {
    try {
      if (!_isBridgeReady) return false;

      final response = await _sendMessageToHtmlCore({
        'type': 'ZOOM_COMMAND',
        'payload': {
          'action': 'setZoom',
          'value': zoom,
        },
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      return response != null && response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Error setting zoom level: $e');
      }
      return false;
    }
  }

  /// Set zoom mode
  Future<bool> setZoomMode(String mode) async {
    try {
      if (!_isBridgeReady) return false;

      final response = await _sendMessageToHtmlCore({
        'type': 'ZOOM_COMMAND',
        'payload': {'action': mode},
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      return response != null && response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Error setting zoom mode: $e');
      }
      return false;
    }
  }

  /// Zoom in
  Future<bool> zoomIn() async => setZoomMode('zoomIn');

  /// Zoom out
  Future<bool> zoomOut() async => setZoomMode('zoomOut');

  /// Fit width
  Future<bool> fitWidth() async => setZoomMode('fitWidth');

  /// Fit page
  Future<bool> fitPage() async => setZoomMode('fitPage');

  /// Actual size
  Future<bool> actualSize() async => setZoomMode('actualSize');

  /// Toggle sidebar
  Future<bool> toggleSidebar({bool? open}) async {
    try {
      if (!_isBridgeReady) return false;

      final response = await _sendMessageToHtmlCore({
        'type': 'TOGGLE_SIDEBAR',
        'payload': open != null ? {'open': open} : {},
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      return response != null && response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Error toggling sidebar: $e');
      }
      return false;
    }
  }

  /// Set theme
  Future<bool> setTheme(String theme) async {
    try {
      if (!_isBridgeReady) return false;

      final response = await _sendMessageToHtmlCore({
        'type': 'SET_THEME',
        'payload': {'theme': theme},
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      return response != null && response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Error setting theme: $e');
      }
      return false;
    }
  }

  /// Get current PDF state
  Future<Map<String, dynamic>?> getCurrentState() async {
    try {
      if (!_isBridgeReady) return null;

      final response = await _sendMessageToHtmlCore({
        'type': 'GET_STATE',
        'payload': {},
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      return response?['state'];
    } catch (e) {
      if (kDebugMode) {
        print('Error getting current state: $e');
      }
      return null;
    }
  }

  /// Check if html_core bridge is ready
  bool get isBridgeReady => _isBridgeReady;

  /// Test connectivity to html_core
  bool testConnection() {
    try {
      // Test basic JavaScript connectivity
      final result = js.context.callMethod('eval', ['typeof window']);
      return result == 'object' && _isBridgeReady;
    } catch (e) {
      if (kDebugMode) {
        print('html_core connection test failed: $e');
      }
      return false;
    }
  }

  /// Send a ping to html_core to test the bridge
  Future<bool> pingBridge() async {
    try {
      final response = await _sendMessageToHtmlCore({
        'type': 'BRIDGE_PING',
        'payload': {},
        'id': _getNextMessageId(),
      }, waitForResponse: true);

      return response != null && response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Bridge ping failed: $e');
      }
      return false;
    }
  }

  /// Dispose of the service
  void dispose() {
    // Clear all pending requests
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.completeError('Service disposed');
      }
    }
    _pendingRequests.clear();

    // Clear event callbacks
    _eventCallbacks.clear();

    // Reset state
    _isBridgeReady = false;
    _messageIdCounter = 0;

    // Clean up JavaScript bridge
    try {
      if (js.context.hasProperty('flutter_handler')) {
        js.context.deleteProperty('flutter_handler');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error disposing html_core bridge: $e');
      }
    }
  }
}