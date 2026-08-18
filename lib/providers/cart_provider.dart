import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../widgets/product.dart';
import '../data/mock_data.dart';
import '../data/local_store_repository.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {}; // productId -> CartItem
  String? _activeStoreId;
  String? _appliedCoupon;
  double _couponDiscount = 0;
  double deliveryTip = 0;

  Map<String, CartItem> get items => _items;
  String? get activeStoreId => _activeStoreId;
  String? get appliedCoupon => _appliedCoupon;
  double get couponDiscount => _couponDiscount;

  int get totalQuantity => _items.values.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal => _items.values.fold(0.0, (sum, i) => sum + i.lineTotal);

  double get deliveryCharge {
    if (_items.isEmpty) return 0;
    final allStores = LocalStoreRepository.instance.getAllStores();
    final store = allStores.firstWhere((s) => s.id == _activeStoreId,
        orElse: () => allStores.first);
    return store.deliveryFee;
  }

  double get total =>
      (subtotal - _couponDiscount + deliveryCharge + deliveryTip).clamp(0, double.infinity);

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  void addToCart(Product product, {int qty = 1}) {
    if (_activeStoreId != null && _activeStoreId != product.storeId) {
      // Switching stores clears the cart (single-store cart, like most apps)
      _items.clear();
      _appliedCoupon = null;
      _couponDiscount = 0;
    }
    _activeStoreId = product.storeId;
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += qty;
    } else {
      _items[product.id] = CartItem(product: product, quantity: qty);
    }
    _revalidateCoupon();
    notifyListeners();
  }

  void decrementFromCart(Product product) {
    if (!_items.containsKey(product.id)) return;
    final item = _items[product.id]!;
    if (item.quantity <= 1) {
      _items.remove(product.id);
    } else {
      item.quantity -= 1;
    }
    if (_items.isEmpty) {
      _activeStoreId = null;
      _appliedCoupon = null;
      _couponDiscount = 0;
    }
    _revalidateCoupon();
    notifyListeners();
  }

  void removeProduct(Product product) {
    _items.remove(product.id);
    if (_items.isEmpty) {
      _activeStoreId = null;
      _appliedCoupon = null;
      _couponDiscount = 0;
    }
    _revalidateCoupon();
    notifyListeners();
  }

  /// Returns an error message, or null on success.
  String? applyCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    if (!MockData.coupons.containsKey(normalized)) {
      return 'Invalid coupon code';
    }
    if (subtotal < 100) {
      return 'Add items worth ₹100 or more to use this coupon';
    }
    _appliedCoupon = normalized;
    _couponDiscount = MockData.coupons[normalized]!;
    notifyListeners();
    return null;
  }

  void removeCoupon() {
    _appliedCoupon = null;
    _couponDiscount = 0;
    notifyListeners();
  }

  void setTip(double tip) {
    deliveryTip = tip;
    notifyListeners();
  }

  void _revalidateCoupon() {
    if (_appliedCoupon != null && subtotal < 100) {
      _appliedCoupon = null;
      _couponDiscount = 0;
    }
  }

  void clearCart() {
    _items.clear();
    _activeStoreId = null;
    _appliedCoupon = null;
    _couponDiscount = 0;
    deliveryTip = 0;
    notifyListeners();
  }

  // ── Convenience aliases used by newer widgets ────────────────────────────

  /// Alias for [addToCart] — called by ProductCard.
  void addProduct(Product product) => addToCart(product);

  /// Increments quantity by 1 — called by ProductCard.
  void increment(Product product) => addToCart(product);

  /// Decrements quantity by product id — called by ProductCard.
  void decrement(String productId) {
    final product = _items[productId]?.product;
    if (product != null) decrementFromCart(product);
  }

  /// Number of items in the cart that belong to [storeId].
  int itemCountForStore(String storeId) {
    if (_activeStoreId != storeId) return 0;
    return _items.values.fold(0, (sum, i) => sum + i.quantity);
  }

  /// Cart subtotal for items belonging to [storeId].
  double totalForStore(String storeId) {
    if (_activeStoreId != storeId) return 0;
    return subtotal;
  }
}
