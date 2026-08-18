import '../widgets/product.dart';

/// Result wrapper so the UI can express loading / loaded / empty / error
/// states without exceptions leaking into widgets.
enum ProductLoadStatus { loading, loaded, empty, error }

class ProductLoadResult {
  final ProductLoadStatus status;
  final List<Product> products;
  final String? errorMessage;

  const ProductLoadResult._(this.status, this.products, this.errorMessage);

  factory ProductLoadResult.loading() =>
      const ProductLoadResult._(ProductLoadStatus.loading, [], null);

  factory ProductLoadResult.loaded(List<Product> products) =>
      ProductLoadResult._(
          products.isEmpty ? ProductLoadStatus.empty : ProductLoadStatus.loaded,
          products,
          null);

  factory ProductLoadResult.error(String message) =>
      ProductLoadResult._(ProductLoadStatus.error, [], message);
}

/// The single source of truth for all product data in the Store +
/// Product Listing module.
///
/// One reusable [ProductListingScreen] works for every store because it
/// always asks this repository for `storeId == selectedStore.id` — there
/// is no per-store screen and no product data hardcoded inside widgets.
class LocalProductRepository {
  LocalProductRepository._();
  static final LocalProductRepository instance = LocalProductRepository._();

  static final List<Product> _products = [
    // ---- Pazhamudir Store (Groceries / Fruits / Vegetables / Snacks / Milk / Essentials)
    const Product(
      id: 'p_pz_1',
      storeId: 'store_pazhamudir',
      name: 'Fresh Bananas',
      description: 'Naturally ripened robusta bananas, farm fresh.',
      unit: '1 dozen',
      category: 'Fruits',
      imageUrl: 'assets/images/products/fresh_bananas.jpg',
      originalPrice: 60,
      discountPrice: 48,
      availableQuantity: 40,
    ),
    const Product(
      id: 'p_pz_2',
      storeId: 'store_pazhamudir',
      name: 'Tomato',
      description: 'Juicy, farm-picked tomatoes ideal for gravies.',
      unit: '1 kg',
      category: 'Vegetables',
      imageUrl: 'assets/images/products/tomato.jpg',
      originalPrice: 45,
      availableQuantity: 25,
    ),
    const Product(
      id: 'p_pz_3',
      storeId: 'store_pazhamudir',
      name: 'Onion',
      description: 'Premium quality onions, hand sorted.',
      unit: '1 kg',
      category: 'Vegetables',
      imageUrl: 'assets/images/products/onion.jpg',
      originalPrice: 40,
      discountPrice: 34,
      availableQuantity: 0,
    ),
    const Product(
      id: 'p_pz_4',
      storeId: 'store_pazhamudir',
      name: 'Basmati Rice',
      description: 'Aged long-grain basmati rice, aromatic and fluffy.',
      unit: '5 kg',
      category: 'Groceries',
      imageUrl: 'assets/images/products/basmati_rice.jpg',
      originalPrice: 620,
      discountPrice: 549,
      availableQuantity: 18,
    ),
    const Product(
      id: 'p_pz_5',
      storeId: 'store_pazhamudir',
      name: 'Toor Dal',
      description: 'Unpolished toor dal, rich in protein.',
      unit: '1 kg',
      category: 'Groceries',
      imageUrl: 'assets/images/products/toor_dal.jpg',
      originalPrice: 165,
      availableQuantity: 30,
    ),
    const Product(
      id: 'p_pz_6',
      storeId: 'store_pazhamudir',
      name: 'Banana Chips',
      description: 'Crispy, lightly salted banana chips.',
      unit: '200 g',
      category: 'Snacks',
      imageUrl: 'assets/images/products/banana_chips.jpg',
      originalPrice: 90,
      discountPrice: 75,
      availableQuantity: 22,
    ),
    const Product(
      id: 'p_pz_7',
      storeId: 'store_pazhamudir',
      name: 'Toned Milk',
      description: 'Fresh pasteurized toned milk.',
      unit: '500 ml',
      category: 'Milk',
      imageUrl: 'assets/images/products/toned_milk.jpg',
      originalPrice: 28,
      availableQuantity: 50,
    ),
    const Product(
      id: 'p_pz_8',
      storeId: 'store_pazhamudir',
      name: 'Sunflower Cooking Oil',
      description: 'Refined sunflower oil for everyday cooking.',
      unit: '1 L',
      category: 'Essentials',
      imageUrl: 'assets/images/products/sunflower_oil.jpg',
      originalPrice: 175,
      discountPrice: 159,
      availableQuantity: 14,
    ),

    // ---- Pharmacy
    const Product(
      id: 'p_ph_1',
      storeId: 'store_pharmacy',
      name: 'Paracetamol 500mg',
      description: 'For fever and mild pain relief. Strip of 10 tablets.',
      unit: '1 strip',
      category: 'Medicines',
      imageUrl: 'assets/images/products/paracetamol.jpg',
      originalPrice: 25,
      availableQuantity: 60,
    ),
    const Product(
      id: 'p_ph_2',
      storeId: 'store_pharmacy',
      name: 'Multivitamin Tablets',
      description: 'Daily multivitamin supplement, 30 tablets.',
      unit: '1 bottle',
      category: 'Wellness',
      imageUrl: 'assets/images/products/multivitamin.jpg',
      originalPrice: 340,
      discountPrice: 289,
      availableQuantity: 12,
    ),
    const Product(
      id: 'p_ph_3',
      storeId: 'store_pharmacy',
      name: 'Hand Sanitizer',
      description: '70% alcohol-based sanitizer gel.',
      unit: '200 ml',
      category: 'Personal Care',
      imageUrl: 'assets/images/products/hand_sanitizer.jpg',
      originalPrice: 120,
      availableQuantity: 0,
    ),
    const Product(
      id: 'p_ph_4',
      storeId: 'store_pharmacy',
      name: 'Digital Thermometer',
      description: 'Fast, accurate digital body thermometer.',
      unit: '1 unit',
      category: 'Wellness',
      imageUrl: 'assets/images/products/thermometer.jpg',
      originalPrice: 250,
      discountPrice: 199,
      availableQuantity: 9,
    ),

    // ---- Nama Covai Mutton Shop
    const Product(
      id: 'p_mt_1',
      storeId: 'store_nama_covai_mutton',
      name: 'Mutton Curry Cut',
      description: 'Freshly cut mutton, ideal for curries.',
      unit: '1 kg',
      category: 'Mutton',
      imageUrl: 'assets/images/products/mutton_curry_cut.jpg',
      originalPrice: 780,
      discountPrice: 730,
      availableQuantity: 8,
    ),
    const Product(
      id: 'p_mt_2',
      storeId: 'store_nama_covai_mutton',
      name: 'Mutton Boneless',
      description: 'Trimmed boneless mutton chunks.',
      unit: '500 g',
      category: 'Boneless',
      imageUrl: 'assets/images/products/mutton_boneless.jpg',
      originalPrice: 460,
      availableQuantity: 6,
    ),
    const Product(
      id: 'p_mt_3',
      storeId: 'store_nama_covai_mutton',
      name: 'Mutton Liver',
      description: 'Fresh mutton liver, cleaned and ready to cook.',
      unit: '250 g',
      category: 'Offal',
      imageUrl: 'assets/images/products/mutton_curry_cut.jpg',
      originalPrice: 140,
      availableQuantity: 0,
    ),

    // ---- Electrical & Gadgets Store
    const Product(
      id: 'p_el_1',
      storeId: 'store_electrical_gadgets',
      name: 'LED Bulb 9W',
      description: 'Energy-saving cool daylight LED bulb.',
      unit: '1 unit',
      category: 'Lighting',
      imageUrl: 'assets/images/products/led_bulb.jpg',
      originalPrice: 120,
      discountPrice: 89,
      availableQuantity: 45,
    ),
    const Product(
      id: 'p_el_2',
      storeId: 'store_electrical_gadgets',
      name: 'Extension Board 4-Socket',
      description: 'Surge-protected extension board with 2 m cord.',
      unit: '1 unit',
      category: 'Appliances',
      imageUrl: 'assets/images/products/extension_board.jpg',
      originalPrice: 450,
      availableQuantity: 17,
    ),
    const Product(
      id: 'p_el_3',
      storeId: 'store_electrical_gadgets',
      name: 'USB-C Fast Charging Cable',
      description: '1.5 m braided cable, 65W fast charging.',
      unit: '1 unit',
      category: 'Accessories',
      imageUrl: 'assets/images/products/usb_c_cable.jpg',
      originalPrice: 299,
      discountPrice: 249,
      availableQuantity: 3,
    ),

    // ---- Milk Store
    const Product(
      id: 'p_mk_1',
      storeId: 'store_milk',
      name: 'Full Cream Milk',
      description: 'Rich, creamy full cream milk, delivered chilled.',
      unit: '500 ml',
      category: 'Dairy',
      imageUrl: 'assets/images/products/toned_milk.jpg',
      originalPrice: 32,
      availableQuantity: 60,
    ),
    const Product(
      id: 'p_mk_2',
      storeId: 'store_milk',
      name: 'Curd',
      description: 'Thick, fresh set curd made daily.',
      unit: '400 g',
      category: 'Dairy',
      imageUrl: 'assets/images/products/curd.jpg',
      originalPrice: 45,
      discountPrice: 39,
      availableQuantity: 20,
    ),
    const Product(
      id: 'p_mk_3',
      storeId: 'store_milk',
      name: 'Paneer',
      description: 'Soft, fresh paneer block.',
      unit: '200 g',
      category: 'Dairy',
      imageUrl: 'assets/images/products/curd.jpg',
      originalPrice: 90,
      availableQuantity: 0,
    ),
    const Product(
      id: 'p_mk_4',
      storeId: 'store_milk',
      name: 'Buttermilk',
      description: 'Spiced, refreshing buttermilk.',
      unit: '1 L',
      category: 'Beverages',
      imageUrl: 'assets/images/products/toned_milk.jpg',
      originalPrice: 40,
      discountPrice: 35,
      availableQuantity: 33,
    ),
  ];

  /// Simulates a network fetch of products for a given store.
  Future<ProductLoadResult> fetchProductsForStore(
    String storeId, {
    bool simulateError = false,
    Duration delay = const Duration(milliseconds: 700),
  }) async {
    await Future.delayed(delay);
    if (simulateError) {
      return ProductLoadResult.error(
          'Could not load products for this store. Check your connection and try again.');
    }
    final products = _products.where((p) => p.storeId == storeId).toList();
    return ProductLoadResult.loaded(products);
  }

  List<Product> getProductsForStore(String storeId) =>
      _products.where((p) => p.storeId == storeId).toList();

  Product? getProductById(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Dynamic category list for a store — only categories that actually
  /// have at least one product are returned, in first-seen order, with
  /// "All" implied separately by the caller/UI.
  List<String> getCategoriesForStore(String storeId) {
    final seen = <String>[];
    for (final p in _products.where((p) => p.storeId == storeId)) {
      if (!seen.contains(p.category)) seen.add(p.category);
    }
    return seen;
  }

  List<Product> filterProducts({
    required String storeId,
    String? category,
    String query = '',
  }) {
    return _products
        .where((p) =>
            p.storeId == storeId &&
            p.matchesCategory(category) &&
            p.matchesQuery(query))
        .toList();
  }
}
