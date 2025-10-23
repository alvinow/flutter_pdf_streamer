import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pdf_state_provider.dart';
import '../responsive/responsive_layout.dart';

/// PDF sidebar widget providing thumbnails and navigation
///
/// Shows page thumbnails, search functionality, and document outline
/// in a collapsible sidebar that adapts to different screen sizes.
class PdfSidebar extends StatefulWidget {
  final VoidCallback onClose;

  const PdfSidebar({
    super.key,
    required this.onClose,
  });

  @override
  State<PdfSidebar> createState() => _PdfSidebarState();
}

class _PdfSidebarState extends State<PdfSidebar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PdfStateProvider>(
      builder: (context, pdfState, child) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              right: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildSidebarHeader(),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildThumbnailsTab(pdfState),
                    _buildSearchTab(pdfState),
                    _buildOutlineTab(pdfState),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build sidebar header
  Widget _buildSidebarHeader() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            'PDF Navigation',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const Spacer(),
          ResponsiveBuilder(
            builder: (context, screenType) {
              if (screenType == ScreenType.mobile) {
                return IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: widget.onClose,
                  tooltip: 'Close sidebar',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  /// Build tab bar
  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      labelColor: Theme.of(context).colorScheme.primary,
      unselectedLabelColor: Theme.of(context).colorScheme.onSurface,
      indicatorColor: Theme.of(context).colorScheme.primary,
      tabs: const [
        Tab(
          icon: Icon(Icons.photo_library),
          text: 'Pages',
        ),
        Tab(
          icon: Icon(Icons.search),
          text: 'Search',
        ),
        Tab(
          icon: Icon(Icons.list),
          text: 'Outline',
        ),
      ],
    );
  }

  /// Build thumbnails tab
  Widget _buildThumbnailsTab(PdfStateProvider pdfState) {
    if (!pdfState.isLoaded) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No PDF loaded',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: pdfState.totalPages,
      itemBuilder: (context, index) {
        final page = index + 1;
        final isCurrentPage = page == pdfState.currentPage;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () => pdfState.setCurrentPage(page),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCurrentPage
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                border: Border.all(
                  color: isCurrentPage
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).dividerColor,
                  width: isCurrentPage ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  // Thumbnail placeholder
                  AspectRatio(
                    aspectRatio: 0.77, // Typical PDF page ratio
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.picture_as_pdf,
                              size: 24,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$page',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Page $page',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isCurrentPage ? FontWeight.w600 : FontWeight.normal,
                      color: isCurrentPage
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build search tab
  Widget _buildSearchTab(PdfStateProvider pdfState) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Search input
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search in PDF...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        pdfState.setSearchQuery('');
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) {
              pdfState.setSearchQuery(value);
            },
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                pdfState.search(value);
              }
            },
          ),
          const SizedBox(height: 16),

          // Search button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _searchController.text.isNotEmpty && pdfState.isLoaded
                  ? () => pdfState.search(_searchController.text)
                  : null,
              icon: const Icon(Icons.search),
              label: const Text('Search'),
            ),
          ),
          const SizedBox(height: 16),

          // Search results
          Expanded(
            child: _buildSearchResults(pdfState),
          ),
        ],
      ),
    );
  }

  /// Build search results
  Widget _buildSearchResults(PdfStateProvider pdfState) {
    if (pdfState.searchQuery.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Enter search terms',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (pdfState.searchResults.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No results found',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: pdfState.searchResults.length,
      itemBuilder: (context, index) {
        final result = pdfState.searchResults[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              '${result.page}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          title: Text(
            result.text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text('Page ${result.page}'),
          onTap: () {
            pdfState.setCurrentPage(result.page);
          },
        );
      },
    );
  }

  /// Build outline tab
  Widget _buildOutlineTab(PdfStateProvider pdfState) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.list_alt,
            size: 48,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Outline',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Document outline will appear here',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}