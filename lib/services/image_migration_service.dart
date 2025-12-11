import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:a_s_office_web/model/Product.dart';

class ImageMigrationService {
  static const String baseImagePath = r'C:\Users\pieres\Documents\ASImages';

  /// Downloads all images from Google Drive URLs and saves them locally
  static Future<List<Product>> migrateAllImages(List<Product> products, BuildContext context) async {
    print('🔄 Starting image migration for ${products.length} products...');
    
    // Show progress dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AlertDialog(
          title: Text('מעביר תמונות'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('מוריד תמונות מ-Google Drive...'),
            ],
          ),
        );
      },
    );

    List<Product> updatedProducts = [];
    int successCount = 0;
    int errorCount = 0;

    try {
      // Ensure base directory exists
      await _createBaseDirectory();

      for (int i = 0; i < products.length; i++) {
        final product = products[i];
        print('📥 Processing product ${i + 1}/${products.length}: ${product.productName}');

        try {
          final updatedProduct = await _migrateProductImage(product);
          updatedProducts.add(updatedProduct);
          successCount++;
          print('✅ Success: ${product.productName}');
        } catch (e) {
          print('❌ Error migrating ${product.productName}: $e');
          // Keep original product if migration fails
          updatedProducts.add(product);
          errorCount++;
        }
      }

      Navigator.of(context).pop(); // Close progress dialog

      // Show results
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('העברת תמונות הושלמה'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('✅ הצליח: $successCount תמונות'),
                Text('❌ נכשל: $errorCount תמונות'),
                const SizedBox(height: 16),
                Text('נתיב התמונות: $baseImagePath'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('אישור'),
              ),
            ],
          );
        },
      );

      print('🎉 Migration completed: $successCount success, $errorCount errors');
      return updatedProducts;

    } catch (e) {
      Navigator.of(context).pop(); // Close progress dialog
      print('💥 Migration failed: $e');
      rethrow;
    }
  }

  /// Migrates a single product's image from Google Drive to local storage
  static Future<Product> _migrateProductImage(Product product) async {
    // Skip if no image URL
    if (product.imagePath.isEmpty) {
      print('⏭️  Skipping ${product.productName} - no image URL');
      return product;
    }

    // Skip if already a local path
    if (!product.imagePath.startsWith('http')) {
      print('⏭️  Skipping ${product.productName} - already local path');
      return product;
    }

    try {
      // Create product directory
      final productDir = await _createProductDirectory(product.productName);
      
      // Download image
      final imageBytes = await _downloadImageFromUrl(product.imagePath);
      
      // Generate filename
      final filename = _generateFilename(product);
      final localPath = path.join(productDir.path, filename);
      
      // Save image locally
      final file = File(localPath);
      await file.writeAsBytes(imageBytes);
      
      print('💾 Saved image: $localPath (${imageBytes.length} bytes)');
      
      // Convert to relative path starting from ASImages
      final relativePath = _getRelativePath(localPath);
      
      // Return updated product with relative path
      return Product(
        productID: product.productID,
        productName: product.productName,
        productPrice: product.productPrice,
        productCapacity: product.productCapacity,
        productSku: product.productSku,
        variants: product.variants,
        imagePath: relativePath, // NEW: Relative path from ASImages
        dateAdded: product.dateAdded,
        description: product.description,
        totalQuantitySold: product.totalQuantitySold,
        buyers: product.buyers,
        pageNumber: product.pageNumber,
        rowInPage: product.rowInPage,
        category: product.category, // NEW: Preserve category
      );

    } catch (e) {
      print('❌ Failed to migrate image for ${product.productName}: $e');
      throw Exception('Image migration failed for ${product.productName}: $e');
    }
  }

  /// Downloads image data from Google Drive URL
  static Future<Uint8List> _downloadImageFromUrl(String url) async {
    print('🌐 Downloading from: $url');

    // Convert Google Drive share URL to direct download URL if needed
    final directUrl = _convertToDirectDownloadUrl(url);
    
    final response = await http.get(Uri.parse(directUrl));
    
    if (response.statusCode == 200) {
      print('📦 Downloaded ${response.bodyBytes.length} bytes');
      return response.bodyBytes;
    } else {
      throw Exception('Failed to download image. Status: ${response.statusCode}');
    }
  }

  /// Converts Google Drive URLs to direct download format
  static String _convertToDirectDownloadUrl(String url) {
    // Handle different Google Drive URL formats
    if (url.contains('drive.google.com/uc?export=view&id=')) {
      // Already in direct format
      return url;
    } else if (url.contains('drive.google.com/thumbnail?id=')) {
      // Extract file ID and convert to direct download
      final fileIdMatch = RegExp(r'id=([a-zA-Z0-9_-]+)').firstMatch(url);
      if (fileIdMatch != null) {
        final fileId = fileIdMatch.group(1)!;
        return 'https://drive.google.com/uc?export=download&id=$fileId';
      }
    } else if (url.contains('drive.google.com/file/d/')) {
      // Extract file ID from share URL
      final fileIdMatch = RegExp(r'/file/d/([a-zA-Z0-9_-]+)').firstMatch(url);
      if (fileIdMatch != null) {
        final fileId = fileIdMatch.group(1)!;
        return 'https://drive.google.com/uc?export=download&id=$fileId';
      }
    }
    
    // Return original URL if no conversion needed
    return url;
  }

  /// Creates the base ASImages directory
  static Future<Directory> _createBaseDirectory() async {
    final baseDir = Directory(baseImagePath);
    if (!await baseDir.exists()) {
      await baseDir.create(recursive: true);
      print('📁 Created base directory: ${baseDir.path}');
    }
    return baseDir;
  }

  /// Creates a directory for a specific product
  static Future<Directory> _createProductDirectory(String productName) async {
    // Sanitize product name for filesystem
    final sanitizedName = _sanitizeFilename(productName);
    final productPath = path.join(baseImagePath, sanitizedName);
    
    final productDir = Directory(productPath);
    if (!await productDir.exists()) {
      await productDir.create(recursive: true);
      print('📁 Created product directory: ${productDir.path}');
    }
    
    return productDir;
  }

  /// Generates a filename for the product image
  static String _generateFilename(Product product) {
    final sanitizedName = _sanitizeFilename(product.productName);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${sanitizedName}_$timestamp.jpg';
  }

  /// Sanitizes a string to be safe for filesystem use and converts to English
  static String _sanitizeFilename(String filename) {
    // Convert Hebrew and special characters to English equivalents
    String sanitized = filename
        .replaceAll(RegExp(r'[א-ת]'), '') // Remove Hebrew characters
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_') // Remove invalid filesystem characters
        .replaceAll(RegExp(r'\s+'), '_') // Replace spaces with underscores
        .replaceAll(RegExp(r'_+'), '_') // Collapse multiple underscores
        .trim();
    
    // If result is too short or mostly underscores, use a generic name
    if (sanitized.length < 3 || sanitized.replaceAll('_', '').length < 2) {
      sanitized = 'product_${DateTime.now().millisecondsSinceEpoch}';
    }
    
    return sanitized.toLowerCase();
  }

  /// Suggests an English name based on Hebrew product name
  static String suggestEnglishName(String hebrewName) {
    final suggestions = {
      'נייר צילום': 'copy_paper',
      'בלוק': 'notepad',
      'מחברת': 'notebook',
      'מעטפה': 'envelope',
      'דפדפת': 'notepad',
      'ספירלה': 'spiral',
      'A4': 'A4',
      'A5': 'A5',
      'A3': 'A3',
      'לבן': 'white',
      'צהוב': 'yellow',
      'צבעוני': 'colored',
      'חום': 'brown',
      'קשה': 'hardcover',
      'פלסטיק': 'plastic',
      'קרטון': 'cardboard',
      'שורה': 'lined',
      'משובץ': 'grid',
    };
    
    String suggested = hebrewName.toLowerCase();
    suggestions.forEach((hebrew, english) {
      suggested = suggested.replaceAll(hebrew, english);
    });
    
    return _sanitizeFilename(suggested);
  }

  /// Gets the local image path for a product
  static String getLocalImagePath(String productName, String filename) {
    final sanitizedName = _sanitizeFilename(productName);
    return path.join(baseImagePath, sanitizedName, filename);
  }

  /// Checks if a local image exists
  static Future<bool> localImageExists(String localPath) async {
    final file = File(localPath);
    return await file.exists();
  }

  /// Opens the ASImages directory in file explorer
  static Future<void> openImageDirectory() async {
    try {
      await Process.start('explorer', [baseImagePath], runInShell: true);
    } catch (e) {
      print('Failed to open directory: $e');
    }
  }

  /// Converts full path to relative path starting from ASImages
  static String _getRelativePath(String fullPath) {
    if (fullPath.contains('ASImages')) {
      final asImagesIndex = fullPath.indexOf('ASImages');
      String relativePath = fullPath.substring(asImagesIndex);
      // Normalize path separators to forward slashes for consistency
      return relativePath.replaceAll('\\', '/');
    }
    return fullPath.replaceAll('\\', '/');
  }

  /// Converts relative path back to full path
  static String getFullPath(String relativePath) {
    if (relativePath.startsWith('ASImages')) {
      return path.join(path.dirname(baseImagePath), relativePath);
    }
    return relativePath;
  }

  /// Saves a new image to the local directory structure
  static Future<String> saveNewImage({
    required String productName,
    required Uint8List imageBytes,
    required String originalFileName,
  }) async {
    try {
      print('💾 Saving new image for product: $productName');
      
      // Create product directory
      final productDir = await _createProductDirectory(productName);
      
      // Generate filename with extension from original
      final extension = path.extension(originalFileName).toLowerCase();
      final sanitizedName = _sanitizeFilename(productName);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = '${sanitizedName}_$timestamp$extension';
      
      // Save to local path
      final localPath = path.join(productDir.path, filename);
      final file = File(localPath);
      await file.writeAsBytes(imageBytes);
      
      print('💾 Saved new image: $localPath (${imageBytes.length} bytes)');
      
      // Return relative path
      return _getRelativePath(localPath);
      
    } catch (e) {
      print('❌ Failed to save new image for ${productName}: $e');
      throw Exception('Image save failed for ${productName}: $e');
    }
  }
}