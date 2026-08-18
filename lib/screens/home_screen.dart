import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/local_store_repository.dart';
import 'package:soulocal/widgets/profile_screen.dart';
import 'package:soulocal/widgets/search_screen.dart';
import '../widgets/store.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import '../widgets/home_header.dart';
import '../widgets/home_state_widgets.dart';
import '../widgets/micro_animations.dart';
import '../widgets/premium_search_bar.dart';
import '../widgets/promo_carousel.dart';
import '../widgets/section_header.dart';
import '../widgets/store_card.dart';
import 'cart_screen.dart';
import 'notifications_screen.dart';
import 'product_listing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocalStoreRepository _repository = LocalStoreRepository.instance;

  StoreLoadStatus _status = StoreLoadStatus.loading;
  List<Store> _allStores = [];
  String? _errorMessage;

  String? _selectedCategoryId;
  String _query = '';

  String _deliveryAddress = 'Anna Nagar, Chennai';

  @override
  void initState() {
    super.initState();
    _loadStores();
  }

  Future<void> _loadStores({bool simulateError = false}) async {
    setState(() => _status = StoreLoadStatus.loading);
    final result = await _repository.fetchStores(simulateError: simulateError);
    if (!mounted) return;
    setState(() {
      _status = result.status;
      _allStores = result.stores;
      _errorMessage = result.errorMessage;
    });
  }

  List<Store> get _visibleStores {
    final categoryLabel = _selectedCategoryId == null
        ? null
        : _repository
            .getCategories()
            .firstWhere((c) => c.id == _selectedCategoryId, orElse: () => _repository.getCategories().first)
            .label;
    return _allStores
        .where((s) => s.matchesCategory(categoryLabel) && s.matchesQuery(_query))
        .toList();
  }

  void _clearFilters() {
    setState(() {
      _selectedCategoryId = null;
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final categories = _repository.getCategories();
    final promos = _repository.getPromoBanners();
    final stores = _visibleStores;

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _loadStores(),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              elevation: 0,
              backgroundColor: AppColors.primary,
              automaticallyImplyLeading: false,
              titleSpacing: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    Positioned(top: -40, right: -30, child: _blob(140, Colors.white.withOpacity(0.08))),
                    Positioned(bottom: -30, left: -20, child: _blob(100, Colors.white.withOpacity(0.07))),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HomeHeader(
                          currentAddress: _deliveryAddress,
                          unreadNotifications: orderProvider.unreadCount,
                          onAddressTap: _openAddressPicker,
                          onNotificationsTap: () => Navigator.push(
                              context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                          onProfileTap: () =>
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SearchBarDelegate(
                child: PremiumSearchBar(
                  hintText: 'Search stores, products...',
                  readOnly: true,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: _status == StoreLoadStatus.loading
                    ? const CategoryRailSkeleton()
                    : CategoryList(
                        categories: categories,
                        selectedCategoryId: _selectedCategoryId,
                        onCategorySelected: (id) => setState(() => _selectedCategoryId = id),
                      ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: _status == StoreLoadStatus.loading
                    ? const PromoCarouselSkeleton()
                    : PromoCarousel(banners: promos),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Nearby Stores',
                  subtitle: _status == StoreLoadStatus.loaded
                      ? '${stores.length} stores available around you'
                      : null,
                  actionLabel: 'See all',
                  onActionTap: _clearFilters,
                ),
              ),
            ),
            _buildStoresSliver(stores),
            const SliverToBoxAdapter(child: SizedBox(height: 90)),
          ],
        ),
      ),
      floatingActionButton: cart.totalQuantity > 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
              backgroundColor: AppColors.accent,
              icon: const Icon(Icons.shopping_cart, color: Colors.white),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BouncyCount(
                    value: cart.totalQuantity,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  const Text(' items · ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text('₹${cart.total.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildStoresSliver(List<Store> stores) {
    switch (_status) {
      case StoreLoadStatus.loading:
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: StoreCardSkeleton(),
              ),
              childCount: 3,
            ),
          ),
        );

      case StoreLoadStatus.error:
        return SliverToBoxAdapter(
          child: StoreErrorState(
            message: _errorMessage ?? 'Something went wrong. Please try again.',
            onRetry: () => _loadStores(),
          ),
        );

      case StoreLoadStatus.empty:
        return SliverToBoxAdapter(
          child: NoStoresState(onClearFilters: _clearFilters),
        );

      case StoreLoadStatus.loaded:
        if (stores.isEmpty) {
          return SliverToBoxAdapter(
            child: NoStoresState(
              message: "No stores match '$_query'. Try a different search or category.",
              onClearFilters: _clearFilters,
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final store = stores[i];
                return FadeSlideIn(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: StoreCard(
                      store: store,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ProductListingScreen(store: store)),
                      ),
                    ),
                  ),
                );
              },
              childCount: stores.length,
            ),
          ),
        );
    }
  }

  void _openAddressPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final addresses = ['Anna Nagar, Chennai', 'Peelamedu, Coimbatore', 'RS Puram, Coimbatore'];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choose delivery address', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final addr in addresses)
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                    title: Text(addr),
                    trailing: addr == _deliveryAddress ? const Icon(Icons.check, color: AppColors.primary) : null,
                    onTap: () {
                      setState(() => _deliveryAddress = addr);
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _SearchBarDelegate({required this.child});

  @override
  double get minExtent => 68;
  @override
  double get maxExtent => 68;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: maxExtent,
      color: AppColors.bg,
      alignment: Alignment.center,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _SearchBarDelegate oldDelegate) => true;
}
