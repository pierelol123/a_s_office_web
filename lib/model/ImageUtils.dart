import 'package:flutter/material.dart';
import 'dart:io';

class ImageUtils {
  static String convertGoogleDriveUrl(String url) {
    // Check if it's a Google Drive link
    if (url.contains('drive.google.com')) {
      // Extract the file ID from different Google Drive URL formats
      String? fileId;
      
      // Format: https://drive.google.com/file/d/FILE_ID/view?usp=sharing
      if (url.contains('/file/d/')) {
        final regex = RegExp(r'/file/d/([a-zA-Z0-9_-]+)');
        final match = regex.firstMatch(url);
        fileId = match?.group(1);
      }
      
      // Format: https://drive.google.com/open?id=FILE_ID
      if (fileId == null && url.contains('id=')) {
        final regex = RegExp(r'id=([a-zA-Z0-9_-]+)');
        final match = regex.firstMatch(url);
        fileId = match?.group(1);
      }
      
      // Convert to direct image URL
      if (fileId != null) {
        return 'https://drive.google.com/uc?export=view&id=$fileId';
      }
    }
    
    // Return original URL if it's not a Google Drive link or conversion failed
    return url;
  }
  
  static bool isValidImageUrl(String url) {
    if (url.isEmpty) return false;
    
    // Check for common image extensions
    final imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'];
    final lowerUrl = url.toLowerCase();
    
    // Check if URL ends with image extension or is a Google Drive link
    return imageExtensions.any((ext) => lowerUrl.contains(ext)) || 
           url.contains('drive.google.com') ||
           url.contains('uc?export=view&id=');
  }

  // UPDATED: Enhanced buildImageWithFallback method that handles both local files and URLs
  static Widget buildImageWithFallback({
    required String imagePath,
    BoxFit fit = BoxFit.contain, // CHANGED: From cover to contain - shows whole image
    Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
    Widget Function(BuildContext, Widget, ImageChunkEvent?)? loadingBuilder,
  }) {
    if (imagePath.isEmpty) {
      return Container(
        color: Colors.grey[100],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_outlined,
              size: 50, // INCREASED: From 40 to 50
              color: Colors.grey[400],
            ),
            const SizedBox(height: 6),
            Text(
              'אין תמונה',
              style: TextStyle(
                fontSize: 14, // INCREASED: From 12 to 14
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // NEW: Check if it's a local file path (relative or absolute)
    if (_isLocalPath(imagePath)) {
      final fullPath = _convertToFullPath(imagePath);
      return _buildLocalImage(fullPath, fit, errorBuilder, loadingBuilder);
    }

    // Convert Google Drive URLs to direct image URLs
    final processedUrl = convertGoogleDriveUrl(imagePath);
    
    // Try to use CORS proxy for problematic domains
    final corsProxiedUrl = _getCorsProxiedUrl(processedUrl);

    return Container(
      // CHANGED: Simple grey background for image area
      decoration: BoxDecoration(
        color: Colors.grey[200], // Grey background
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      padding: const EdgeInsets.all(6), // INCREASED: From 4 to 6 
      child: Image.network(
        corsProxiedUrl,
        fit: fit, // This will now be BoxFit.contain by default
        errorBuilder: errorBuilder ?? (context, error, stackTrace) {
          print('Error loading image from $corsProxiedUrl: $error');
          return Container(
            color: Colors.red[50],
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.broken_image,
                  size: 50, // INCREASED: From 40 to 50
                  color: Colors.red[400],
                ),
                const SizedBox(height: 6),
                Text(
                  'שגיאה בטעינה',
                  style: TextStyle(
                    fontSize: 14, // INCREASED: From 12 to 14
                    color: Colors.red[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
        loadingBuilder: loadingBuilder ?? (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: Colors.blue[50],
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 32, // INCREASED: From 24 to 32
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[400]!),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'טוען...',
                  style: TextStyle(
                    fontSize: 14, // INCREASED: From 12 to 14
                    color: Colors.blue[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ADDED: CORS proxy helper method
  static String _getCorsProxiedUrl(String originalUrl) {
    final corsProblematicDomains = [
      'drive.google.com',
      'googleusercontent.com', 
      'docs.google.com',
    ];
    
    bool needsProxy = corsProblematicDomains.any((domain) => originalUrl.contains(domain));
    
    if (needsProxy) {
      return 'https://api.allorigins.win/raw?url=${Uri.encodeComponent(originalUrl)}';
    }
    
    return originalUrl;
  }

  // NEW: Check if path is local (relative or absolute)
  static bool _isLocalPath(String imagePath) {
    return imagePath.startsWith('ASImages') ||
           imagePath.startsWith('C:\\') ||
           imagePath.startsWith('/') ||
           (!imagePath.startsWith('http') && imagePath.isNotEmpty);
  }

  // NEW: Convert relative path to full path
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

  // NEW: Helper method to build local file images
  static Widget _buildLocalImage(
    String localPath,
    BoxFit fit,
    Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
    Widget Function(BuildContext, Widget, ImageChunkEvent?)? loadingBuilder,
  ) {
    final file = File(localPath);
    
    return Container(
      // Simple grey background for image area
      decoration: BoxDecoration(
        color: Colors.grey[200],
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      padding: const EdgeInsets.all(6),
      child: FutureBuilder<bool>(
        future: file.exists(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Loading state
            return loadingBuilder?.call(context, Container(), null) ?? 
              Container(
                color: Colors.blue[50],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[400]!),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'בודק קובץ...',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
          }

          if (snapshot.hasError || !snapshot.data!) {
            // Error state - file doesn't exist
            return errorBuilder?.call(context, 'File not found', null) ??
              Container(
                color: Colors.red[50],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.broken_image,
                      size: 50,
                      color: Colors.red[400],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'קובץ לא נמצא',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (localPath.length > 30) ...[
                      const SizedBox(height: 4),
                      Text(
                        '...${localPath.substring(localPath.length - 30)}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.red[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              );
          }

          // Success state - show local file image
          return Image.file(
            file,
            fit: fit,
            errorBuilder: errorBuilder ?? (context, error, stackTrace) {
              print('Error loading local image from $localPath: $error');
              return Container(
                color: Colors.red[50],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.broken_image,
                      size: 50,
                      color: Colors.red[400],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'שגיאה בטעינה',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}