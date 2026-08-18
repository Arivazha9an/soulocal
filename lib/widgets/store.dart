/// Core data models for SouLocal's store/category/promo layer.
///
/// [Store], [StoreCategory], and [PromoBanner] are defined here so every
/// widget and repository can import from a single source of truth.
library;

import 'package:flutter/material.dart';

/// A store listed on SouLocal.
class Store {
  final String id;
  final String name;
  final String category;

  /// Tags used for the category quick-filter rail (e.g. ['Groceries', 'Fruits']).
  final List<String> tags;

  /// Remote image shown as the full-bleed store header background.
  final String? imageUrl;

  /// Small square logo shown in the store card and header.
  final String? logoUrl;

  /// Fallback icon if no logoUrl is available
  final IconData icon;
  final Color iconColor;

  final bool isOpen;

  /// Human-readable note shown when closed, e.g. "Opens 7:00 AM".
  final String? statusNote;

  /// Minimum order value in ₹ (0 = no minimum).
  final double minOrder;

  /// Estimated delivery duration in minutes, used to compute [deliveryTimeLabel].
  final int deliveryTimeMinutes;

  /// One-line delivery fee / policy string, e.g. "Free delivery above ₹199".
  final String deliveryInfo;

  /// Delivery fee used by the cart
  final double deliveryFee;

  final double rating;
  final int ratingCount;

  /// Distance from the user's location in km.
  final double distanceKm;

  final String address;

  const Store({
    required this.id,
    required this.name,
    required this.category,
    this.tags = const [],
    this.imageUrl,
    this.logoUrl,
    this.icon = Icons.store,
    this.iconColor = Colors.grey,
    required this.isOpen,
    this.statusNote,
    this.minOrder = 0,
    this.deliveryTimeMinutes = 30,
    this.deliveryInfo = '',
    this.deliveryFee = 0,
    this.rating = 0,
    this.ratingCount = 0,
    this.distanceKm = 0,
    this.address = '',
  });

  // ── Computed display labels ──────────────────────────────────────────────

  /// e.g. "18-25 min"
  String get deliveryTimeLabel {
    final lo = deliveryTimeMinutes;
    final hi = (lo * 1.4).round();
    return '$lo-$hi min';
  }

  /// Alias for deliveryTimeLabel to fix existing references
  String get deliveryTime => deliveryTimeLabel;

  /// e.g. "₹99 min" or "No minimum"
  String get minOrderLabel =>
      minOrder > 0 ? '₹${minOrder.toStringAsFixed(0)} min' : 'No minimum';

  /// e.g. "0.8 km"
  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';

  // ── Filter helpers ───────────────────────────────────────────────────────

  /// Returns true if this store belongs to [category].
  /// Null / empty category always matches (show all).
  bool matchesCategory(String? category) {
    if (category == null || category.isEmpty) return true;
    final q = category.toLowerCase();
    return this.category.toLowerCase() == q ||
        tags.any((t) => t.toLowerCase() == q);
  }

  /// Returns true if name, category, or address contain [query].
  /// Empty query always matches (show all).
  bool matchesQuery(String query) {
    if (query.trim().isEmpty) return true;
    final q = query.toLowerCase();
    return name.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        address.toLowerCase().contains(q);
  }
}

// ── Supporting models ────────────────────────────────────────────────────────

/// A quick-filter category chip shown in the Home screen rail.
class StoreCategory {
  final String id;
  final String label;

  /// Semantic icon key resolved by [iconForCategory] in category_card.dart.
  final String iconAsset;
  
  /// Network image URL for the category.
  final String? imageUrl;

  const StoreCategory({
    required this.id,
    required this.label,
    required this.iconAsset,
    this.imageUrl,
  });
}

/// A promotional banner displayed in the Home screen carousel.
class PromoBanner {
  final String id;
  final String title;
  final String subtitle;

  /// Two hex colour strings used to build a left-to-right gradient,
  /// e.g. ['#2E7D32', '#1B5E20'].
  final List<String> gradientHexColors;

  const PromoBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.gradientHexColors,
  });
}
