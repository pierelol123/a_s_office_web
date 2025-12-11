import 'dart:convert';
import 'dart:io';

/// Utility to convert existing full paths to relative paths in the products JSON file
void main() async {
  final jsonPath = r'C:\Users\pieres\Documents\ASOfficeWeb\products_data.json';
  final file = File(jsonPath);
  
  if (!await file.exists()) {
    print('❌ Products JSON file not found: $jsonPath');
    return;
  }
  
  print('🔄 Converting image paths from full to relative...');
  
  try {
    // Read the current JSON
    final jsonContent = await file.readAsString();
    final data = json.decode(jsonContent) as Map<String, dynamic>;
    
    int convertedCount = 0;
    
    // Process each product
    final products = data['products'] as List;
    for (final product in products) {
      final imagePath = product['ImagePath'] as String? ?? '';
      
      if (imagePath.isNotEmpty && imagePath.contains('ASImages')) {
        // Convert to relative path
        final asImagesIndex = imagePath.indexOf('ASImages');
        final relativePath = imagePath.substring(asImagesIndex);
        
        product['ImagePath'] = relativePath;
        convertedCount++;
        
        print('✓ Converted: ${product['ProductName']}');
        print('  Old: $imagePath');
        print('  New: $relativePath');
      }
    }
    
    // Update metadata
    if (data['metadata'] != null) {
      data['metadata']['lastUpdated'] = DateTime.now().toIso8601String();
    }
    
    // Save the updated JSON
    final updatedJson = const JsonEncoder.withIndent('  ').convert(data);
    await file.writeAsString(updatedJson);
    
    print('');
    print('✅ Conversion completed!');
    print('📊 Converted $convertedCount image paths');
    print('💾 Updated file: $jsonPath');
    
  } catch (e) {
    print('❌ Error converting paths: $e');
  }
}