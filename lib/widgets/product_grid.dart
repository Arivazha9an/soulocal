import 'package:flutter/material.dart';
import 'product.dart';
import 'micro_animations.dart';
import 'product_card.dart';

/// Premium 2-column product grid. Purely presentational — takes a
/// resolved [products] list (already filtered by category/search
/// upstream) and renders a [ProductCard] per item.
class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final GlobalKey? cartIconKey;

  const ProductGrid({super.key, required this.products, this.cartIconKey});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 310,
      ),
      itemCount: products.length,
      itemBuilder: (context, i) => FadeSlideIn(
        index: i,
        child: ProductCard(product: products[i], cartIconKey: cartIconKey),
      ),
    );
  }
}
