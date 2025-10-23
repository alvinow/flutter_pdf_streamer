import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/pdf_state_provider.dart';
import '../responsive/responsive_layout.dart';

/// PDF toolbar widget providing navigation and control options
///
/// Contains page navigation controls, zoom controls, sidebar toggle,
/// and other PDF viewing actions in a responsive layout.
class PdfToolbar extends StatefulWidget {
  final Function(String pdfId) onLoadPdf;
  final VoidCallback onToggleSidebar;

  const PdfToolbar({
    super.key,
    required this.onLoadPdf,
    required this.onToggleSidebar,
  });

  @override
  State<PdfToolbar> createState() => _PdfToolbarState();
}

class _PdfToolbarState extends State<PdfToolbar> {
  final TextEditingController _pageController = TextEditingController();
  final TextEditingController _pdfIdController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<PdfStateProvider>(
      builder: (context, pdfState, child) {
        // Update page controller when page changes
        if (_pageController.text != pdfState.currentPage.toString()) {
          _pageController.text = pdfState.currentPage.toString();
        }

        return ResponsiveBuilder(
          builder: (context, screenType) {
            return Container(
              height: screenType == ScreenType.mobile ? 60 : 56,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).dividerColor,
                    width: 1,
                  ),
                ),
              ),
              child: screenType == ScreenType.mobile
                  ? _buildMobileToolbar(pdfState)
                  : _buildDesktopToolbar(pdfState),
            );
          },
        );
      },
    );
  }

  /// Build mobile toolbar layout (simplified, icon-heavy)
  Widget _buildMobileToolbar(PdfStateProvider pdfState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          // Sidebar toggle
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: widget.onToggleSidebar,
            tooltip: 'Toggle sidebar',
          ),

          // Previous page
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: pdfState.canGoToPreviousPage ? pdfState.previousPage : null,
            tooltip: 'Previous page',
          ),

          // Page info
          Expanded(
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  pdfState.isLoaded
                      ? '${pdfState.currentPage} / ${pdfState.totalPages}'
                      : 'No PDF',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
          ),

          // Next page
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: pdfState.canGoToNextPage ? pdfState.nextPage : null,
            tooltip: 'Next page',
          ),

          // More options
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) => _handleMenuAction(value, pdfState),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'load',
                child: ListTile(
                  leading: Icon(Icons.upload_file),
                  title: Text('Load PDF'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'zoom_in',
                child: ListTile(
                  leading: Icon(Icons.zoom_in),
                  title: Text('Zoom In'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'zoom_out',
                child: ListTile(
                  leading: Icon(Icons.zoom_out),
                  title: Text('Zoom Out'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'fit_width',
                child: ListTile(
                  leading: Icon(Icons.fit_screen),
                  title: Text('Fit Width'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build desktop toolbar layout (full controls)
  Widget _buildDesktopToolbar(PdfStateProvider pdfState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          // Left section: Sidebar and file info
          Row(
            children: [
              IconButton(
                icon: Icon(pdfState.sidebarOpen ? Icons.menu_open : Icons.menu),
                onPressed: widget.onToggleSidebar,
                tooltip: 'Toggle sidebar',
              ),
              const SizedBox(width: 8),
              if (pdfState.isLoaded) ...[
                Icon(
                  Icons.picture_as_pdf,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  pdfState.filename,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ] else ...[
                SizedBox(
                  width: 200,
                  height: 32,
                  child: TextField(
                    controller: _pdfIdController,
                    decoration: const InputDecoration(
                      hintText: 'Enter PDF ID',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        widget.onLoadPdf(value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    final pdfId = _pdfIdController.text.trim();
                    if (pdfId.isNotEmpty) {
                      widget.onLoadPdf(pdfId);
                    }
                  },
                  child: const Text('Load'),
                ),
              ],
            ],
          ),

          const Spacer(),

          // Center section: Page navigation
          if (pdfState.isLoaded) ...[
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.first_page),
                  onPressed: pdfState.canGoToPreviousPage ? pdfState.firstPage : null,
                  tooltip: 'First page',
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: pdfState.canGoToPreviousPage ? pdfState.previousPage : null,
                  tooltip: 'Previous page',
                ),
                SizedBox(
                  width: 60,
                  height: 32,
                  child: TextField(
                    controller: _pageController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (value) {
                      final page = int.tryParse(value);
                      if (page != null && page >= 1 && page <= pdfState.totalPages) {
                        pdfState.setCurrentPage(page);
                      } else {
                        _pageController.text = pdfState.currentPage.toString();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '/ ${pdfState.totalPages}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: pdfState.canGoToNextPage ? pdfState.nextPage : null,
                  tooltip: 'Next page',
                ),
                IconButton(
                  icon: const Icon(Icons.last_page),
                  onPressed: pdfState.canGoToNextPage ? pdfState.lastPage : null,
                  tooltip: 'Last page',
                ),
              ],
            ),
          ],

          const Spacer(),

          // Right section: Zoom and tools
          Row(
            children: [
              if (pdfState.isLoaded) ...[
                IconButton(
                  icon: const Icon(Icons.zoom_out),
                  onPressed: pdfState.zoomLevel > 0.1 ? pdfState.zoomOut : null,
                  tooltip: 'Zoom out',
                ),
                DropdownButton<ZoomMode>(
                  value: pdfState.zoomMode,
                  items: const [
                    DropdownMenuItem(
                      value: ZoomMode.fitWidth,
                      child: Text('Fit Width'),
                    ),
                    DropdownMenuItem(
                      value: ZoomMode.fitPage,
                      child: Text('Fit Page'),
                    ),
                    DropdownMenuItem(
                      value: ZoomMode.actualSize,
                      child: Text('Actual Size'),
                    ),
                    DropdownMenuItem(
                      value: ZoomMode.custom,
                      child: Text('Custom'),
                    ),
                  ],
                  onChanged: (mode) {
                    if (mode != null) {
                      pdfState.setZoomMode(mode);
                    }
                  },
                  underline: Container(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_in),
                  onPressed: pdfState.zoomLevel < 5.0 ? pdfState.zoomIn : null,
                  tooltip: 'Zoom in',
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: pdfState.toggleSearch,
                  tooltip: 'Search',
                ),
                IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _downloadPdf(pdfState),
                  tooltip: 'Download',
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// Handle menu actions
  void _handleMenuAction(String action, PdfStateProvider pdfState) {
    switch (action) {
      case 'load':
        _showLoadDialog();
        break;
      case 'zoom_in':
        pdfState.zoomIn();
        break;
      case 'zoom_out':
        pdfState.zoomOut();
        break;
      case 'fit_width':
        pdfState.setZoomMode(ZoomMode.fitWidth);
        break;
    }
  }

  /// Show load PDF dialog
  void _showLoadDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load PDF'),
        content: TextField(
          controller: _pdfIdController,
          decoration: const InputDecoration(
            labelText: 'PDF ID',
            hintText: 'Enter PDF ID to load',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final pdfId = _pdfIdController.text.trim();
              if (pdfId.isNotEmpty) {
                widget.onLoadPdf(pdfId);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Load'),
          ),
        ],
      ),
    );
  }

  /// Download PDF
  void _downloadPdf(PdfStateProvider pdfState) {
    // TODO: Implement PDF download functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Download ${pdfState.filename}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pdfIdController.dispose();
    super.dispose();
  }
}