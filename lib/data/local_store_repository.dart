import '../widgets/store.dart';

/// Result wrapper so the UI layer can express loading / loaded / empty /
/// error states without the repository leaking exceptions into widgets.
enum StoreLoadStatus { loading, loaded, empty, error }

class StoreLoadResult {
  final StoreLoadStatus status;
  final List<Store> stores;
  final String? errorMessage;

  const StoreLoadResult._(this.status, this.stores, this.errorMessage);

  factory StoreLoadResult.loading() =>
      const StoreLoadResult._(StoreLoadStatus.loading, [], null);

  factory StoreLoadResult.loaded(List<Store> stores) => StoreLoadResult._(
      stores.isEmpty ? StoreLoadStatus.empty : StoreLoadStatus.loaded,
      stores,
      null);

  factory StoreLoadResult.error(String message) =>
      StoreLoadResult._(StoreLoadStatus.error, [], message);
}

/// The single source of truth for all store, category, and promo data
/// in the Home / Store Listing module.
///
/// Widgets NEVER hardcode store data — they always read it from here.
/// In a production build, [fetchStores] would call a real backend;
/// today it simulates network latency (and, optionally, failure) around
/// an in-memory dataset so the UI states can be exercised end to end.
class LocalStoreRepository {
  LocalStoreRepository._();
  static final LocalStoreRepository instance = LocalStoreRepository._();

  static final List<Store> _stores = [
    const Store(
      id: 'store_pazhamudir',
      name: 'Pazhamudir Store',
      category: 'Groceries',
      tags: ['Groceries', 'Fruits', 'Vegetables', 'Essentials'],
      imageUrl: 'assets/images/stores/pazhamudir.jpg',
      logoUrl: 'assets/images/logos/store_logo.png',
      isOpen: true,
      statusNote: 'Closes at 10:00 PM',
      minOrder: 99,
      deliveryTimeMinutes: 18,
      deliveryInfo: 'Free delivery above ₹199',
      rating: 4.5,
      ratingCount: 812,
      distanceKm: 0.8,
      address: 'Anna Nagar 2nd Ave, Chennai',
    ),
    const Store(
      id: 'store_pharmacy',
      name: 'Pharmacy',
      category: 'Pharmacy',
      tags: ['Pharmacy', 'Medicines', 'Healthcare', 'Wellness'],
      imageUrl: 'assets/images/stores/pharmacy.jpg',
      logoUrl: 'assets/images/logos/store_logo.png',
      isOpen: true,
      statusNote: 'Open 24 hours',
      minOrder: 0,
      deliveryTimeMinutes: 15,
      deliveryInfo: 'Prescription upload available',
      rating: 4.7,
      ratingCount: 1204,
      distanceKm: 1.1,
      address: 'Thillai Ganga Nagar, Chennai',
    ),
    const Store(
      id: 'store_nama_covai_mutton',
      name: 'Nama Covai Mutton Shop',
      category: 'Meat',
      tags: ['Meat', 'Mutton', 'Non-Veg', 'Fresh Cut'],
      imageUrl: 'assets/images/stores/mutton_shop.jpg',
      logoUrl: 'assets/images/logos/store_logo.png',
      isOpen: false,
      statusNote: 'Opens 7:00 AM',
      minOrder: 199,
      deliveryTimeMinutes: 30,
      deliveryInfo: 'Freshly cut on order',
      rating: 4.6,
      ratingCount: 530,
      distanceKm: 2.4,
      address: 'Ganapathy, Coimbatore',
    ),
    const Store(
      id: 'store_electrical_gadgets',
      name: 'Electrical & Gadgets Store',
      category: 'Electrical',
      tags: ['Electrical', 'Gadgets', 'Appliances', 'Accessories'],
      imageUrl: 'assets/images/stores/electrical_gadgets.jpg',
      logoUrl: 'assets/images/logos/store_logo.png',
      isOpen: true,
      statusNote: 'Closes at 9:30 PM',
      minOrder: 149,
      deliveryTimeMinutes: 40,
      deliveryInfo: 'Installation support available',
      rating: 4.3,
      ratingCount: 288,
      distanceKm: 3.0,
      address: 'RS Puram, Coimbatore',
    ),
    const Store(
      id: 'store_milk',
      name: 'Milk Store',
      category: 'Milk',
      tags: ['Milk', 'Dairy', 'Groceries', 'Essentials'],
      imageUrl: 'assets/images/stores/milk_store.jpg',
      logoUrl: 'assets/images/logos/store_logo.png',
      isOpen: true,
      statusNote: 'Closes at 8:00 PM',
      minOrder: 49,
      deliveryTimeMinutes: 12,
      deliveryInfo: 'Daily subscription available',
      rating: 4.8,
      ratingCount: 967,
      distanceKm: 0.5,
      address: 'Peelamedu, Coimbatore',
    ),
  ];

  static final List<StoreCategory> _categories = [
    const StoreCategory(
      id: 'groceries',
      label: 'Groceries',
      iconAsset: 'grocery',
      imageUrl: 'assets/images/categories/groceries.jpg',
    ),
    const StoreCategory(
      id: 'pharmacy',
      label: 'Pharmacy',
      iconAsset: 'pharmacy',
      imageUrl: 'assets/images/categories/pharmacy.jpg',
    ),
    const StoreCategory(
      id: 'meat',
      label: 'Meat',
      iconAsset: 'meat',
      imageUrl: 'assets/images/categories/meat.jpg',
    ),
    const StoreCategory(
      id: 'electrical',
      label: 'Electrical',
      iconAsset: 'electrical',
      imageUrl: 'assets/images/categories/electrical.jpg',
    ),
    const StoreCategory(
      id: 'milk',
      label: 'Milk',
      iconAsset: 'milk',
      imageUrl: 'assets/images/categories/milk.jpg',
    ),
  ];

  static final List<PromoBanner> _promos = [
    const PromoBanner(
      id: 'promo_essentials',
      title: 'Fresh essentials, delivered locally',
      subtitle: 'From your neighbourhood stores to your doorstep',
      gradientHexColors: ['#2E7D32', '#1B5E20'],
    ),
    const PromoBanner(
      id: 'promo_discount',
      title: 'Get ₹50 OFF on your first order',
      subtitle: 'Use code SOULOCAL50 at checkout',
      gradientHexColors: ['#EF6C00', '#E65100'],
    ),
    const PromoBanner(
      id: 'promo_nearby',
      title: 'Your neighbourhood stores, one tap away',
      subtitle: 'Support local. Shop local. Delivered fast.',
      gradientHexColors: ['#00695C', '#004D40'],
    ),
  ];

  /// Simulates a network fetch of nearby stores.
  ///
  /// [simulateError] lets the UI layer exercise the error state; in a real
  /// integration this would surface naturally from the network client.
  Future<StoreLoadResult> fetchStores({
    bool simulateError = false,
    Duration delay = const Duration(milliseconds: 900),
  }) async {
    await Future.delayed(delay);
    if (simulateError) {
      return StoreLoadResult.error(
          'Could not load nearby stores. Check your connection and try again.');
    }
    return StoreLoadResult.loaded(List.unmodifiable(_stores));
  }

  List<Store> getAllStores() => List.unmodifiable(_stores);

  Store? getStoreById(String id) {
    for (final store in _stores) {
      if (store.id == id) return store;
    }
    return null;
  }

  List<Store> getStoresByCategory(String? category) =>
      _stores.where((s) => s.matchesCategory(category)).toList();

  List<Store> searchStores(String query) =>
      _stores.where((s) => s.matchesQuery(query)).toList();

  List<Store> filterStores({String? category, String query = ''}) => _stores
      .where((s) => s.matchesCategory(category) && s.matchesQuery(query))
      .toList();

  List<StoreCategory> getCategories() => List.unmodifiable(_categories);

  List<PromoBanner> getPromoBanners() => List.unmodifiable(_promos);

  /// Utility for demos/tests: shuffles a copy of the stores to simulate a
  /// "no results" scenario without mutating the underlying dataset.
  List<Store> emptyForDemo() => const [];
}
