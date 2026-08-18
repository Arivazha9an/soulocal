import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/local_product_repository.dart';
import '../widgets/product.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_cart_bar.dart';
import '../widgets/category_selector.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_state_widgets.dart';
import '../widgets/store.dart';
import '../widgets/store_header.dart';
import '../widgets/store_search_bar.dart';
import '../screens/cart_screen.dart';

/// ONE reusable screen for every store on SouLocal.
///
/// Receives a [Store] and always filters products with
/// `product.storeId == store.id` via [LocalProductRepository] — there is
/// no per-store screen and no product data hardcoded in any widget here.
class ProductListingScreen extends StatefulWidget {
  final Store store;
  const ProductListingScreen({super.key, required this.store});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final LocalProductRepository _repository = LocalProductRepository.instance;
  final GlobalKey _cartIconKey = GlobalKey();

  ProductLoadStatus _status = ProductLoadStatus.loading;
  List<Product> _allProducts = [];
  String? _errorMessage;

  String? _activeCategory;
  String _query = '';
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts({bool simulateError = false}) async {
    setState(() => _status = ProductLoadStatus.loading);
    final result = await _repository.fetchProductsForStore(
      widget.store.id,
      simulateError: simulateError,
    );
    if (!mounted) return;
    setState(() {
      _status = result.status;
      _allProducts = result.products;
      _errorMessage = result.errorMessage;
    });
  }

  List<String> get _categories =>
      _repository.getCategoriesForStore(widget.store.id);

  List<Product> get _visibleProducts => _allProducts
      .where(
          (p) => p.matchesCategory(_activeCategory) && p.matchesQuery(_query))
      .toList();

  void _clearFilters() {
    setState(() {
      _activeCategory = null;
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final cart = context.watch<CartProvider>();
    final storeItemCount = cart.itemCountForStore(store.id);
    final storeTotal = cart.totalForStore(store.id);
    final products = _visibleProducts;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            elevation: 0,
            backgroundColor: store.iconColor,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: StoreHeader(
                store: store,
                isFavorite: _isFavorite,
                onBack: () => Navigator.pop(context),
                onFavoriteToggle: () =>
                    setState(() => _isFavorite = !_isFavorite),
                onShare: () => _shareStore(context, store),
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SearchHeaderDelegate(
              child: Container(
                color: AppColors.bg,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: StoreSearchBar(
                  storeName: store.name,
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
            ),
          ),
          if (_status == ProductLoadStatus.loaded ||
              _status == ProductLoadStatus.empty)
            SliverPersistentHeader(
              pinned: true,
              delegate: _CategoryHeaderDelegate(
                child: Container(
                  color: AppColors.bg,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(bottom: 10, top: 4),
                  child: CategorySelector(
                    categories: _categories,
                    selectedCategory: _activeCategory,
                    onSelected: (c) => setState(() => _activeCategory = c),
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!store.isOpen && _status == ProductLoadStatus.loaded)
                    StoreClosedBanner(statusNote: store.statusNote),
                  _buildBody(products),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: storeItemCount > 0
          ? SafeArea(
              child: Padding(
                key: _cartIconKey,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: BottomCartBar(
                  itemCount: storeItemCount,
                  total: storeTotal,
                  onViewCart: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CartScreen())),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBody(List<Product> products) {
    switch (_status) {
      case ProductLoadStatus.loading:
        return const ProductGridSkeleton();

      case ProductLoadStatus.error:
        return ProductErrorState(
          message: _errorMessage ?? 'Something went wrong. Please try again.',
          onRetry: () => _loadProducts(),
        );

      case ProductLoadStatus.empty:
        return const EmptyStoreState();

      case ProductLoadStatus.loaded:
        if (products.isEmpty) {
          final hasFilters = _activeCategory != null || _query.isNotEmpty;
          return NoProductResultsState(
            message: _query.isNotEmpty
                ? "No products match '$_query'. Try a different search or category."
                : 'No products in this category right now.',
            onClearFilters: hasFilters ? _clearFilters : null,
          );
        }
        return ProductGrid(products: products, cartIconKey: _cartIconKey);
    }
  }

  void _shareStore(BuildContext context, Store store) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing ${store.name}...')),
    );
  }
}

class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _SearchHeaderDelegate({required this.child});

  @override
  double get minExtent => 68;
  @override
  double get maxExtent => 68;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox(height: maxExtent, child: child);
  }

  @override
  bool shouldRebuild(covariant _SearchHeaderDelegate oldDelegate) => true;
}

class _CategoryHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _CategoryHeaderDelegate({required this.child});

  @override
  double get minExtent => 52;
  @override
  double get maxExtent => 52;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox(height: maxExtent, child: child);
  }

  @override
  bool shouldRebuild(covariant _CategoryHeaderDelegate oldDelegate) => true;
}
