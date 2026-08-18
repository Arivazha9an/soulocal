import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'product.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import 'app_image.dart';
import 'quantity_selector.dart';
import 'fly_to_cart.dart';
import 'sparkle_burst.dart';

/// Premium product card for the 2-column grid.
///
/// Every visible field — image, discount badge, name, description,
/// unit, prices, stock status — comes from [product]. Quantity is
/// always read live from [CartProvider]; ProductCard never keeps its
/// own fake quantity state.
class ProductCard extends StatelessWidget {
  final Product product;
  final GlobalKey? cartIconKey;

  /// Key on this card's "Add" button so we can get its screen position
  /// for the FlyToCart animation origin.
  final GlobalKey _addButtonKey = GlobalKey();

  ProductCard({super.key, required this.product, this.cartIconKey});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final quantity = cart.quantityOf(product.id);
    final outOfStock = product.isOutOfStock;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 1.5,
      shadowColor: Colors.black.withOpacity(0.08),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Opacity(
              opacity: outOfStock ? 0.5 : 1,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: AppImage(
                        source: product.imageUrl,
                        fallbackBuilder: (_) => _fallback(),
                        placeholderBuilder: (_) => Container(
                          color: AppColors.primary.withOpacity(0.08),
                          alignment: Alignment.center,
                          child: const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (product.hasDiscount)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${product.discountPercent}% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (outOfStock)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Out of stock',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.danger),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87),
                  ),
                  const SizedBox(height: 2),
                  Expanded(
                    child: Text(
                      product.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                          height: 1.3),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.unit,
                    style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                if (product.hasDiscount) ...[
                  Text(
                    '₹${product.discountPrice!.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '₹${product.originalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ] else
                  Text(
                    '₹${product.originalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              key: _addButtonKey,
              child: QuantitySelector(
                product: product,
                quantity: quantity,
                onAdd: () {
                  cart.addProduct(product);
                  _triggerFlyToCart(context);
                },
                onIncrement: () {
                  cart.increment(product);
                  _triggerSparkle(context);
                },
                onDecrement: () => cart.decrement(product.id),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _triggerFlyToCart(BuildContext context) {
    final cartBox =
        cartIconKey?.currentContext?.findRenderObject() as RenderBox?;
    final myBox =
        _addButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (cartBox == null || myBox == null) return;
    final from = myBox.localToGlobal(myBox.size.center(Offset.zero));
    final to = cartBox.localToGlobal(cartBox.size.center(Offset.zero));
    FlyToCart.animate(
      context,
      from: from,
      to: to,
      icon: Icons.shopping_bag_rounded,
      color: AppColors.primary,
    );
  }

  void _triggerSparkle(BuildContext context) {
    final box = _addButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    SparkleBurst.show(context, center, color: AppColors.primary);
  }

  Widget _fallback() {
    return Container(
      color: AppColors.primary.withOpacity(0.08),
      child: const Center(
          child: Icon(Icons.shopping_bag_outlined,
              color: AppColors.primary, size: 26)),
    );
  }
}
