import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Search-within-store field. Placeholder dynamically reads
/// "Search in {storeName}" — filtering happens live via [onChanged].
class StoreSearchBar extends StatelessWidget {
  final String storeName;
  final ValueChanged<String> onChanged;

  const StoreSearchBar({super.key, required this.storeName, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.10),
      borderRadius: BorderRadius.circular(14),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Search in $storeName',
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: AppColors.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}
