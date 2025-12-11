import 'dart:ui';
import 'package:a_s_office_web/model/Product.dart';
import 'package:flutter/material.dart';

class PdfCapacityCalculator {
  static PdfPageCapacity calculatePageCapacity(List<Product> products) {
    if (products.isEmpty) {
      return PdfPageCapacity(
        canFitInSinglePage: true,
        estimatedHeight: 50,
        availableHeight: 900, // Approximate page height
        utilizationPercentage: 0.0,
        productHeights: [],
        warnings: [],
      );
    }
    
    // Simplified calculation - just basic estimates for now
    List<String> warnings = [];
    
    for (final product in products) {
      // Check for potential issues
      if (product.productName.length > 100) {
        warnings.add('${product.productName} - שם ארוך מדי');
      }
      if (product.description.length > 500) {
        warnings.add('${product.productName} - תיאור ארוך מדי');
      }
      if (product.variants.length > 8) {
        warnings.add('${product.productName} - יותר מ-8 וריאציות');
      }
    }
    
    // Simple estimate: assume each product takes ~200px
    final estimatedHeight = products.length * 200.0;
    final availableHeight = 900.0; // Rough page height
    final canFit = estimatedHeight <= availableHeight;
    final utilizationPercentage = (estimatedHeight / availableHeight * 100).clamp(0.0, 200.0);
    
    return PdfPageCapacity(
      canFitInSinglePage: canFit,
      estimatedHeight: estimatedHeight,
      availableHeight: availableHeight,
      utilizationPercentage: utilizationPercentage,
      productHeights: List.filled(products.length, 200.0), // Simple uniform height
      warnings: warnings,
    );
  }
}

class PdfPageCapacity {
  final bool canFitInSinglePage;
  final double estimatedHeight;
  final double availableHeight;
  final double utilizationPercentage;
  final List<double> productHeights;
  final List<String> warnings;
  
  const PdfPageCapacity({
    required this.canFitInSinglePage,
    required this.estimatedHeight,
    required this.availableHeight,
    required this.utilizationPercentage,
    required this.productHeights,
    required this.warnings,
  });
  
  String get statusText {
    if (canFitInSinglePage) {
      if (utilizationPercentage < 50) {
        return 'מקום רב';
      } else if (utilizationPercentage < 80) {
        return 'מתאים';
      } else {
        return 'כמעט מלא';
      }
    } else {
      return 'חורג מעמוד';
    }
  }
  
  Color get statusColor {
    if (canFitInSinglePage) {
      if (utilizationPercentage < 50) {
        return Colors.green;
      } else if (utilizationPercentage < 80) {
        return Colors.blue;
      } else {
        return Colors.orange;
      }
    } else {
      return Colors.red;
    }
  }
  
  IconData get statusIcon {
    if (canFitInSinglePage) {
      if (utilizationPercentage < 50) {
        return Icons.check_circle;
      } else if (utilizationPercentage < 80) {
        return Icons.info;
      } else {
        return Icons.warning;
      }
    } else {
      return Icons.error;
    }
  }
}