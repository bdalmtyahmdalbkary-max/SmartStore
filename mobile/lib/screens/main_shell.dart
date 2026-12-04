import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../models/app_user.dart';
import '../models/home_feed.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../state/auth_controller.dart';
import '../widgets/common.dart';
import 'about_screen.dart';
import 'all_products_screen.dart';
import 'edit_profile_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';

/// إطار التطبيق بعد تسجيل الدخول: Bottom Navigation Bar بثلاث صفحات
/// (Home / Favorites / Profile) وإدارة تحميل البيانات من الـ API.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.user,
    required this.auth,
    required this.api,
    required this.token,
    required this.onLogout,
    required this.onLoadFeed,
    required this.onLoadFavorites,
    required this.onToggleFavorite,
    required this.onRefreshProfile,
  });

  final AppUser user;
  final AuthController auth;
  final ApiService api;
  final String token;
  final Future<void> Function() onLogout;
  final Future<HomeFeed> Function() onLoadFeed;
  final Future<List<Product>> Function() onLoadFavorites;
  final Future<bool> Function(Product product) onToggleFavorite;
  final Future<AppUser> Function() onRefreshProfile;

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;

  HomeFeed? _feed;
  List<Product> _favorites = <Product>[];
  AppUser? _user;

  bool _feedLoading = false;
  bool _favoritesLoading = false;
  String? _feedError;
  String? _favoritesError;
  DateTime? _lastSynced;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _refreshAll();
  }

  Future<void> _refreshAll() async {
    await Future.wait<void>(<Future<void>>[_loadFeed(), _loadFavorites()]);
  }

  Future<void> _loadFeed() async {
    setState(() {
      _feedLoading = true;
      _feedError = null;
    });

    try {
      final HomeFeed feed = await widget.onLoadFeed();
      if (!mounted) return;
      setState(() {
        _feed = feed;
        _lastSynced = DateTime.now();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _feedError = error.toString());
    } finally {
      if (mounted) setState(() => _feedLoading = false);
    }
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _favoritesLoading = true;
      _favoritesError = null;
    });

    try {
      final List<Product> items = await widget.onLoadFavorites();
      if (!mounted) return;
      setState(() => _favorites = items);
    } catch (error) {
      if (!mounted) return;
      setState(() => _favoritesError = error.toString());
    } finally {
      if (mounted) setState(() => _favoritesLoading = false);
    }
  }

  Future<bool> _toggleFavorite(Product product) async {
    final bool next = await widget.onToggleFavorite(product);
    if (!mounted) return next;

    setState(() {
      _feed = _applyFavorite(_feed, product.id, next);

      final List<Product> updated = List<Product>.of(_favorites);
      final int existing = updated.indexWhere((Product item) => item.id == product.id);

      if (next) {
        if (existing == -1) {
          updated.insert(0, product.copyWith(isFavorite: true));
        } else {
          updated[existing] = updated[existing].copyWith(isFavorite: true);
        }
      } else if (existing != -1) {
        updated.removeAt(existing);
      }

      _favorites = updated;
      _user = _user?.copyWith(favoritesCount: updated.length);
    });

    return next;
  }

  HomeFeed? _applyFavorite(HomeFeed? feed, int productId, bool isFavorite) {
    if (feed == null) return null;

    List<Product> map(List<Product> items) {
      return items
          .map((Product p) => p.id == productId ? p.copyWith(isFavorite: isFavorite) : p)
          .toList(growable: false);
    }

    return HomeFeed(
      categories: feed.categories,
      featured: map(feed.featured),
      latest: map(feed.latest),
      deals: map(feed.deals),
    );
  }

  void _openProduct(Product product) {
    final List<Product> related = <Product>[
      ...?_feed?.latest.where((Product p) => p.category.id == product.category.id && p.id != product.id),
      ...?_feed?.featured.where((Product p) => p.category.id == product.category.id && p.id != product.id),
    ];

    final Map<int, Product> unique = <int, Product>{};
    for (final Product item in related) {
      unique.putIfAbsent(item.id, () => item);
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(
          product: product,
          related: unique.values.take(6).toList(growable: false),
          onToggleFavorite: _toggleFavorite,
          onOpenProduct: _openProduct,
        ),
      ),
    );
  }

  void _openAllProducts({String? category, String title = 'All products'}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AllProductsScreen(
          api: widget.api,
          token: widget.token,
          initialCategory: category,
          title: title,
          onToggleFavorite: _toggleFavorite,
          onOpenProduct: _openProduct,
        ),
      ),
    );
  }

  Future<void> _refreshUser() async {
    try {
      final AppUser fresh = await widget.onRefreshProfile();
      if (!mounted) return;
      setState(() => _user = fresh);
    } catch (_) {
      // التحديث الصامت لا يجب أن يعطّل الواجهة.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppUser user = _user ?? widget.user;

    final List<Widget> pages = <Widget>[
      _buildHome(user),
      FavoritesScreen(
        products: _favorites,
        loading: _favoritesLoading,
        errorMessage: _favoritesError,
        onRefresh: _loadFavorites,
        onProductTap: _openProduct,
        onToggleFavorite: _toggleFavorite,
        onBrowse: () => setState(() => _index = 0),
      ),
      ProfileScreen(
        user: user,
        favoriteCount: _favorites.length,
        onEditProfile: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => EditProfileScreen(auth: widget.auth),
            ),
          );
          await _refreshUser();
        },
        onLogout: widget.onLogout,
        onOpenFavorites: () => setState(() => _index = 1),
        onOpenAbout: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
          );
        },
      ),
    ];

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && _index != 0) setState(() => _index = 0);
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: AppColors.surface,
                indicatorColor: AppColors.primarySoft,
                labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
                  (Set<WidgetState> states) => TextStyle(
                    fontSize: 11.5,
                    fontWeight: states.contains(WidgetState.selected)
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: states.contains(WidgetState.selected) ? AppColors.primary : AppColors.muted,
                  ),
                ),
                iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
                  (Set<WidgetState> states) => IconThemeData(
                    size: 22,
                    color: states.contains(WidgetState.selected) ? AppColors.primary : AppColors.muted,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (int value) {
                  HapticFeedback.selectionClick();
                  setState(() => _index = value);
                  if (value == 1) _loadFavorites();
                },
                height: 64,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                destinations: <NavigationDestination>[
                  const NavigationDestination(
                    icon: Icon(Icons.storefront_outlined),
                    selectedIcon: Icon(Icons.storefront),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: _favorites.isNotEmpty,
                      backgroundColor: AppColors.danger,
                      label: Text('${_favorites.length}'),
                      child: const Icon(Icons.favorite_border),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: _favorites.isNotEmpty,
                      backgroundColor: AppColors.danger,
                      label: Text('${_favorites.length}'),
                      child: const Icon(Icons.favorite),
                    ),
                    label: 'Favorites',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHome(AppUser user) {
    if (_feedLoading && _feed == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (_feedError != null && _feed == null) {
      return SafeArea(
        child: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Could not reach the server',
          message: '${_feedError!}\n\nMake sure the Laravel API is running and the base URL is correct.',
          actionLabel: 'Retry',
          onAction: _loadFeed,
        ),
      );
    }

    final HomeFeed feed = _feed ??
        const HomeFeed(
          categories: <CategorySummary>[],
          featured: <Product>[],
          latest: <Product>[],
          deals: <Product>[],
        );

    return HomeScreen(
      categories: feed.categories
          .map((CategorySummary c) => CategorySummaryView(
                id: c.id,
                name: c.name,
                slug: c.slug,
                icon: c.icon,
                productsCount: c.productsCount,
              ))
          .toList(growable: false),
      featured: feed.featured,
      latest: feed.latest,
      deals: feed.deals,
      userName: user.name.split(' ').first,
      favoriteCount: _favorites.length,
      lastSyncedAt: _lastSynced,
      onRefresh: _refreshAll,
      onProductTap: _openProduct,
      onToggleFavorite: _toggleFavorite,
      onSeeAll: (String? slug, String title) => _openAllProducts(category: slug, title: title),
      onCategoryTap: (String slug) => _openAllProducts(category: slug, title: slug),
      onOpenFavorites: () => setState(() => _index = 1),
    );
  }
}