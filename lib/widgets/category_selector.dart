import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Horizontal category rail built dynamically from the categories present
/// in the current store's products (plus an "All" entry). Categories
/// with zero products are never shown — the caller only passes in
/// categories that actually exist for this store.
class CategorySelector extends StatelessWidget {
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;

  const CategorySelector({
    super.key,
    required this.categories,
    required this.onSelected,
    this.selectedCategory,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final label = i == 0 ? 'All' : categories[i - 1];
          final selected = i == 0 ? selectedCategory == null : selectedCategory == label;
          return ChoiceChip(
            label: Text(label),
            selected: selected,
            onSelected: (_) => onSelected(i == 0 ? null : label),
            selectedColor: AppColors.primary,
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            backgroundColor: AppColors.bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: selected ? AppColors.primary : Colors.black12),
            ),
          );
        },
      ),
    );
  }
}
