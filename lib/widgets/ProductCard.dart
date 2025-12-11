import 'package:flutter/material.dart';
import 'package:a_s_office_web/model/Product.dart';
import 'package:a_s_office_web/model/ImageUtils.dart';

// ========== TEXT SIZE CONFIGURATION ==========
// Normal Layout Text Sizes (INCREASED)
const double _NORMAL_TITLE_SIZE = 24.0; // Increased from 20.0
const double _NORMAL_DESCRIPTION_SIZE = 20.0; // Increased from 18.0
const double _NORMAL_PRICE_SIZE = 18.0; // Increased from 16.0
const double _NORMAL_SKU_SIZE = 14.0; // Increased from 12.0
const double _NORMAL_BUTTON_TEXT_SIZE = 16.0; // Increased from 14.0
const double _NORMAL_ERROR_TEXT_SIZE = 14.0; // Increased from 12.0
const double _NORMAL_LOADING_TEXT_SIZE = 14.0; // Increased from 12.0
const double _NORMAL_PLACEHOLDER_TEXT_SIZE = 14.0; // Increased from 12.0

// Compact Layout Text Sizes (INCREASED)
const double _COMPACT_TITLE_SIZE = 20.0; // Increased from 16.0
const double _COMPACT_DESCRIPTION_SIZE = 16.0; // Increased from 14.0
const double _COMPACT_PRICE_SIZE = 16.0; // Increased from 14.0
const double _COMPACT_SKU_SIZE = 12.0; // Increased from 10.0
const double _COMPACT_BUTTON_TEXT_SIZE = 14.0; // Increased from 12.0
const double _COMPACT_ERROR_TEXT_SIZE = 12.0; // Increased from 10.0
const double _COMPACT_LOADING_TEXT_SIZE = 12.0; // Increased from 10.0
const double _COMPACT_PLACEHOLDER_TEXT_SIZE = 12.0; // Increased from 10.0

// Variants Table Text Sizes (NEW - BIGGER)
const double _NORMAL_VARIANTS_HEADER_SIZE = 14.0; // New - bigger headers
const double _NORMAL_VARIANTS_TEXT_SIZE = 12.0; // New - bigger variant text
const double _COMPACT_VARIANTS_HEADER_SIZE = 12.0; // New - bigger headers
const double _COMPACT_VARIANTS_TEXT_SIZE = 11.0; // New - bigger variant text

// Icon Sizes
const double _NORMAL_ICON_SIZE = 22.0; // Increased from 20.0
const double _COMPACT_ICON_SIZE = 18.0; // Increased from 16.0
const double _NORMAL_ERROR_ICON_SIZE = 45.0; // Increased from 40.0
const double _COMPACT_ERROR_ICON_SIZE = 35.0; // Increased from 30.0
const double _NORMAL_PLACEHOLDER_ICON_SIZE = 45.0; // Increased from 40.0
const double _COMPACT_PLACEHOLDER_ICON_SIZE = 35.0; // Increased from 30.0

// =============================================

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool isCompact;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onDelete,
    this.isCompact = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  // ADD: Method to show delete confirmation dialog
  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.red[600]),
              const SizedBox(width: 8),
              const Text('אישור מחיקה'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'האם אתה בטוח שברצונך למחוק את המוצר?',
                style: const TextStyle(fontSize: 16),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'שם המוצר: ${widget.product.productName}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red[800],
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    if (widget.product.productSku != null && widget.product.productSku!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'מק״ט: ${widget.product.productSku}',
                        style: TextStyle(color: Colors.red[700]),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                    if (widget.product.category != null && widget.product.category!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'קטגוריה: ${widget.product.category}',
                        style: TextStyle(color: Colors.blue[700]),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      'עמוד: ${widget.product.pageNumber}',
                      style: TextStyle(color: Colors.red[700]),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'פעולה זו לא ניתנת לביטול!',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.red[600],
                  fontWeight: FontWeight.bold,
                ),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
          actions: [
            // Cancel button
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.cancel),
              label: const Text('ביטול'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey[600],
              ),
            ),
            // Delete button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onDelete();
              },
              icon: const Icon(Icons.delete),
              label: const Text('מחק'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[300]!, width: 1),
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(widget.isCompact ? 12 : 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Main content row with image and product info
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left side: Action buttons (delete + edit) - BIGGER BUTTONS
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _showDeleteConfirmation, // UPDATED: Call confirmation dialog
                        icon: const Icon(Icons.delete_outline),
                        color: Colors.red[600],
                        iconSize: widget.isCompact ? 28 : 32,
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        tooltip: 'מחק מוצר',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.red[50],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      IconButton(
                        onPressed: widget.onTap,
                        icon: const Icon(Icons.edit),
                        color: Colors.blue[600],
                        iconSize: widget.isCompact ? 28 : 32,
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        tooltip: 'ערוך מוצר',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.blue[50],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(width: 16), // INCREASED: From 12 to 16 for more space
                  
                  // Center: Product information
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Product name (BIGGER FONT)
                        Text(
                          widget.product.productName,
                          style: TextStyle(
                            fontSize: widget.isCompact ? _COMPACT_TITLE_SIZE : _NORMAL_TITLE_SIZE,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        const SizedBox(height: 10), // Slightly more space
                        
                        // Description (BIGGER FONT)
                        if (widget.product.description.isNotEmpty) ...[
                          Text(
                            widget.product.description,
                            style: TextStyle(
                              fontSize: widget.isCompact ? _COMPACT_DESCRIPTION_SIZE : _NORMAL_DESCRIPTION_SIZE,
                              color: Colors.grey[700],
                            ),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            maxLines: widget.isCompact ? 2 : 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10), // Slightly more space
                        ],
                        
                        // SKU if available (BIGGER FONT)
                        if (widget.product.productSku != null && widget.product.productSku!.isNotEmpty) ...[
                          Text(
                            'מק״ט: ${widget.product.productSku}',
                            style: TextStyle(
                              fontSize: widget.isCompact ? _COMPACT_SKU_SIZE : _NORMAL_SKU_SIZE,
                              color: Colors.grey[600],
                            ),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 10), // Slightly more space
                        ],
                        
                        // Category if available
                        if (widget.product.category != null && widget.product.category!.isNotEmpty) ...[
                          Text(
                            'קטגוריה: ${widget.product.category}',
                            style: TextStyle(
                              fontSize: widget.isCompact ? _COMPACT_SKU_SIZE : _NORMAL_SKU_SIZE,
                              color: Colors.blue[700],
                            ),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 10), // Slightly more space
                        ],
                        
                        // Variants section (BIGGER FONTS)
                        if (widget.product.hasVariants) ...[
                          _buildVariantsDisplay(),
                          const SizedBox(height: 10), // Slightly more space
                        ],
                        
                        // Footer with ONLY price (REMOVED: ID and page number)
                        _buildFooter(),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 16), // INCREASED: From 12 to 16
                  
                  // Right side: Product image (BIGGER)
                  _buildImageSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    final imageSize = widget.isCompact ? 120.0 : 180.0; // INCREASED: From 90/140 to 120/180
    
    return Container(
      width: imageSize,
      height: imageSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!, width: 1),
        color: Colors.grey[200], // CHANGED: From grey[50] to grey[200] for visible background
        // Enhanced shadow
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.4), // INCREASED: From 0.3 to 0.4
            spreadRadius: 3, // INCREASED: From 2 to 3
            blurRadius: 8, // INCREASED: From 5 to 8
            offset: const Offset(0, 4), // INCREASED: From 3 to 4
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: widget.product.imagePath.isNotEmpty
            ? _buildProductImage()
            : _buildImagePlaceholder(),
      ),
    );
  }

  // RESTORED: Original image building method using ImageUtils
  Widget _buildProductImage() {
    return ImageUtils.buildImageWithFallback(
      imagePath: widget.product.imagePath,
      fit: BoxFit.contain, // CHANGED: From cover to contain - shows whole image
      errorBuilder: (context, error, stackTrace) {
        print('Error loading image for product ${widget.product.productName}: $error');
        return _buildImageError();
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildImageLoading();
      },
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: Colors.grey[100],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: widget.isCompact ? _COMPACT_PLACEHOLDER_ICON_SIZE : _NORMAL_PLACEHOLDER_ICON_SIZE,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 6), // Slightly more space
          Text(
            'אין תמונה',
            style: TextStyle(
              fontSize: widget.isCompact ? _COMPACT_PLACEHOLDER_TEXT_SIZE : _NORMAL_PLACEHOLDER_TEXT_SIZE,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildImageError() {
    return Container(
      color: Colors.red[50],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image,
            size: widget.isCompact ? _COMPACT_ERROR_ICON_SIZE : _NORMAL_ERROR_ICON_SIZE,
            color: Colors.red[400],
          ),
          const SizedBox(height: 6), // Slightly more space
          Text(
            'שגיאה בטעינה',
            style: TextStyle(
              fontSize: widget.isCompact ? _COMPACT_ERROR_TEXT_SIZE : _NORMAL_ERROR_TEXT_SIZE,
              color: Colors.red[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildImageLoading() {
    return Container(
      color: Colors.blue[50],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: widget.isCompact ? 24 : 28, // Bigger loading indicator
            height: widget.isCompact ? 24 : 28,
            child: CircularProgressIndicator(
              strokeWidth: 3, // Thicker stroke
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[400]!),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'טוען...',
            style: TextStyle(
              fontSize: widget.isCompact ? _COMPACT_LOADING_TEXT_SIZE : _NORMAL_LOADING_TEXT_SIZE,
              color: Colors.blue[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVariantsDisplay() {
    if (!widget.product.hasVariants) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header (BIGGER FONTS)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isCompact ? 10 : 14, // More padding
              vertical: widget.isCompact ? 8 : 10, // More padding
            ),
            decoration: BoxDecoration(
              color: Colors.blue[100],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(7),
                topRight: Radius.circular(7),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'גוון',
                    style: TextStyle(
                      fontSize: widget.isCompact ? _COMPACT_VARIANTS_HEADER_SIZE : _NORMAL_VARIANTS_HEADER_SIZE,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                  ),
                ),
                Container(
                  width: 1,
                  height: 14, // Taller divider
                  color: Colors.blue[300],
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'מק״ט',
                    style: TextStyle(
                      fontSize: widget.isCompact ? _COMPACT_VARIANTS_HEADER_SIZE : _NORMAL_VARIANTS_HEADER_SIZE,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          
          // Variants list (BIGGER FONTS)
          ...widget.product.variants.asMap().entries.map((entry) {
            final index = entry.key;
            final variant = entry.value;
            
            return Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isCompact ? 10 : 14, // More padding
                vertical: widget.isCompact ? 6 : 8, // More padding
              ),
              decoration: BoxDecoration(
                color: index.isEven ? Colors.white : Colors.blue[25],
                border: index < widget.product.variants.length - 1
                    ? Border(bottom: BorderSide(color: Colors.blue[200]!, width: 0.5))
                    : null,
              ),
              child: IntrinsicHeight(
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    // SKU Column (BIGGER FONT)
                    Expanded(
                      flex: 2,
                      child: Text(
                        variant.sku.isNotEmpty ? variant.sku : 'ללא מק״ט',
                        style: TextStyle(
                          fontSize: widget.isCompact ? _COMPACT_VARIANTS_TEXT_SIZE : _NORMAL_VARIANTS_TEXT_SIZE,
                          color: variant.sku.isNotEmpty 
                              ? Colors.blue[700] 
                              : Colors.grey[500],
                          fontWeight: variant.sku.isNotEmpty 
                              ? FontWeight.w600 
                              : FontWeight.normal,
                          fontStyle: variant.sku.isEmpty 
                              ? FontStyle.italic 
                              : FontStyle.normal,
                        ),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                    // Divider
                    Container(
                      width: 1,
                      color: Colors.blue[200],
                    ),
                    
                    // Color Column (BIGGER FONT)
                    Expanded(
                      flex: 3,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (variant.colorHex != null) ...[
                            Container(
                              width: widget.isCompact ? 12 : 16, // Bigger color indicator
                              height: widget.isCompact ? 12 : 16,
                              decoration: BoxDecoration(
                                color: _parseColorHex(variant.colorHex!),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.grey[400]!, width: 1),
                              ),
                            ),
                            const SizedBox(width: 6), // More space
                          ],
                          Flexible(
                            child: Text(
                              variant.color.isNotEmpty ? variant.color : 'ללא צבע',
                              style: TextStyle(
                                fontSize: widget.isCompact ? _COMPACT_VARIANTS_TEXT_SIZE : _NORMAL_VARIANTS_TEXT_SIZE,
                                color: variant.color.isNotEmpty 
                                    ? Colors.grey[800] 
                                    : Colors.grey[500],
                                fontStyle: variant.color.isEmpty 
                                    ? FontStyle.italic 
                                    : FontStyle.normal,
                              ),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Color _parseColorHex(String hexColor) {
    try {
      String cleanHex = hexColor.replaceAll('#', '');
      if (cleanHex.length == 6) {
        cleanHex = 'FF$cleanHex';
      }
      return Color(int.parse(cleanHex, radix: 16));
    } catch (e) {
      return Colors.grey[400]!;
    }
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: widget.isCompact ? 10 : 14), // More space
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center, // CHANGED: Center the price
        children: [
          // REMOVED: Page info and ID columns
          // ONLY show price if it's greater than 0 (REMOVED: מחיר לפי פנייה)
          if (widget.product.productPrice > 0)
            Text(
              '₪${widget.product.productPrice.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: widget.isCompact ? _COMPACT_PRICE_SIZE : _NORMAL_PRICE_SIZE,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
              textDirection: TextDirection.rtl,
            ),
        ],
      ),
    );
  }
}