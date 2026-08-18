/// Core data model for a product sold by a store on SouLocal.
///
/// ProductCard and every other widget in the Store + Product Listing
/// module render EXCLUSIVELY from this model, sourced through
/// [LocalProductRepository]. No product info is ever hardcoded inside
/// a widget.
class Product {
  final String id;

  /// Matches [Store.id] — products are filtered with
  /// `product.storeId == selectedStore.id`.
  final String storeId;

  final String name;
  final String description;

  /// e.g. "500 g", "1 L", "6 pcs".
  final String unit;

  /// Category used for the dynamic category filter rail, e.g.
  /// "Fruits", "Vegetables", "Snacks", "Medicines", "Mutton".
  final String category;

  final String? imageUrl;

  final double originalPrice;

  /// Null when the product has no active discount.
  final double? discountPrice;

  final int availableQuantity;

  const Product({
    required this.id,
    required this.storeId,
    required this.name,
    required this.description,
    required this.unit,
    required this.category,
    required this.originalPrice,
    required this.availableQuantity,
    this.imageUrl,
    this.discountPrice,
  });

  bool get isOutOfStock => availableQuantity <= 0;

  bool get hasDiscount => discountPrice != null && discountPrice! < originalPrice;

  /// Effective price used for cart totals.
  double get effectivePrice => hasDiscount ? discountPrice! : originalPrice;

  /// Whole-number percentage off, e.g. 13 for 13% OFF. Null if no discount.
  int? get discountPercent {
    if (!hasDiscount) return null;
    return (((originalPrice - discountPrice!) / originalPrice) * 100).round();
  }

  bool matchesQuery(String query) {
    if (query.trim().isEmpty) return true;
    final q = query.toLowerCase();
    return name.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q);
  }

  bool matchesCategory(String? categoryFilter) {
    if (categoryFilter == null || categoryFilter.isEmpty || categoryFilter == 'All') {
      return true;
    }
    return category.toLowerCase() == categoryFilter.toLowerCase();
  }
}
