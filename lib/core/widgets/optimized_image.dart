import 'dart:ui';
import 'package:flutter/material.dart';

class OptimizedImage extends StatelessWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final bool isBlurred;
  final int? cacheWidth;
  final int? cacheHeight;

  const OptimizedImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.isBlurred = false,
    this.cacheWidth,
    this.cacheHeight,
  });

  @override
  Widget build(BuildContext context) {
    final isNetwork = imagePath.startsWith('http://') || imagePath.startsWith('https://');

    Widget imageWidget;
    if (isNetwork) {
      imageWidget = Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth ?? 800,
        cacheHeight: cacheHeight,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: const Color(0xFF221533),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  color: const Color(0xFFFF2A85),
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          // Graceful fallback to local asset or placeholder
          return Container(
            width: width,
            height: height,
            color: const Color(0xFF2B1B3D),
            child: const Center(
              child: Icon(Icons.person, color: Colors.white54, size: 40),
            ),
          );
        },
      );
    } else {
      imageWidget = Image.asset(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth ?? 800,
        cacheHeight: cacheHeight,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: const Color(0xFF2B1B3D),
            child: const Center(
              child: Icon(Icons.person, color: Colors.white54, size: 40),
            ),
          );
        },
      );
    }

    if (isBlurred) {
      imageWidget = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: imageWidget,
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
