import 'package:flutter_test/flutter_test.dart';
import 'package:smart_store/models/app_user.dart';
import 'package:smart_store/models/home_feed.dart';
import 'package:smart_store/models/product.dart';

/// اختبارات وحدة للنماذج: تتحقق أن استجابات Laravel الحقيقية
/// تُحوَّل بشكل صحيح إلى كائنات يستخدمها التطبيق.
void main() {
  group('Product.fromJson', () {
    final Map<String, dynamic> payload = <String, dynamic>{
      'id': 1,
      'name': 'Aurora Pro Wireless Headphones',
      'slug': 'aurora-pro-wireless-headphones',
      'brand': 'Aurora',
      'description': 'Over-ear noise cancelling headphones.',
      'price': 899.0,
      'old_price': 1099.0,
      'discount_percent': 18,
      'rating': 4.8,
      'reviews_count': 2314,
      'stock': 24,
      'in_stock': true,
      'image_url': 'http://10.0.2.2:8000/images/products/product-headphones.png',
      'gallery': <String>['http://10.0.2.2:8000/images/products/product-headphones.png'],
      'is_featured': true,
      'is_favorite': false,
      'category': <String, dynamic>{'id': 1, 'name': 'Audio', 'slug': 'audio'},
    };

    test('parses every field returned by the API', () {
      final Product product = Product.fromJson(payload);

      expect(product.id, 1);
      expect(product.name, 'Aurora Pro Wireless Headphones');
      expect(product.price, 899.0);
      expect(product.oldPrice, 1099.0);
      expect(product.discountPercent, 18);
      expect(product.rating, 4.8);
      expect(product.stock, 24);
      expect(product.inStock, isTrue);
      expect(product.hasDiscount, isTrue);
      expect(product.category.slug, 'audio');
      expect(product.isFavorite, isFalse);
    });

    test('copyWith toggles only the favorite flag', () {
      final Product product = Product.fromJson(payload);
      final Product favorited = product.copyWith(isFavorite: true);

      expect(favorited.isFavorite, isTrue);
      expect(favorited.name, product.name);
      expect(favorited.price, product.price);
    });

    test('tolerates missing optional fields', () {
      final Product product = Product.fromJson(<String, dynamic>{
        'id': 9,
        'name': 'Volt 20K Power Bank',
        'slug': 'volt-20k-power-bank',
        'description': 'Slim power bank.',
        'price': 189,
        'rating': 4.5,
        'reviews_count': 10,
        'stock': 0,
        'image_url': '',
        'category': <String, dynamic>{},
      });

      expect(product.oldPrice, isNull);
      expect(product.hasDiscount, isFalse);
      expect(product.inStock, isFalse);
      expect(product.gallery, isEmpty);
    });
  });

  group('HomeFeed.fromJson', () {
    test('splits categories, featured, latest and deals', () {
      final HomeFeed feed = HomeFeed.fromJson(<String, dynamic>{
        'categories': <dynamic>[
          <String, dynamic>{'id': 1, 'name': 'Audio', 'slug': 'audio', 'products_count': 3},
        ],
        'featured': <dynamic>[
          <String, dynamic>{
            'id': 1,
            'name': 'Headphones',
            'slug': 'headphones',
            'description': 'x',
            'price': 10,
            'rating': 4,
            'reviews_count': 1,
            'stock': 5,
            'image_url': '',
            'category': <String, dynamic>{'id': 1, 'name': 'Audio', 'slug': 'audio'},
          },
        ],
        'latest': <dynamic>[],
        'deals': <dynamic>[],
      });

      expect(feed.categories.single.name, 'Audio');
      expect(feed.categories.single.productsCount, 3);
      expect(feed.featured.single.name, 'Headphones');
      expect(feed.latest, isEmpty);
      expect(feed.isEmpty, isFalse);
    });
  });

  group('AppUser', () {
    test('builds initials from the full name', () {
      const AppUser user = AppUser(id: 1, name: 'Dina Al-Motwakil', email: 'dina@example.com');
      expect(user.initials, 'DA');
    });

    test('falls back to a single letter', () {
      const AppUser user = AppUser(id: 1, name: 'Dina', email: 'dina@example.com');
      expect(user.initials, 'D');
    });
  });
}