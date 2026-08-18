import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Large, premium-styled search field used at the top of the Home feed.
///
/// Tapping it (when [readOnly] is true) is meant to push a dedicated
/// Search screen; typing directly (when [readOnly] is false) filters
/// the current feed inline. Either mode is supported via [onTap] /
/// [onChanged] so the caller decides the UX.
class PremiumSearchBar extends StatelessWidget {
  final String hintText;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  const PremiumSearchBar({
    super.key,
    this.hintText = 'Search stores, products...',
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.12),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: readOnly ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: readOnly
                    ? Text(
                        hintText,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 15,
                        ),
                      )
                    : TextField(
                        onChanged: onChanged,
                        decoration: InputDecoration(
                          hintText: hintText,
                          hintStyle: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.tune_rounded, color: AppColors.primary, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
