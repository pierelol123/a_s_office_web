import 'package:pdf/widgets.dart' as pw;
import 'package:http/http.dart' as http;
import 'package:a_s_office_web/model/Product.dart';
import 'package:a_s_office_web/model/ImageUtils.dart';
import 'dart:io';

class PdfImageLoader {
  static Future<Map<Product, pw.ImageProvider?>> loadImagesForProducts(List<Product> products) async {
    final productImages = <Product, pw.ImageProvider?>{};
    
    for (int i = 0; i < products.length; i++) {
      final product = products[i];
      print('Loading image ${i + 1}/${products.length} for product: ${product.productName}');
      
      try {
        productImages[product] = await loadImageFromPath(product.imagePath)
            .timeout(const Duration(seconds: 10));
        print('✓ Image loaded for ${product.productName}');
      } catch (e) {
        print('✗ Timeout/error loading image for ${product.productName}: $e');
        productImages[product] = null;
      }
    }
    
    return productImages;
  }

  /// NEW: Enhanced method that handles both local files and URLs
  static Future<pw.ImageProvider?> loadImageFromPath(String imagePath) async {
    try {
      print('    Loading image from path: $imagePath');
      
      if (imagePath.isEmpty) {
        print('    Empty image path, returning null');
        return null;
      }
      
      // Check if it's a local file path (relative or absolute)
      if (_isLocalPath(imagePath)) {
        final fullPath = _convertToFullPath(imagePath);
        return await loadImageFromLocalFile(fullPath);
      } else {
        // It's a URL, use the existing URL loading method
        return await loadImageFromUrl(imagePath);
      }
    } catch (e) {
      print('    Error loading image from path: $e');
      return null;
    }
  }

  /// Load image from local file system
  static Future<pw.ImageProvider?> loadImageFromLocalFile(String localPath) async {
    try {
      print('    Loading local image from: $localPath');
      
      final file = File(localPath);
      
      if (!await file.exists()) {
        print('    Local file does not exist: $localPath');
        return null;
      }
      
      final imageBytes = await file.readAsBytes();
      print('    Local image loaded successfully, size: ${imageBytes.length} bytes');
      
      return pw.MemoryImage(imageBytes);
    } catch (e) {
      print('    Error loading local image: $e');
      return null;
    }
  }

  /// Original URL loading method (kept for backward compatibility)
  static Future<pw.ImageProvider?> loadImageFromUrl(String imageUrl) async {
    try {
      print('    Loading image from URL: $imageUrl');
      
      if (!ImageUtils.isValidImageUrl(imageUrl)) {
        print('    Invalid image URL format, returning null');
        return null;
      }

      final convertedUrl = ImageUtils.convertGoogleDriveUrl(imageUrl);
      print('    Converted URL: $convertedUrl');
      
      final response = await http.get(Uri.parse(convertedUrl))
          .timeout(const Duration(seconds: 5));
      
      print('    HTTP response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        print('    Image loaded successfully, size: ${response.bodyBytes.length} bytes');
        return pw.MemoryImage(response.bodyBytes);
      } else {
        print('    HTTP error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('    Error loading image from URL: $e');
      return null;
    }
  }

  /// Check if path is local (relative or absolute)
  static bool _isLocalPath(String imagePath) {
    return imagePath.startsWith('ASImages') ||
           imagePath.startsWith('C:\\') ||
           imagePath.startsWith('/') ||
           (!imagePath.startsWith('http') && imagePath.isNotEmpty);
  }

  /// Convert relative path to full path
  static String _convertToFullPath(String imagePath) {
    if (imagePath.startsWith('ASImages')) {
      // It's a relative path from ASImages
      return r'C:\Users\pieres\Documents\' + imagePath.replaceAll('/', '\\');
    } else if (imagePath.startsWith('C:\\') || imagePath.startsWith('/')) {
      // It's already a full path
      return imagePath;
    } else {
      // Assume it's relative from ASImages
      return r'C:\Users\pieres\Documents\ASImages\' + imagePath.replaceAll('/', '\\');
    }
  }
}