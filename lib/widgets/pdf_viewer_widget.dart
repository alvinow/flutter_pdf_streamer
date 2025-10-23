import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import '../providers/pdf_state_provider.dart';
import '../responsive/responsive_layout.dart';

/// Main PDF viewer widget that wraps html_core
///
/// This widget embeds the html_core pure PDF viewer via iframe and manages
/// the communication bridge for PDF viewing functionality.
///
/// The html_core assets are embedded within this component, making it
/// completely self-contained and suitable for pub.dev distribution.
class PdfViewerWidget extends StatefulWidget {
  /// The URL of the html_core PDF viewer
  /// Defaults to embedded assets, but can be overridden for external html_core
  final String? htmlCoreUrl;

  const PdfViewerWidget({
    super.key,
    this.htmlCoreUrl,
  });

  @override
  State<PdfViewerWidget> createState() => _PdfViewerWidgetState();
}

class _PdfViewerWidgetState extends State<PdfViewerWidget> {
  html.IFrameElement? _iframe;
  final String _iframeId = 'pdf-viewer-iframe-${DateTime.now().millisecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    _createHtmlCoreIframe();
  }

  /// Create the iframe that embeds html_core
  void _createHtmlCoreIframe() {
    // Use embedded html_core by default, or external URL if provided
    final htmlCoreUrl = widget.htmlCoreUrl ?? 'packages/flutter_pdf_streamer/assets/html_core/index.html';

    _iframe = html.IFrameElement()
      ..id = _iframeId
      ..src = htmlCoreUrl
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..allow = 'fullscreen';

    // Register the iframe as a platform view
    ui_web.platformViewRegistry.registerViewFactory(
      _iframeId,
      (int viewId) => _iframe!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: HtmlElementView(
        viewType: _iframeId,
      ),
    );
  }

  @override
  void dispose() {
    // Cleanup is handled automatically by the platform view
    super.dispose();
  }
}