import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../widgets/common.dart';

/// صفحة المفضلة: تُجلب من /api/v1/favorites وترتبط بحساب المستخدم.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.products,
    required this.loading,
    required this.errorMessage,
    required this.onRefresh,
    required this.onProductTap,
    required this.onToggleFavorite,
    required this.onBrowse,
  });

  final List<Product> products;
  final bool loading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;
  final void Function(Product product) onProductTap;
  final void Function(Product product) onToggleFavorite;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        actions: <Widget>[
          if (products.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: Text(
                  '${products.length} saved',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        color: AppColors.primary,
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (loading && products.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (errorMessage != null && products.isEmpty) {
      return ListView(
        children: <Widget>[
          const SizedBox(height: 60),
          EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Could not load favorites',
            message: errorMessage!,
            actionLabel: 'Try again',
            onAction: onRefresh,
          ),
        ],
      );
    }

    if (products.isEmpty) {
      return ListView(
        children: <Widget>[
          const SizedBox(height: 60),
          EmptyState(
            icon: Icons.favorite_border,
            title: 'Nothing saved yet',
            message: 'Tap the heart on any product to keep it here for later.',
            actionLabel: 'Browse products',
            onAction: onBrowse,
          ),
        ],
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.62,
      ),
      itemCount: products.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = products[index];
        return ProductCard(
          product: product.copyWith(isFavorite: true),
          onTap: () => onProductTap(product),
          onToggleFavorite: () => onToggleFavorite(product),
        );
      },
    );
  }
}