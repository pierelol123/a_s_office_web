import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:a_s_office_web/model/Product.dart';
import 'package:a_s_office_web/model/CatalogIntro.dart';
import 'pdf_fonts.dart';
import 'pdf_product_card.dart';

class PdfBuilders {
  static pw.Widget buildIntroPage(CatalogIntro intro) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        // Title
        pw.Text(
          intro.title,
          style: pw.TextStyle(
            font: PdfFonts.hebrewFontBold,
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
          textDirection: pw.TextDirection.rtl,
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 8),
        // Subtitle
        pw.Text(
          intro.subtitle,
          style: pw.TextStyle(
            font: PdfFonts.hebrewFont,
            fontSize: 18,
          ),
          textDirection: pw.TextDirection.rtl,
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 24),
        // Description
        pw.Text(
          intro.description,
          style: pw.TextStyle(
            font: PdfFonts.hebrewFont,
            fontSize: 14,
          ),
          textDirection: pw.TextDirection.rtl,
          textAlign: pw.TextAlign.right,
        ),
        pw.SizedBox(height: 24),
        // Features
        pw.Text(
          'מה אנחנו מציעים:',
          style: pw.TextStyle(
            font: PdfFonts.hebrewFontBold,
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
          textDirection: pw.TextDirection.rtl,
        ),
        pw.SizedBox(height: 12),
        ...intro.features.map((feature) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 8),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Expanded(
                child: pw.Text(
                  feature,
                  style: pw.TextStyle(font: PdfFonts.hebrewFont, fontSize: 12),
                  textDirection: pw.TextDirection.rtl,
                  textAlign: pw.TextAlign.right,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Container(
                width: 12,
                height: 12,
                decoration: pw.BoxDecoration(
                  color: PdfColors.green,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Center(
                  child: pw.Container(
                    width: 6,
                    height: 6,
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: pw.BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        )),
        pw.SizedBox(height: 24),
        // Contact info
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue100,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: PdfColors.blue300),
          ),
          child: pw.Column(
            children: [
              pw.Text(
                'צור קשר',
                style: pw.TextStyle(
                  font: PdfFonts.hebrewFontBold,
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                intro.contactInfo,
                style: pw.TextStyle(font: PdfFonts.hebrewFont, fontSize: 12),
                textDirection: pw.TextDirection.rtl,
                textAlign: pw.TextAlign.center,
              ),
            ],
          ),
        ),
        pw.Spacer(),
        // Last updated
        pw.Text(
          'עודכן לאחרונה: ${intro.lastUpdated.day}/${intro.lastUpdated.month}/${intro.lastUpdated.year}',
          style: pw.TextStyle(
            font: PdfFonts.hebrewFont,
            fontSize: 10,
            color: PdfColors.grey600,
          ),
          textDirection: pw.TextDirection.rtl,
        ),
      ],
    );
  }

  static pw.Widget buildIndexPage(CatalogIndex catalogIndex) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        // Title
        pw.Text(
          'תוכן עניינים',
          style: pw.TextStyle(
            font: PdfFonts.hebrewFontBold,
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
          textDirection: pw.TextDirection.rtl,
        ),
        pw.SizedBox(height: 24),
        // Index entries
        _buildIndexEntry('מבוא לקטלוג', 1),
        _buildIndexEntry('תוכן עניינים', 2),
        pw.Divider(),
        ...catalogIndex.sections.map((section) => 
          _buildIndexEntry(
            '${section.title} (${section.productCount} מוצרים)',
            section.pageNumber,
          ),
        ),
        pw.Spacer(),
        // Summary
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            color: PdfColors.green100,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: PdfColors.green300),
          ),
          child: pw.Column(
            children: [
              pw.Text(
                'סיכום הקטלוג',
                style: pw.TextStyle(
                  font: PdfFonts.hebrewFontBold,
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'סך הכל: ${catalogIndex.sections.fold(0, (sum, section) => sum + section.productCount)} מוצרים ב-${catalogIndex.sections.length} עמודים',
                style: pw.TextStyle(font: PdfFonts.hebrewFont, fontSize: 12),
                textDirection: pw.TextDirection.rtl,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget buildSinglePdfPage(
    List<Product> products, 
    int pageNum, 
    Map<Product, pw.ImageProvider?> productImages,
  ) {
    print('      Building single PDF page for page $pageNum with ${products.length} products');
    
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 1),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          // Products list - simplified layout
          pw.Expanded(
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(16),
              child: products.isEmpty 
                ? pw.Center(
                    child: pw.Text(
                      'אין מוצרים בעמוד זה',
                      style: pw.TextStyle(
                        font: PdfFonts.hebrewFont,
                        color: PdfColors.grey400,
                        fontSize: 18,
                      ),
                      textDirection: pw.TextDirection.rtl,
                      textAlign: pw.TextAlign.right,
                    ),
                  )
                : pw.Column(
                  children: products.asMap().entries.map((entry) {
                    int index = entry.key;
                    Product product = entry.value;
                    bool isLast = index == products.length - 1;
                    return PdfProductCard.buildProductCard(product, productImages[product], isLast);
                  }).toList(),
                  ),
            ),
          ),
          
          // Page footer
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(vertical: 5),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue100,
            ),
            child: pw.Text(
              'עמוד $pageNum',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                font: PdfFonts.hebrewFontBold,
                fontWeight: pw.FontWeight.bold,
                fontSize: 9,
              ),
              textDirection: pw.TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildIndexEntry(String title, int pageNum) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            pageNum.toString(),
            style: pw.TextStyle(
              font: PdfFonts.hebrewFontBold,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Expanded(
            child: pw.Container(
              margin: const pw.EdgeInsets.symmetric(horizontal: 16),
              child: pw.Row(
                children: List.generate(20, (index) => pw.Expanded(
                  child: pw.Container(
                    height: 1,
                    color: index.isEven ? PdfColors.grey300 : const PdfColor(0, 0, 0, 0),
                  ),
                )),
              ),
            ),
          ),
          pw.Expanded(
            flex: 3,
            child: pw.Text(
              title,
              style: pw.TextStyle(font: PdfFonts.hebrewFont, fontSize: 12),
              textDirection: pw.TextDirection.rtl,
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}