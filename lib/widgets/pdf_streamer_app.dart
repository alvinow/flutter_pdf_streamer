import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pdf_state_provider.dart';
import '../services/js_interop_service.dart';
import '../responsive/responsive_layout.dart';
import 'pdf_viewer_widget.dart';
import 'pdf_toolbar.dart';
import 'pdf_sidebar.dart';

/// Main PDF Streamer Component Widget
///
/// This is the primary widget that applications should use to embed
/// PDF viewing functionality. It wraps html_core and provides a complete
/// PDF viewing experience with toolbar, sidebar, and responsive layout.
///
/// The html_core PDF engine is embedded within this component, making it
/// completely self-contained and suitable for pub.dev distribution.
class PdfStreamerWidget extends StatefulWidget {
  /// The URL of the html_core PDF viewer
  /// Defaults to embedded assets, but can be overridden for external html_core
  final String? htmlCoreUrl;

  /// The base URL for the PDF API
  final String? apiBaseUrl;

  /// Whether to initialize the JavaScript bridge automatically
  final bool autoInitialize;

  const PdfStreamerWidget({
    super.key,
    this.htmlCoreUrl,
    this.apiBaseUrl,
    this.autoInitialize = true,
  });

  @override
  State<PdfStreamerWidget> createState() => _PdfStreamerWidgetState();
}

class _PdfStreamerWidgetState extends State<PdfStreamerWidget> {
  @override
  void initState() {
    super.initState();
    if (widget.autoInitialize) {
      _initializeBridge();
    }
  }

  /// Initialize the JavaScript bridge with html_core
  Future<void> _initializeBridge() async {
    final jsInterop = JsInteropService.instance;

    // Wait for bridge to be ready
    while (!jsInterop.isBridgeReady) {
      await Future.delayed(const Duration(milliseconds: 100));
    }

    if (widget.apiBaseUrl != null) {
      await jsInterop.initializePdfViewer(
        apiBaseUrl: widget.apiBaseUrl!,
        theme: 'light',
        enableDebugLogging: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PdfStateProvider>(
      builder: (context, pdfState, child) {
        return ResponsiveLayout(
          mobile: _buildMobileLayout(pdfState),
          tablet: _buildTabletLayout(pdfState),
          desktop: _buildDesktopLayout(pdfState),
        );
      },
    );
  }

  /// Build mobile layout (single column, stacked)
  Widget _buildMobileLayout(PdfStateProvider pdfState) {
    return Column(
      children: [
        // Toolbar
        PdfToolbar(
          onLoadPdf: _loadPdf,
          onToggleSidebar: _toggleSidebar,
        ),
        // Main content area
        Expanded(
          child: Stack(
            children: [
              // PDF viewer
              PdfViewerWidget(htmlCoreUrl: widget.htmlCoreUrl),
              // Sidebar overlay
              if (pdfState.sidebarOpen)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 250,
                  child: PdfSidebar(
                    onClose: _toggleSidebar,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build tablet layout (sidebar can be persistent or overlay)
  Widget _buildTabletLayout(PdfStateProvider pdfState) {
    return Column(
      children: [
        // Toolbar
        PdfToolbar(
          onLoadPdf: _loadPdf,
          onToggleSidebar: _toggleSidebar,
        ),
        // Main content area
        Expanded(
          child: Row(
            children: [
              // Sidebar
              if (pdfState.sidebarOpen)
                SizedBox(
                  width: 280,
                  child: PdfSidebar(
                    onClose: _toggleSidebar,
                  ),
                ),
              // PDF viewer
              Expanded(
                child: PdfViewerWidget(htmlCoreUrl: widget.htmlCoreUrl),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build desktop layout (persistent sidebar)
  Widget _buildDesktopLayout(PdfStateProvider pdfState) {
    return Column(
      children: [
        // Toolbar
        PdfToolbar(
          onLoadPdf: _loadPdf,
          onToggleSidebar: _toggleSidebar,
        ),
        // Main content area
        Expanded(
          child: Row(
            children: [
              // Sidebar
              if (pdfState.sidebarOpen)
                SizedBox(
                  width: 320,
                  child: PdfSidebar(
                    onClose: _toggleSidebar,
                  ),
                ),
              // PDF viewer
              Expanded(
                child: PdfViewerWidget(htmlCoreUrl: widget.htmlCoreUrl),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Load a PDF document
  Future<void> _loadPdf(String pdfId) async {
    final provider = context.read<PdfStateProvider>();
    await provider.loadPdf(pdfId);
  }

  /// Toggle sidebar visibility
  Future<void> _toggleSidebar() async {
    final provider = context.read<PdfStateProvider>();
    await provider.toggleSidebar();
  }
}