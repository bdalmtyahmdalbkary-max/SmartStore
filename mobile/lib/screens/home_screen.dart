import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';

/// الصفحة الرئيسية: كل شيء هنا يأتي من Laravel REST API
/// (منتجات، أقسام، عروض) ولا توجد أي بيانات ثابتة في التطبيق.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.categories,
    required this.featured,
    required this.latest,
    required this.deals,
    required this.userName,
    required this.favoriteCount,
    required this.lastSyncedAt,
    required this.onRefresh,
    required this.onProductTap,
    required this.onToggleFavorite,
    required this.onSeeAll,
    required this.onCategoryTap,
    required this.onOpenFavorites,
  });

  final List<CategorySummaryView> categories;
  final List<Product> featured;
  final List<Product> latest;
  final List<Product> deals;
  final String userName;
  final int favoriteCount;
  final DateTime? lastSyncedAt;
  final Future<void> Function() onRefresh;
  final void Function(Product product) onProductTap;
  final void Function(Product product) onToggleFavorite;
  final void Function(String? categorySlug, String title) onSeeAll;
  final void Function(String categorySlug) onCategoryTap;
  final VoidCallback onOpenFavorites;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: _HomeHeader(
              userName: userName,
              favoriteCount: favoriteCount,
              onOpenFavorites: onOpenFavorites,
            ),
          ),
          if (deals.isNotEmpty) ...<Widget>[
            const SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Deals of the week',
                subtitle: 'Limited stock at reduced prices',
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 214,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: deals.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final Product product = deals[index];
                    return SizedBox(
                      width: 170,
                      child: _DealCard(
                        product: product,
                        onTap: () => onProductTap(product),
                        onToggleFavorite: () => onToggleFavorite(product),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
          if (categories.isNotEmpty) ...<Widget>[
            const SliverToBoxAdapter(
              child: SectionHeader(title: 'Browse by category'),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final CategorySummaryView category = categories[index];
                    return _CategoryChip(
                      category: category,
                      onTap: () => onCategoryTap(category.slug),
                    );
                  },
                ),
              ),
            ),
          ],
          if (featured.isNotEmpty) ...<Widget>[
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Featured',
                subtitle: 'Hand-picked by our team',
                actionLabel: 'See all',
                onAction: () => onSeeAll(null, 'All products'),
              ),
            ),
            _ProductGrid(
              products: featured,
              onProductTap: onProductTap,
              onToggleFavorite: onToggleFavorite,
            ),
          ],
          if (latest.isNotEmpty) ...<Widget>[
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'New arrivals',
                subtitle: lastSyncedAt == null ? null : 'Synced ${_timeLabel(lastSyncedAt!)}',
              ),
            ),
            _ProductGrid(
              products: latest,
              onProductTap: onProductTap,
              onToggleFavorite: onToggleFavorite,
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    );
  }

  static String _timeLabel(DateTime time) {
    final Duration diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }
}

/// نسخة عرض مبسطة لقسم المنتجات (تفصل النموذج عن واجهة الصفحة).
class CategorySummaryView {
  const CategorySummaryView({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    this.productsCount = 0,
  });

  final int id;
  final String name;
  final String slug;
  final String? icon;
  final int productsCount;
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.userName,
    required this.favoriteCount,
    required this.onOpenFavorites,
  });

  final String userName;
  final int favoriteCount;
  final VoidCallback onOpenFavorites;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _greeting(),
                      style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderIcon(
                icon: Icons.favorite_border,
                badge: favoriteCount,
                onTap: onOpenFavorites,
                semanticLabel: 'Open favorites',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Fresh gear, fair prices',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'New electronics added every week.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _greeting() {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.badge = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(icon, size: 20, color: AppColors.ink),
                if (badge > 0)
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(minWidth: 14),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({
    required this.products,
    required this.onProductTap,
    required this.onToggleFavorite,
  });

  final List<Product> products;
  final void Function(Product product) onProductTap;
  final void Function(Product product) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.62,
        ),
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            final Product product = products[index];
            return ProductCard(
              product: product,
              onTap: () => onProductTap(product),
              onToggleFavorite: () => onToggleFavorite(product),
            );
          },
          childCount: products.length,
        ),
      ),
    );
  }
}

class _DealCard extends StatelessWidget {
  const _DealCard({
    required this.product,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  children: <Widget>[
                    AspectRatio(
                      aspectRatio: 1.35,
                      child: Container(
                        color: const Color(0xFFF1F2EF),
                        child: Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.image_not_supported_outlined, color: AppColors.muted),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          '-${product.discountPercent}%',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onToggleFavorite,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              product.isFavorite ? Icons.favorite : Icons.favorite_border,
                              size: 15,
                              color: product.isFavorite ? AppColors.danger : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: <Widget>[
                        Text(
                          ProductCard.formatPrice(product.price),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    if (product.oldPrice != null)
                      Text(
                        ProductCard.formatPrice(product.oldPrice!),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.onTap});

  final CategorySummaryView category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 104,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(_iconFor(category.icon), size: 16, color: AppColors.primary),
              ),
              const SizedBox(height: 9),
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                '${category.productsCount} items',
                style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconFor(String? icon) {
    switch (icon) {
      case 'headphones':
        return Icons.headphones_outlined;
      case 'watch':
        return Icons.watch_outlined;
      case 'keyboard':
        return Icons.keyboard_outlined;
      case 'battery':
        return Icons.battery_charging_full_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}