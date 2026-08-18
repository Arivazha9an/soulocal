import 'package:flutter/material.dart';
import 'store.dart';
import '../theme/app_theme.dart';
import 'app_image.dart';
import 'micro_animations.dart';

/// Maps a category's semantic icon key (from [StoreCategory.iconAsset])
/// to a concrete icon. Keeping this mapping centralized means the data
/// layer stays UI-agnostic while widgets stay data-driven.
IconData iconForCategory(String iconAsset) {
  switch (iconAsset) {
    case 'grocery':
      return Icons.shopping_basket_rounded;
    case 'pharmacy':
      return Icons.local_pharmacy_rounded;
    case 'meat':
      return Icons.set_meal_rounded;
    case 'electrical':
      return Icons.electrical_services_rounded;
    case 'milk':
      return Icons.emoji_food_beverage_rounded;
    default:
      return Icons.storefront_rounded;
  }
}

/// A single tappable quick-category chip, e.g. "Groceries" or "Pharmacy".
class CategoryCard extends StatelessWidget {
  final StoreCategory category;
  final bool selected;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: 76,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                selected ? AppColors.primary : Colors.black.withOpacity(0.06),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(selected ? 0.10 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withOpacity(0.2)
                    : AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: category.imageUrl != null
                  ? ClipOval(
                      child: SizedBox(
                        width: 50,
                        height: 50,
                        child: AppImage(
                          source: category.imageUrl,
                          fallbackBuilder: (_) => Container(
                            color: AppColors.primary.withOpacity(0.08),
                            child: const Center(
                              child: Icon(
                                Icons.category,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          placeholderBuilder: (_) => Container(
                            color: AppColors.primary.withOpacity(0.08),
                            child: const Center(
                              child: Icon(
                                Icons.category,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : Icon(
                      iconForCategory(category.iconAsset),
                      size: 50,
                      color: selected ? Colors.white : AppColors.primary,
                    ),
            ),
            const SizedBox(height: 2),
            Text(
              category.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontally scrolling rail of [CategoryCard]s, with an "All" entry
/// prepended so users can clear the filter.
class CategoryList extends StatelessWidget {
  final List<StoreCategory> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategorySelected;

  const CategoryList({
    super.key,
    required this.categories,
    required this.onCategorySelected,
    this.selectedCategoryId,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          if (i == 0) {
            return CategoryCard(
              category: const StoreCategory(
                id: 'all',
                label: 'All',
                iconAsset: 'all',
                imageUrl: 'assets/images/categories/all.jpg',
              ),
              selected: selectedCategoryId == null,
              onTap: () => onCategorySelected(null),
            );
          }
          final category = categories[i - 1];
          return CategoryCard(
            category: category,
            selected: selectedCategoryId == category.id,
            onTap: () => onCategorySelected(category.id),
          );
        },
      ),
    );
  }
}
