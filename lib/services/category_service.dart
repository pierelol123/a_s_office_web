import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as path;

class CategoryService {
  static const String _categoriesFileName = 'categories.json';
  static late String _categoriesFilePath;
  
  // Default categories
  static const List<String> _defaultCategories = [
    'נייר צילום',
    'בלוקים', 
    'דפדפות',
    'מחברות',
    'מעטפות',
    'אחר', // Other
  ];

  static List<String> _categories = [];
  static bool _initialized = false;

  /// Initialize the category service
  static Future<void> initialize() async {
    if (_initialized) return;

    // Get the application documents directory
    final documentsDir = Directory(path.join(
      Platform.environment['USERPROFILE'] ?? '',
      'Documents',
      'ASOfficeWeb'
    ));
    
    if (!await documentsDir.exists()) {
      await documentsDir.create(recursive: true);
    }

    _categoriesFilePath = path.join(documentsDir.path, _categoriesFileName);
    
    await _loadCategories();
    _initialized = true;
  }

  /// Load categories from file
  static Future<void> _loadCategories() async {
    final file = File(_categoriesFilePath);
    
    if (await file.exists()) {
      try {
        final content = await file.readAsString();
        final Map<String, dynamic> data = json.decode(content);
        final List<dynamic> categoriesList = data['categories'] ?? [];
        
        _categories = categoriesList.cast<String>();
        
        // Ensure default categories are present
        for (final defaultCategory in _defaultCategories) {
          if (!_categories.contains(defaultCategory)) {
            _categories.add(defaultCategory);
          }
        }
        
        print('✅ Loaded ${_categories.length} categories from file');
      } catch (e) {
        print('❌ Error loading categories: $e');
        _categories = List.from(_defaultCategories);
      }
    } else {
      // File doesn't exist, use default categories
      _categories = List.from(_defaultCategories);
      await _saveCategories();
    }
  }

  /// Save categories to file
  static Future<void> _saveCategories() async {
    try {
      final file = File(_categoriesFilePath);
      final data = {
        'categories': _categories,
        'lastUpdated': DateTime.now().toIso8601String(),
      };
      
      await file.writeAsString(json.encode(data));
      print('✅ Saved ${_categories.length} categories to file');
    } catch (e) {
      print('❌ Error saving categories: $e');
    }
  }

  /// Get all categories (without the "Add new" option)
  static List<String> getCategories() {
    if (!_initialized) {
      throw Exception('CategoryService not initialized. Call initialize() first.');
    }
    return List.from(_categories);
  }

  /// Get categories for dropdown (with "Add new" option)
  static List<String> getCategoriesForDropdown() {
    final categories = getCategories();
    categories.add('+ הוסף קטגוריה חדשה');
    return categories;
  }

  /// Add a new custom category
  static Future<bool> addCategory(String category) async {
    if (!_initialized) {
      throw Exception('CategoryService not initialized. Call initialize() first.');
    }

    final trimmedCategory = category.trim();
    
    if (trimmedCategory.isEmpty) {
      return false;
    }

    if (_categories.contains(trimmedCategory)) {
      return false; // Category already exists
    }

    _categories.add(trimmedCategory);
    await _saveCategories();
    
    print('✅ Added new category: $trimmedCategory');
    return true;
  }

  /// Check if a category exists
  static bool categoryExists(String category) {
    if (!_initialized) return false;
    return _categories.contains(category.trim());
  }

  /// Remove a category (only custom ones, not default)
  static Future<bool> removeCategory(String category) async {
    if (!_initialized) {
      throw Exception('CategoryService not initialized. Call initialize() first.');
    }

    if (_defaultCategories.contains(category)) {
      return false; // Cannot remove default categories
    }

    final removed = _categories.remove(category);
    if (removed) {
      await _saveCategories();
      print('✅ Removed category: $category');
    }
    
    return removed;
  }
}