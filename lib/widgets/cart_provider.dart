import 'package:flutter/foundation.dart';
import '../widgets/product.dart';

/// NOTE: SouLocal already defines providers/cart_provider.dart (used by
/// home_screen.dart and product_listing_screen.dart via `cart.totalQuantity`
/// / `cart.total`). This file is a reference/fallback implementation that
/// also adds the per-store helpers the Store + Product Listing module
/// needs (`quantityOf`, `itemCountForStore`, `totalForStore`). If your
/// existing CartProvider is missing those, port the relevant methods
/// across rather than replacing the whole file — cart state generally
/// wires deep into checkout/order flows you already have.
class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);

  double get subtotal => product.effectivePrice * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _itemsByProductId = {};

  List<CartItem> get items => List.unmodifiable(_itemsByProductId.values);

  /// Current quantity of a product in the cart. ProductCard and
  /// QuantitySelector always read from here — never from local state.
  int quantityOf(String productId) => _itemsByProductId[productId]?.quantity ?? 0;

  /// Adds one unit of [product], respecting `availableQuantity`.
  void addProduct(Product product) {
    if (product.isOutOfStock) return;
    final current = _itemsByProductId[product.id];
    final nextQty = (current?.quantity ?? 0) + 1;
    if (nextQty > product.availableQuantity) return;
    _itemsByProductId[product.id] = CartItem(product: product, quantity: nextQty);
    notifyListeners();
  }

  void increment(Product product) => addProduct(product);

  void decrement(String productId) {
    final current = _itemsByProductId[productId];
    if (current == null) return;
    if (current.quantity <= 1) {
      _itemsByProductId.remove(productId);
    } else {
      _itemsByProductId[productId] = current.copyWith(quantity: current.quantity - 1);
    }
    notifyListeners();
  }

  int get totalQuantity => _itemsByProductId.values.fold(0, (sum, i) => sum + i.quantity);

  double get total => _itemsByProductId.values.fold(0.0, (sum, i) => sum + i.subtotal);

  int itemCountForStore(String storeId) => _itemsByProductId.values
      .where((i) => i.product.storeId == storeId)
      .fold(0, (sum, i) => sum + i.quantity);

  double totalForStore(String storeId) => _itemsByProductId.values
      .where((i) => i.product.storeId == storeId)
      .fold(0.0, (sum, i) => sum + i.subtotal);

  void clearStore(String storeId) {
    _itemsByProductId.removeWhere((_, i) => i.product.storeId == storeId);
    notifyListeners();
  }

  void clearAll() {
    _itemsByProductId.clear();
    notifyListeners();
  }
}
