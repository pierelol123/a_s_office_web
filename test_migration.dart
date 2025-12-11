import 'dart:convert';
import 'dart:io';
import 'package:a_s_office_web/model/Product.dart';
import 'package:a_s_office_web/services/image_migration_service.dart';

void main() async {
  print('🔄 Testing image migration service...');
  
  try {
    // Load products from JSON file
    final file = File(r'C:\Users\pieres\Documents\ASOfficeWeb\products_data.json');
    final jsonString = await file.readAsString();
    final jsonData = json.decode(jsonString);
    
    final List<Product> products = (jsonData['products'] as List)
        .map((productJson) => Product.fromJson(productJson))
        .toList();
    
    print('📊 Loaded ${products.length} products');
    
    // Show products with Google Drive URLs
    int googleDriveCount = 0;
    for (final product in products) {
      if (product.imagePath.startsWith('http')) {
        googleDriveCount++;
        print('🔗 ${product.productName}: ${product.imagePath}');
      }
    }
    
    print('📈 Found $googleDriveCount products with Google Drive URLs');
    
    if (googleDriveCount > 0) {
      print('✅ Ready to migrate images! Run the Flutter app and click the download button in the toolbar.');
    } else {
      print('ℹ️  No Google Drive URLs found in products.');
    }
    
  } catch (e) {
    print('❌ Error: $e');
  }
}