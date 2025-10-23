import 'package:flutter/foundation.dart';
import '../models/pdf_metadata.dart';
import '../services/js_interop_service.dart';

/// State provider for PDF viewing functionality
///
/// Manages the state of PDF documents, viewing controls, and UI state
/// using the Provider pattern for reactive state management.
/// Integrates with html_core JavaScript PDF engine via JsInteropService.
class PdfStateProvider extends ChangeNotifier {
  // PDF Document State
  PdfMetadata? _metadata;
  String? _currentPdfId;
  int _currentPage = 1;
  int _totalPages = 0;
  bool _isLoading = false;
  String? _errorMessage;

  // UI State
  bool _sidebarOpen = false;
  bool _searchOpen = false;
  String _searchQuery = '';
  List<SearchResult> _searchResults = [];

  // Zoom State
  double _zoomLevel = 1.0;
  ZoomMode _zoomMode = ZoomMode.fitWidth;

  // html_core integration
  late final JsInteropService _jsInterop;
  bool _isInitialized = false;

  /// Constructor
  PdfStateProvider() {
    _jsInterop = JsInteropService.instance;
    _setupHtmlCoreCallbacks();
  }

  /// Set up html_core event callbacks
  void _setupHtmlCoreCallbacks() {
    _jsInterop.registerEventCallback('onBridgeReady', (data) {
      _isInitialized = true;
      if (kDebugMode) {
        print('html_core bridge ready');
      }
    });

    _jsInterop.registerEventCallback('onPdfLoaded', (data) {
      _handlePdfLoaded(data);
    });

    _jsInterop.registerEventCallback('onPdfLoadError', (data) {
      _handlePdfLoadError(data);
    });

    _jsInterop.registerEventCallback('onPageChanged', (data) {
      _handlePageChanged(data);
    });

    _jsInterop.registerEventCallback('onZoomChanged', (data) {
      _handleZoomChanged(data);
    });

    _jsInterop.registerEventCallback('onSidebarToggled', (data) {
      _handleSidebarToggled(data);
    });
  }

  /// Handle PDF loaded event from html_core
  void _handlePdfLoaded(Map<String, dynamic> data) {
    final metadata = data['metadata'] as Map<String, dynamic>?;
    if (metadata != null) {
      _metadata = PdfMetadata(
        pdfId: metadata['pdfId'] ?? _currentPdfId ?? '',
        filename: metadata['filename'] ?? 'document.pdf',
        totalPages: metadata['pageCount'] ?? 0,
        fileSize: metadata['fileSize'] ?? 0,
        uploadedAt: metadata['createdAt'] ?? DateTime.now().toIso8601String(),
      );
      _totalPages = _metadata!.totalPages;
      _currentPage = 1;
    }
    _setLoading(false);
    if (kDebugMode) {
      print('PDF loaded: ${_metadata?.filename}');
    }
  }

  /// Handle PDF load error event from html_core
  void _handlePdfLoadError(Map<String, dynamic> data) {
    _errorMessage = data['error'] ?? 'Failed to load PDF';
    _setLoading(false);
    if (kDebugMode) {
      print('PDF load error: $_errorMessage');
    }
  }

  /// Handle page changed event from html_core
  void _handlePageChanged(Map<String, dynamic> data) {
    final currentPage = data['currentPage'] as int?;
    final totalPages = data['totalPages'] as int?;

    if (currentPage != null) {
      _currentPage = currentPage;
    }
    if (totalPages != null) {
      _totalPages = totalPages;
    }
    notifyListeners();
  }

  /// Handle zoom changed event from html_core
  void _handleZoomChanged(Map<String, dynamic> data) {
    final zoomLevel = data['zoomLevel'] as double?;
    final zoomMode = data['zoomMode'] as String?;

    if (zoomLevel != null) {
      _zoomLevel = zoomLevel;
    }
    if (zoomMode != null) {
      _zoomMode = _parseZoomMode(zoomMode);
    }
    notifyListeners();
  }

  /// Handle sidebar toggled event from html_core
  void _handleSidebarToggled(Map<String, dynamic> data) {
    final isOpen = data['isOpen'] as bool?;
    if (isOpen != null) {
      _sidebarOpen = isOpen;
      notifyListeners();
    }
  }

  /// Parse zoom mode string to enum
  ZoomMode _parseZoomMode(String mode) {
    switch (mode) {
      case 'fitWidth':
        return ZoomMode.fitWidth;
      case 'fitPage':
        return ZoomMode.fitPage;
      case 'actualSize':
        return ZoomMode.actualSize;
      default:
        return ZoomMode.custom;
    }
  }

  // Getters
  PdfMetadata? get metadata => _metadata;
  String? get currentPdfId => _currentPdfId;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get sidebarOpen => _sidebarOpen;
  bool get searchOpen => _searchOpen;
  String get searchQuery => _searchQuery;
  List<SearchResult> get searchResults => _searchResults;
  double get zoomLevel => _zoomLevel;
  ZoomMode get zoomMode => _zoomMode;

  // Computed properties
  bool get isLoaded => _metadata != null && !_isLoading;
  String get filename => _metadata?.filename ?? '';
  String get zoomPercentage => '${(_zoomLevel * 100).round()}%';
  bool get canGoToPreviousPage => _currentPage > 1;
  bool get canGoToNextPage => _currentPage < _totalPages;

  /// Initialize html_core integration
  Future<bool> initializeHtmlCore() async {
    if (!_jsInterop.isBridgeReady) {
      if (kDebugMode) {
        print('html_core bridge not ready, cannot initialize');
      }
      return false;
    }

    try {
      final success = await _jsInterop.initializePdfViewer(
        apiBaseUrl: 'http://localhost:3001/api/pdf',
        theme: 'light',
        enableDebugLogging: true,
      );

      if (success) {
        _isInitialized = true;
        if (kDebugMode) {
          print('html_core PDF viewer initialized');
        }
      }

      return success;
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing html_core: $e');
      }
      return false;
    }
  }

  /// Load a PDF document by ID
  Future<void> loadPdf(String pdfId) async {
    _setLoading(true);
    _currentPdfId = pdfId;
    _errorMessage = null;

    try {
      if (!_isInitialized) {
        final initialized = await initializeHtmlCore();
        if (!initialized) {
          throw Exception('html_core not initialized');
        }
      }

      // Load PDF via html_core bridge
      final success = await _jsInterop.loadPdf(pdfId);
      if (!success) {
        throw Exception('Failed to load PDF via html_core');
      }

      // html_core will trigger onPdfLoaded event which updates state
      // Loading state will be cleared in _handlePdfLoaded
    } catch (e) {
      _errorMessage = 'Failed to load PDF: $e';
      _setLoading(false);
      if (kDebugMode) {
        print('Error loading PDF: $e');
      }
    }
  }

  /// Navigate to a specific page
  Future<void> setCurrentPage(int page) async {
    if (page >= 1 && page <= _totalPages) {
      if (_isInitialized) {
        await _jsInterop.setCurrentPage(page);
        // Page change will be handled by onPageChanged event
      } else {
        _currentPage = page;
        notifyListeners();
      }
    }
  }

  /// Navigate to the next page
  Future<void> nextPage() async {
    if (canGoToNextPage) {
      await setCurrentPage(_currentPage + 1);
    }
  }

  /// Navigate to the previous page
  Future<void> previousPage() async {
    if (canGoToPreviousPage) {
      await setCurrentPage(_currentPage - 1);
    }
  }

  /// Go to the first page
  Future<void> firstPage() async {
    await setCurrentPage(1);
  }

  /// Go to the last page
  Future<void> lastPage() async {
    await setCurrentPage(_totalPages);
  }

  /// Set zoom level
  Future<void> setZoomLevel(double zoom) async {
    final clampedZoom = zoom.clamp(0.1, 5.0);
    if (_isInitialized) {
      await _jsInterop.setZoomLevel(clampedZoom);
      // Zoom change will be handled by onZoomChanged event
    } else {
      _zoomLevel = clampedZoom;
      _zoomMode = ZoomMode.custom;
      notifyListeners();
    }
  }

  /// Zoom in
  Future<void> zoomIn() async {
    if (_isInitialized) {
      await _jsInterop.zoomIn();
    } else {
      await setZoomLevel(_zoomLevel * 1.2);
    }
  }

  /// Zoom out
  Future<void> zoomOut() async {
    if (_isInitialized) {
      await _jsInterop.zoomOut();
    } else {
      await setZoomLevel(_zoomLevel / 1.2);
    }
  }

  /// Set zoom mode
  Future<void> setZoomMode(ZoomMode mode) async {
    if (_isInitialized) {
      String modeString;
      switch (mode) {
        case ZoomMode.fitWidth:
          modeString = 'fitWidth';
          break;
        case ZoomMode.fitPage:
          modeString = 'fitPage';
          break;
        case ZoomMode.actualSize:
          modeString = 'actualSize';
          break;
        case ZoomMode.custom:
          // For custom, don't change mode in html_core
          return;
      }
      await _jsInterop.setZoomMode(modeString);
      // Zoom change will be handled by onZoomChanged event
    } else {
      _zoomMode = mode;

      // Set appropriate zoom level based on mode
      switch (mode) {
        case ZoomMode.fitWidth:
          _zoomLevel = 1.0; // Will be calculated based on container width
          break;
        case ZoomMode.fitPage:
          _zoomLevel = 0.8; // Will be calculated to fit entire page
          break;
        case ZoomMode.actualSize:
          _zoomLevel = 1.0;
          break;
        case ZoomMode.custom:
          // Keep current zoom level
          break;
      }

      notifyListeners();
    }
  }

  /// Toggle sidebar visibility
  Future<void> toggleSidebar() async {
    if (_isInitialized) {
      await _jsInterop.toggleSidebar();
      // Sidebar state will be updated via onSidebarToggled event
    } else {
      _sidebarOpen = !_sidebarOpen;
      notifyListeners();
    }
  }

  /// Set sidebar visibility
  Future<void> setSidebarOpen(bool open) async {
    if (_isInitialized) {
      await _jsInterop.toggleSidebar(open: open);
      // Sidebar state will be updated via onSidebarToggled event
    } else {
      _sidebarOpen = open;
      notifyListeners();
    }
  }

  /// Toggle search panel
  void toggleSearch() {
    _searchOpen = !_searchOpen;
    notifyListeners();
  }

  /// Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Perform search
  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchResults.clear();
      notifyListeners();
      return;
    }

    _setLoading(true);

    try {
      // TODO: Implement actual search via JavaScript interop
      _searchResults = [
        SearchResult(page: 1, text: 'Sample search result', position: 0),
        SearchResult(page: 3, text: 'Another result', position: 100),
      ];
    } catch (e) {
      _errorMessage = 'Search failed: $e';
      if (kDebugMode) {
        print('Error searching: $e');
      }
    } finally {
      _setLoading(false);
    }
  }

  /// Clear current PDF
  void clearPdf() {
    _metadata = null;
    _currentPdfId = null;
    _currentPage = 1;
    _totalPages = 0;
    _errorMessage = null;
    _searchResults.clear();
    _searchQuery = '';
    notifyListeners();
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Get current state from html_core
  Future<Map<String, dynamic>?> getCurrentState() async {
    if (_isInitialized) {
      return await _jsInterop.getCurrentState();
    }
    return null;
  }

  /// Dispose of the provider and clean up html_core integration
  @override
  void dispose() {
    // Unregister all callbacks
    _jsInterop.unregisterEventCallback('onBridgeReady');
    _jsInterop.unregisterEventCallback('onPdfLoaded');
    _jsInterop.unregisterEventCallback('onPdfLoadError');
    _jsInterop.unregisterEventCallback('onPageChanged');
    _jsInterop.unregisterEventCallback('onZoomChanged');
    _jsInterop.unregisterEventCallback('onSidebarToggled');

    super.dispose();
  }
}

/// Zoom modes for PDF viewing
enum ZoomMode {
  fitWidth,
  fitPage,
  actualSize,
  custom,
}

/// Search result model
class SearchResult {
  final int page;
  final String text;
  final int position;

  SearchResult({
    required this.page,
    required this.text,
    required this.position,
  });
}