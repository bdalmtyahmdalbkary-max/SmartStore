import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/product.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

/// تفاصيل المنتج مع معرض الصور، السعر، التقييم، والمنتجات المشابهة.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onToggleFavorite,
    required this.related,
    required this.onOpenProduct,
  });

  final Product product;
  final Future<bool> Function(Product product) onToggleFavorite;
  final List<Product> related;
  final void Function(Product product) onOpenProduct;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product _product = widget.product;
  late final List<String> _gallery = <String>[
    widget.product.imageUrl,
    ...widget.product.gallery.where((String url) => url != widget.product.imageUrl),
  ];
  int _imageIndex = 0;
  bool _busy = false;

  Future<void> _toggleFavorite() async {
    if (_busy) return;
    setState(() => _busy = true);

    final bool previous = _product.isFavorite;
    setState(() => _product = _product.copyWith(isFavorite: !previous));

    final bool next = await widget.onToggleFavorite(_product);
    if (!mounted) return;

    setState(() {
      _product = _product.copyWith(isFavorite: next);
      _busy = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(next ? 'Added to favorites.' : 'Removed from favorites.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Product product = _product;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            leading: _RoundButton(
              icon: Icons.arrow_back,
              onTap: () => Navigator.of(context).maybePop(),
              label: 'Back',
            ),
            actions: <Widget>[
              _RoundButton(
                icon: product.isFavorite ? Icons.favorite : Icons.favorite_border,
                active: product.isFavorite,
                onTap: _toggleFavorite,
                label: product.isFavorite ? 'Remove from favorites' : 'Add to favorites',
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _Gallery(
                images: _gallery,
                index: _imageIndex,
                onChanged: (int value) => setState(() => _imageIndex = value),
                hasDiscount: product.hasDiscount,
                discountPercent: product.discountPercent,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              transform: Matrix4.translationValues(0, -20, 0),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        product.category.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10.5,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      if (product.brand != null) ...<Widget>[
                        const SizedBox(width: 8),
                        Container(height: 3, width: 3, color: AppColors.muted),
                        const SizedBox(width: 8),
                        Text(
                          product.brand!,
                          style: const TextStyle(
                            fontSize: 10.5,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 24,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.star_rounded, size: 15, color: AppColors.accent),
                            const SizedBox(width: 3),
                            Text(
                              product.rating.toStringAsFixed(1),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${product.reviewsCount} reviews',
                        style: const TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                      const Spacer(),
                      Text(
                        product.inStock ? 'In stock' : 'Out of stock',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: product.inStock ? AppColors.primary : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        ProductCard.formatPrice(product.price),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: AppColors.ink,
                        ),
                      ),
                      if (product.oldPrice != null) ...<Widget>[
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            ProductCard.formatPrice(product.oldPrice!),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 18),
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.muted),
                  ),
                  const SizedBox(height: 20),
                  _SpecRow(label: 'Category', value: product.category.name),
                  _SpecRow(label: 'Brand', value: product.brand ?? '—'),
                  _SpecRow(label: 'Stock', value: '${product.stock} units'),
                  _SpecRow(label: 'Product code', value: 'SS-${product.id.toString().padLeft(5, '0')}'),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: product.isFavorite ? 'Saved to favorites' : 'Add to favorites',
                    icon: product.isFavorite ? Icons.favorite : Icons.favorite_border,
                    onPressed: _toggleFavorite,
                  ),
                  const SizedBox(height: 26),
                ],
              ),
            ),
          ),
          if (widget.related.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'You may also like',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 250,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.related.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (BuildContext context, int index) {
                          final Product item = widget.related[index];
                          return SizedBox(
                            width: 160,
                            child: ProductCard(
                              product: item,
                              onTap: () => widget.onOpenProduct(item),
                              onToggleFavorite: () => widget.onToggleFavorite(item),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.images,
    required this.index,
    required this.onChanged,
    required this.hasDiscount,
    required this.discountPercent,
  });

  final List<String> images;
  final int index;
  final ValueChanged<int> onChanged;
  final bool hasDiscount;
  final int discountPercent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        PageView.builder(
          itemCount: images.length,
          onPageChanged: onChanged,
          itemBuilder: (BuildContext context, int i) {
            return Container(
              color: const Color(0xFFF1F2EF),
              child: Image.network(
                images[i],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.image_not_supported_outlined, color: AppColors.muted, size: 32),
                ),
              ),
            );
          },
        ),
        if (hasDiscount)
          Positioned(
            top: 100,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                'SAVE $discountPercent%',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        if (images.length > 1)
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(images.length, (int i) {
                final bool active = i == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 6,
                  width: active ? 18 : 6,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.onTap,
    required this.label,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 1,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              height: 40,
              width: 40,
              child: Icon(
                icon,
                size: 19,
                color: active ? AppColors.danger : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}