import 'dart:math';
import 'package:flutter/material.dart';
import 'package:a_s_office_web/model/Product.dart';
import 'package:a_s_office_web/model/CatalogIntro.dart';
import 'package:a_s_office_web/services/product_service.dart';
import 'package:a_s_office_web/services/pdf/pdf_capacity_calculator.dart';

enum CatalogView { intro, catalogIndex, products }

mixin CatalogStateMixin<T extends StatefulWidget> on State<T> {
  // Controllers and state
  final TextEditingController searchController = TextEditingController();
  List<Product> filteredProducts = [];
  List<Product> allProducts = [];
  bool isLoading = true;

  // Pagination state
  int currentPage = 0;
  int totalPages = 0;

  // View modes
  CatalogView currentView = CatalogView.intro;

  // Catalog data
  late CatalogIntro catalogIntro;
  late CatalogIndex catalogIndex;

  @override
  void initState() {
    super.initState();
    loadProducts();
    initializeCatalogIntro();
    searchController.addListener(onSearchChanged);
    currentPage = 0;
    currentView = CatalogView.intro;
  }

  @override
  void dispose() {
    searchController.removeListener(onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  void initializeCatalogIntro() {
    catalogIntro = CatalogIntro(
      title: 'אמין סבאח \n ס.א ציוד משרדי ופרסום',
      subtitle: 'פתרונות מקצועיים לכל צרכי המשרד',
      description: 'ברוכים הבאים לקטלוג המוצרים שלנו. כאן תמצאו מגוון רחב של מוצרי משרד איכותיים במחירים תחרותיים.',
      features: [
        'מוצרים איכותיים ממותגים מובילים',
        'מתנות לעובדים וללקוחות',
        'מחירים תחרותיים',
        'משלוח מהיר',
        'שירות לקוחות מקצועי',
        'אחריות מלאה על כל המוצרים',
      ],
      contactInfo: 'טלפון: 0507715891 | אימייל: a.s.office.paper@gmail.com \n טלפון פקס: 04-6024177',
      lastUpdated: DateTime.now(),
    );
  }

  Future<void> loadProducts() async {
    final products = await ProductService.loadProducts();
    setState(() {
      allProducts = products;
      filteredProducts = List.from(allProducts);
      catalogIndex = CatalogIndex.fromProducts(allProducts);
      isLoading = false;
      calculateTotalPages();
    });
  }

  void calculateTotalPages() {
    if (filteredProducts.isEmpty) {
      totalPages = 2;
    } else {
      final maxProductPage = filteredProducts.map((p) => p.pageNumber).fold(0, max);
      totalPages = maxProductPage;
    }
  }

  void onSearchChanged() {
    filterProducts();
  }

  void filterProducts() {
    final query = searchController.text;
    setState(() {
      filteredProducts = ProductService.filterProducts(allProducts, query);
      
      if (query.isNotEmpty) {
        currentView = CatalogView.products;
      } else {
        currentPage = 0;
        currentView = CatalogView.intro;
      }
      
      calculateTotalPages();
    });
  }

  void clearSearch() {
    searchController.clear();
    setState(() {
      filteredProducts = List.from(allProducts);
      calculateTotalPages();
      
      if (currentPage < totalPages) {
        if (currentPage == 0) {
          currentView = CatalogView.intro;
        } else if (currentPage == 1) {
          currentView = CatalogView.catalogIndex;
        } else {
          currentView = CatalogView.products;
        }
      } else {
        if (totalPages > 2) {
          currentPage = 2;
          currentView = CatalogView.products;
        } else {
          currentPage = 0;
          currentView = CatalogView.intro;
        }
      }
    });
  }

  List<Product> getProductsForPage(int displayPageNumber) {
    final actualPageNumber = displayPageNumber;
    return filteredProducts
        .where((product) => product.pageNumber == actualPageNumber)
        .toList()
      ..sort((a, b) => a.rowInPage.compareTo(b.rowInPage));
  }

  bool isBigScreen(BuildContext context) {
    return MediaQuery.of(context).size.width > 900;
  }

  // ADD: Method to get PDF capacity for a specific page
  PdfPageCapacity getPdfCapacityForPage(int displayPageNumber) {
    if (displayPageNumber <= 2) {
      // Intro and index pages always fit
      return PdfPageCapacity(
        canFitInSinglePage: true,
        estimatedHeight: 400.0,
        availableHeight: 900.0,
        utilizationPercentage: 44.4,
        productHeights: [],
        warnings: [],
      );
    }
    
    final products = getProductsForPage(displayPageNumber);
    return PdfCapacityCalculator.calculatePageCapacity(products);
  }
  
  // ADD: Method to get capacity for all pages
  Map<int, PdfPageCapacity> getAllPagesCapacity() {
    final capacities = <int, PdfPageCapacity>{};
    
    for (int i = 1; i <= totalPages; i++) {
      capacities[i] = getPdfCapacityForPage(i);
    }
    
    return capacities;
  }

  /// Insert a new empty page at the specified position
  Future<void> insertPageAtPosition(int insertAtPage) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 20),
                Text(
                  'מוסיף עמוד חדש...',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          );
        },
      );

      // Call the ProductService to handle the page insertion
      final success = await ProductService.insertPageAtPosition(insertAtPage);

      // Close loading dialog
      Navigator.of(context, rootNavigator: true).pop();

      if (success) {
        // Reload products to reflect changes
        await loadProducts();
        
        // Navigate to the newly inserted (now empty) page
        setState(() {
          currentPage = insertAtPage;
          currentView = CatalogView.products;
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'עמוד חדש נוסף בהצלחה במקום ${insertAtPage + 1}!',
              style: TextStyle(fontSize: 16),
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'שגיאה בהוספת עמוד חדש',
              style: TextStyle(fontSize: 16),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog if still open
      Navigator.of(context, rootNavigator: true).pop();
      
      print('Error in insertPageAtPosition: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'שגיאה: $e',
            style: TextStyle(fontSize: 16),
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  /// Delete an empty page (pageToDelete is the actual page number, 1-based)
  Future<void> deleteEmptyPage(int pageToDelete) async {
    try {
      // Prevent deletion of intro (page 1) and index (page 2) pages
      if (pageToDelete <= 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'לא ניתן למחוק עמודי מבוא או תוכן עניינים',
              style: TextStyle(fontSize: 16),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // First check if page is actually empty
      print('🔍 Checking if page $pageToDelete is empty...');
      final isEmpty = await ProductService.isPageEmpty(pageToDelete);
      print('🔍 Page $pageToDelete empty result: $isEmpty');
      
      if (!isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'לא ניתן למחוק עמוד $pageToDelete - העמוד מכיל מוצרים',
              style: TextStyle(fontSize: 16),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text(
              'מחק עמוד ריק',
              textDirection: TextDirection.rtl,
            ),
            content: Text(
              'האם אתה בטוח שברצונך למחוק את עמוד $pageToDelete?\nכל המוצרים בעמודים הבאים יועברו עמוד אחד אחורה.',
              textDirection: TextDirection.rtl,
              style: TextStyle(fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('ביטול'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[600],
                  foregroundColor: Colors.white,
                ),
                child: const Text('מחק עמוד'),
              ),
            ],
          );
        },
      );

      if (confirmed != true) return;

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 20),
                Text(
                  'מוחק עמוד...',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          );
        },
      );

      // Call the ProductService to handle the page deletion
      final success = await ProductService.deleteEmptyPage(pageToDelete);

      // Close loading dialog
      Navigator.of(context, rootNavigator: true).pop();

      if (success) {
        // Reload products to reflect changes
        await loadProducts();
        
        // Navigate to a safe page (previous page or first product page)
        setState(() {
          // Convert pageToDelete back to 0-based for currentPage comparison
          final deletedPageIndex = pageToDelete - 1;
          if (currentPage >= deletedPageIndex && currentPage > 1) {
            // If we're on or after the deleted page, go back one page
            currentPage = currentPage - 1;
          }
          currentView = CatalogView.products;
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'עמוד $pageToDelete נמחק בהצלחה!',
              style: TextStyle(fontSize: 16),
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'שגיאה במחיקת העמוד',
              style: TextStyle(fontSize: 16),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog if still open
      Navigator.of(context, rootNavigator: true).pop();
      
      print('Error in deleteEmptyPage: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'שגיאה: $e',
            style: TextStyle(fontSize: 16),
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  /// Check if the current page is empty
  bool get isCurrentPageEmpty {
    if (currentView != CatalogView.products) return false;
    
    final actualPageNumber = currentPage + 1;
    final productsOnCurrentPage = getProductsForPage(actualPageNumber);
    print('🔍 Checking if current page $actualPageNumber is empty: ${productsOnCurrentPage.length} products found');
    return productsOnCurrentPage.isEmpty;
  }
}