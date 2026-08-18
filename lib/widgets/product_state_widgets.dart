import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_state_widgets.dart' show SkeletonBox;

/// Skeleton placeholder matching ProductCard's layout, shown while
/// products for a store are loading.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(
            aspectRatio: 1,
            child: SkeletonBox(height: double.infinity, borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
          const SizedBox(height: 8),
          const SkeletonBox(width: double.infinity, height: 12),
          const SizedBox(height: 6),
          const SkeletonBox(width: 80, height: 10),
          const SizedBox(height: 8),
          const SkeletonBox(width: 60, height: 14),
          const SizedBox(height: 8),
          SkeletonBox(width: double.infinity, height: 30, borderRadius: BorderRadius.circular(10)),
        ],
      ),
    );
  }
}

/// Grid of skeleton cards shown while [ProductListingScreen] loads.
class ProductGridSkeleton extends StatelessWidget {
  final int itemCount;
  const ProductGridSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: itemCount,
      itemBuilder: (_, __) => const ProductCardSkeleton(),
    );
  }
}

/// Shown when a store has no products at all.
class EmptyStoreState extends StatelessWidget {
  const EmptyStoreState({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), shape: BoxShape.circle),
            child: const Icon(Icons.inventory_2_outlined, size: 34, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text('No products yet', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'This store hasn\'t listed any products yet. Check back soon.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when a search or category filter yields zero products.
class NoProductResultsState extends StatelessWidget {
  final String message;
  final VoidCallback? onClearFilters;

  const NoProductResultsState({super.key, required this.message, this.onClearFilters});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), shape: BoxShape.circle),
            child: const Icon(Icons.search_off_rounded, size: 34, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text('No products found', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
          ),
          if (onClearFilters != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onClearFilters, child: const Text('Clear filters')),
          ],
        ],
      ),
    );
  }
}

/// Shown when product loading fails.
class ProductErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ProductErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(color: Color(0x1AE53935), shape: BoxShape.circle),
            child: const Icon(Icons.wifi_off_rounded, size: 34, color: AppColors.danger),
          ),
          const SizedBox(height: 16),
          Text('Something went wrong', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Banner shown at the top of the product list when the store is
/// currently closed — browsing stays available, ordering is disabled.
class StoreClosedBanner extends StatelessWidget {
  final String? statusNote;
  const StoreClosedBanner({super.key, this.statusNote});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x1AE53935),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.access_time_filled_rounded, color: AppColors.danger, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'This store is currently closed${statusNote != null ? ' · $statusNote' : ''}. You can browse, but ordering is disabled until it reopens.',
              style: const TextStyle(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
