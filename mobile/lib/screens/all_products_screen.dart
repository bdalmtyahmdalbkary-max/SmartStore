import 'package:flutter/material.dart';

import '../core/api_exception.dart';
import '../core/theme.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

/// صفحة كل المنتجات مع البحث، الترتيب، والترقيم (pagination) —
/// كل النتائج تأتي من GET /api/v1/products.
class AllProductsScreen extends StatefulWidget {
  const AllProductsScreen({
    super.key,
    required this.api,
    required this.token,
    required this.onToggleFavorite,
    required this.onOpenProduct,
    this.initialCategory,
    this.title = 'All products',
  });

  final ApiService api;
  final String? token;
  final Future<bool> Function(Product product) onToggleFavorite;
  final void Function(Product product) onOpenProduct;
  final String? initialCategory;
  final String title;

  @override
  State<AllProductsScreen> createState() => _AllProductsScreenState();
}

class _AllProductsScreenState extends State<AllProductsScreen> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();

  final List<Product> _items = <Product>[];
  String _sort = 'latest';
  int _page = 1;
  int _lastPage = 1;
  int _total = 0;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  bool _initialLoaded = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final bool nearBottom = _scroll.position.pixels >= _scroll.position.maxScrollExtent - 320;
    if (nearBottom && !_loading && !_loadingMore && _page < _lastPage) {
      _load(reset: false);
    }
  }

  Future<void> _load({required bool reset}) async {
    if (_loading || _loadingMore) return;

    setState(() {
      if (reset) {
        _loading = true;
        _error = null;
        _page = 1;
      } else {
        _loadingMore = true;
      }
    });

    try {
      final ProductPage result = await widget.api.fetchProducts(
        token: widget.token,
        search: _search.text,
        category: widget.initialCategory,
        sort: _sort,
        page: reset ? 1 : _page + 1,
        perPage: 8,
      );

      if (!mounted) return;
      setState(() {
        if (reset) {
          _items
            ..clear()
            ..addAll(result.items);
        } else {
          _items.addAll(result.items);
        }
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _total = result.total;
        _initialLoaded = true;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _toggle(Product product) async {
    final bool next = await widget.onToggleFavorite(product);
    if (!mounted) return;
    setState(() {
      final int index = _items.indexWhere((Product p) => p.id == product.id);
      if (index != -1) _items[index] = _items[index].copyWith(isFavorite: next);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
        ),
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(reset: true),
              onChanged: (String value) {
                setState(() {});
                if (value.isEmpty) _load(reset: true);
              },
              decoration: InputDecoration(
                hintText: 'Search products or brands',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _search.clear();
                          _load(reset: true);
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: <Widget>[
                _SortChip(
                  label: 'Newest',
                  active: _sort == 'latest',
                  onTap: () => _applySort('latest'),
                ),
                _SortChip(
                  label: 'Price ↑',
                  active: _sort == 'price_asc',
                  onTap: () => _applySort('price_asc'),
                ),
                _SortChip(
                  label: 'Price ↓',
                  active: _sort == 'price_desc',
                  onTap: () => _applySort('price_desc'),
                ),
                _SortChip(
                  label: 'Top rated',
                  active: _sort == 'rating',
                  onTap: () => _applySort('rating'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
            child: Row(
              children: <Widget>[
                Text(
                  _initialLoaded ? '$_total products' : 'Loading…',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const Spacer(),
                if (_loading)
                  const SizedBox(
                    height: 13,
                    width: 13,
                    child: CircularProgressIndicator(strokeWidth: 1.8, color: AppColors.primary),
                  ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  void _applySort(String sort) {
    if (_sort == sort) return;
    setState(() => _sort = sort);
    _load(reset: true);
  }

  Widget _buildBody() {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (_error != null && _items.isEmpty) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load products',
        message: _error!,
        actionLabel: 'Try again',
        onAction: () => _load(reset: true),
      );
    }

    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_outlined,
        title: 'No products found',
        message: _search.text.isEmpty
            ? 'There are no products in this category yet.'
            : 'Try a different search term.',
      );
    }

    return GridView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.62,
      ),
      itemCount: _items.length + (_loadingMore ? 2 : 0),
      itemBuilder: (BuildContext context, int index) {
        if (index >= _items.length) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              ),
            ),
          );
        }

        final Product product = _items[index];
        return ProductCard(
          product: product,
          onTap: () => widget.onOpenProduct(product),
          onToggleFavorite: () => _toggle(product),
        );
      },
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Material(
        color: active ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: active ? AppColors.ink : AppColors.border),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}