import 'package:flutter/material.dart';
import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import 'product_image.dart';
import 'rating_badge.dart';

/// Shows a product either as a grid card or as a list tile.
class ProductCard extends StatelessWidget {
  final Product product;
  final bool isGrid;

  const ProductCard({super.key, required this.product, required this.isGrid});

  void _open(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ProductDetailScreen(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = Text(
      '\$${product.price.toStringAsFixed(2)}',
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );

    if (isGrid) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ColoredBox(
                  color: Colors.grey.shade100,
                  child: SizedBox.expand(
                    child: ProductImage(url: product.thumbnail),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [price, RatingBadge(rating: product.rating)],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Row(
          children: [
            SizedBox(
              width: 104,
              height: 104,
              child: ColoredBox(
                color: Colors.grey.shade100,
                child: ProductImage(url: product.thumbnail),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    price,
                    const SizedBox(height: 4),
                    RatingBadge(rating: product.rating),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
