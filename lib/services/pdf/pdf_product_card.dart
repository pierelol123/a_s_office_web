import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:a_s_office_web/model/Product.dart';
import 'pdf_fonts.dart';
import 'pdf_variants_table.dart';

class PdfProductCard {
  static pw.Widget buildProductCard(Product product, pw.ImageProvider? productImage, bool isLast) {
    print('        Building product card for: ${product.productName}');
    
    try {
      return pw.Container(
        margin: pw.EdgeInsets.only(bottom: isLast ? 0 : 15),
        padding: const pw.EdgeInsets.all(20),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300, width: 2.0),
          borderRadius: pw.BorderRadius.circular(12),
          color: PdfColors.white,
          boxShadow: [
            pw.BoxShadow(
              color: PdfColors.grey200,
              offset: const PdfPoint(0, 3),
              blurRadius: 6,
            ),
          ],
        ),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Content (right side in RTL)
            pw.Expanded(
              flex: 3,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  // FIXED CONTENT SECTION - Essential content with larger fonts
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      // Product name - GUARANTEED - LARGER
                      pw.Text(
                        product.productName,
                        style: pw.TextStyle(
                          font: PdfFonts.hebrewFontBold,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 18,
                        ),
                        textDirection: pw.TextDirection.rtl,
                        textAlign: pw.TextAlign.right,
                        maxLines: 2,
                      ),
                      pw.SizedBox(height: 4),
                      
                      // Description - GUARANTEED - LARGER
                      if (product.description.isNotEmpty) ...[
                        pw.Text(
                          product.description,
                          style: pw.TextStyle(
                            font: PdfFonts.hebrewFont,
                            fontSize: 14,
                            color: PdfColors.grey700,
                          ),
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.right,
                          maxLines: product.hasVariants ? 2 : 4,
                        ),
                        pw.SizedBox(height: 4),
                      ],
                      
                      // SKU - GUARANTEED - LARGER
                      if (product.productSku != null && product.productSku!.isNotEmpty) ...[
                        pw.Text(
                          'מק״ט: ${product.productSku}',
                          style: pw.TextStyle(
                            font: PdfFonts.hebrewFont,
                            fontSize: 12,
                            color: PdfColors.grey600,
                          ),
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.right,
                        ),
                        pw.SizedBox(height: 4),
                      ],
                    ],
                  ),
                  
                  // VARIANTS SECTION - Only for products with variants
                  if (product.hasVariants) ...[
                    pw.Container(
                      width: double.infinity,
                      child: PdfVariantsTable.buildVariantsTable(product),
                    ),
                    pw.SizedBox(height: 4),
                  ],
                ],
              ),
            ),
            pw.SizedBox(width: 16),
            // Image section (left side in RTL)
            pw.Expanded(
              flex: 1,
              child: _buildImageSection(productImage),
            ),
          ],
        ),
      );
    } catch (e) {
      print('        ✗ Error building product card for ${product.productName}: $e');
      rethrow;
    }
  }

  static pw.Widget _buildImageSection(pw.ImageProvider? productImage) {
    // Simplified - use fixed height for now
    const double imageHeight = 150.0;
    
    if (productImage != null) {
      return pw.Container(
        height: imageHeight,
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300, width: 2.0),
          borderRadius: pw.BorderRadius.circular(10),
          color: PdfColor.fromHex('#F9FAFB'),
        ),
        child: pw.ClipRRect(
          child: pw.Image(
            productImage,
            fit: pw.BoxFit.contain,
            height: imageHeight,
          ),
        ),
      );
    } else {
      return pw.Container(
        height: imageHeight,
        decoration: pw.BoxDecoration(
          color: PdfColors.grey200,
          borderRadius: pw.BorderRadius.circular(10),
          border: pw.Border.all(color: PdfColors.grey300, width: 2.0),
        ),
        child: pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Container(
                width: 40,
                height: 40,
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey400,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Center(
                  child: pw.Text(
                    'IMG',
                    style: pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'אין תמונה',
                style: pw.TextStyle(
                  font: PdfFonts.hebrewFont,
                  fontSize: 12,
                  color: PdfColors.grey600,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
            ],
          ),
        ),
      );
    }
  }
}