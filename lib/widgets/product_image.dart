import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const ProductImage({super.key, required this.url, this.fit = BoxFit.contain});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const Center(child: Icon(Icons.image_not_supported_outlined));
    }
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final total = progress.expectedTotalBytes;
        return Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            value: total == null ? null : progress.cumulativeBytesLoaded / total,
          ),
        );
      },
      errorBuilder: (context, error, stack) =>
          const Center(child: Icon(Icons.broken_image_outlined)),
    );
  }
}
