import 'package:flutter/material.dart';
import 'package:a_s_office_web/Screens/catalog/catalog_state.dart';

mixin CatalogNavigationMixin<T extends StatefulWidget> on State<T>, CatalogStateMixin<T> {
  void navigateToPage(int pageNumber) {
    setState(() {
      currentPage = pageNumber;
      if (currentPage == 0) {
        currentView = CatalogView.intro;
      } else if (currentPage == 1) {
        currentView = CatalogView.catalogIndex;
      } else {
        currentView = CatalogView.products;
      }
    });
  }

  Widget buildNavigationControls() {
    if (searchController.text.isNotEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    bool canGoNext = currentPage < totalPages - 1;
    bool canGoPrevious = currentPage > 0;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Column(
          children: [
            // Main navigation row
            Row(
              children: [
                // Next button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: canGoNext ? () => navigateToPage(currentPage + 1) : null,
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('הבא'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Jump to specific page
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: currentPage,
                    decoration: const InputDecoration(
                      labelText: 'קפוץ לעמוד',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(totalPages, (index) {
                      String label;
                      if (index == 0) label = 'מבוא (עמוד 1)';
                      else if (index == 1) label = 'תוכן עניינים (עמוד 2)';
                      else label = 'עמוד ${index + 1}';
                      return DropdownMenuItem(value: index, child: Text(label));
                    }),
                    onChanged: (value) {
                      if (value != null) navigateToPage(value);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                // Previous button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: canGoPrevious ? () => navigateToPage(currentPage - 1) : null,
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('הקודם'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            // Page Management buttons (only show for product pages)
            if (currentView == CatalogView.products) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Insert Page button
                  SizedBox(
                    width: 160,
                    child: ElevatedButton.icon(
                      onPressed: () => _showInsertPageDialog(),
                      icon: const Icon(Icons.add_box_outlined),
                      label: const Text('הוסף עמוד'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  // Delete Empty Page button (only show if current page is empty)
                  if (isCurrentPageEmpty && currentPage >= 2) ...[
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 160,
                      child: ElevatedButton.icon(
                        onPressed: () => deleteEmptyPage(currentPage + 1),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('מחק עמוד ריק'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Show dialog to insert a new page
  void _showInsertPageDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'הוסף עמוד חדש',
            textDirection: TextDirection.rtl,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'בחר מיקום להוספת עמוד חדש.\nכל המוצרים בעמודים הבאים יועברו עמוד אחד קדימה.',
                textDirection: TextDirection.rtl,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              // Show buttons for each product page where we can insert
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(
                  totalPages - 2, // Exclude intro and index pages
                  (index) {
                    final pageNum = index + 3; // Start from page 3 (first product page)
                    final actualPageIndex = pageNum - 1; // Convert to 0-based index
                    return ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        insertPageAtPosition(actualPageIndex);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[600],
                        foregroundColor: Colors.white,
                      ),
                      child: Text('לפני עמוד $pageNum'),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              // Button to insert at the end
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    insertPageAtPosition(totalPages);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('הוסף בסוף'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ביטול'),
            ),
          ],
        );
      },
    );
  }
}