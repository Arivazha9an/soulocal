import 'package:flutter/material.dart';
import 'package:soulocal/screens/product_listing_screen.dart';
import '../data/local_store_repository.dart';
import 'store.dart';
import '../theme/app_theme.dart';
import '../widgets/home_state_widgets.dart';
import '../widgets/store_card.dart';

/// Dedicated Search screen reached from the Home screen's search bar.
/// Reads exclusively from [LocalStoreRepository] — no hardcoded results.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _repository = LocalStoreRepository.instance;
  final _controller = TextEditingController();
  List<Store> _results = [];

  @override
  void initState() {
    super.initState();
    _results = _repository.getAllStores();
  }

  void _onChanged(String value) {
    setState(() => _results = _repository.searchStores(value));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onChanged,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search stores, products...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
        ),
      ),
      body: _results.isEmpty
          ? const NoStoresState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _results.length,
              itemBuilder: (context, i) {
                final store = _results[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: StoreCard(
                    store: store,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProductListingScreen(store: store)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
