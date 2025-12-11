import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:a_s_office_web/model/Product.dart';
import 'pdf_builders.dart';
import 'pdf_fonts.dart';
import 'pdf_image_loader.dart';

class PdfPagePreview extends StatefulWidget {
  final List<Product> products;
  final int pageNumber;

  const PdfPagePreview({
    super.key,
    required this.products,
    required this.pageNumber,
  });

  @override
  State<PdfPagePreview> createState() => _PdfPagePreviewState();
}

class _PdfPagePreviewState extends State<PdfPagePreview> {
  pw.Document? _previewPdf;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _generatePreview();
  }

  @override
  void didUpdateWidget(PdfPagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.products != widget.products || oldWidget.pageNumber != widget.pageNumber) {
      _generatePreview();
    }
  }

  Future<void> _generatePreview() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      print('Generating PDF preview for page ${widget.pageNumber} with ${widget.products.length} products');
      
      // Load fonts
      await PdfFonts.loadHebrewFonts();
      
      // Load images for products
      final productImages = await PdfImageLoader.loadImagesForProducts(widget.products);
      
      // Create PDF document with single page
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(20),
          build: (pw.Context context) => PdfBuilders.buildSinglePdfPage(
            widget.products, 
            widget.pageNumber, 
            productImages,
          ),
        ),
      );

      setState(() {
        _previewPdf = pdf;
        _isLoading = false;
      });
      
      print('PDF preview generated successfully');
    } catch (e) {
      print('Error generating PDF preview: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        height: 600,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[50],
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('יוצר תצוגה מקדימה...'),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Container(
        height: 600,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red[300]!),
          borderRadius: BorderRadius.circular(8),
          color: Colors.red[50],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, color: Colors.red[600], size: 48),
              const SizedBox(height: 16),
              Text(
                'שגיאה ביצירת התצוגה המקדימה',
                style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Colors.red[600], fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _generatePreview,
                child: const Text('נסה שוב'),
              ),
            ],
          ),
        ),
      );
    }

    if (_previewPdf == null) {
      return Container(
        height: 600,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[50],
        ),
        child: const Center(
          child: Text('אין תצוגה מקדימה זמינה'),
        ),
      );
    }

    return Container(
      height: 600,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: PdfPreview(
          build: (format) => _previewPdf!.save(),
          allowSharing: false,
          allowPrinting: false,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,
          maxPageWidth: double.infinity,
          pdfFileName: 'page_${widget.pageNumber}_preview.pdf',
        ),
      ),
    );
  }
}