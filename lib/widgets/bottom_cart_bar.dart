import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'micro_animations.dart';

/// Sticky bottom bar shown only when the cart has items for the current
/// store. "N items · ₹total" and the total always come from
/// [itemCount] / [total], which the caller reads live from CartProvider
/// (`cart.itemCountForStore(store.id)` / `cart.totalForStore(store.id)`).
class BottomCartBar extends StatelessWidget {
  final int itemCount;
  final double total;
  final VoidCallback onViewCart;

  const BottomCartBar({
    super.key,
    required this.itemCount,
    required this.total,
    required this.onViewCart,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      elevation: 12,
      shadowColor: Colors.black.withOpacity(0.3),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: InkWell(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        onTap: onViewCart,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    BouncyCount(
                      value: itemCount,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const Text(' items · ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(
                      '₹${total.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const Text(
                'View Cart',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
