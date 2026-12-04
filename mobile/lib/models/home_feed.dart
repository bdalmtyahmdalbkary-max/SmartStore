import 'product.dart';

/// حمولة نقطة /home كاملة: أقسام + مجموعات منتجات.
class HomeFeed {
  const HomeFeed({
    required this.categories,
    required this.featured,
    required this.latest,
    required this.deals,
  });

  final List<CategorySummary> categories;
  final List<Product> featured;
  final List<Product> latest;
  final List<Product> deals;

  factory HomeFeed.fromJson(Map<String, dynamic> json) {
    List<Product> parseProducts(String key) {
      final List<dynamic> raw = json[key] as List<dynamic>? ?? <dynamic>[];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(growable: false);
    }

    final List<dynamic> rawCategories = json['categories'] as List<dynamic>? ?? <dynamic>[];

    return HomeFeed(
      categories: rawCategories
          .whereType<Map<String, dynamic>>()
          .map(CategorySummary.fromJson)
          .toList(growable: false),
      featured: parseProducts('featured'),
      latest: parseProducts('latest'),
      deals: parseProducts('deals'),
    );
  }

  bool get isEmpty => featured.isEmpty && latest.isEmpty && deals.isEmpty;
}

class CategorySummary {
  const CategorySummary({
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

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    return CategorySummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      icon: json['icon'] as String?,
      productsCount: (json['products_count'] as num?)?.toInt() ?? 0,
    );
  }
}