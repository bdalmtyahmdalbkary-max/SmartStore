/// قسم منتجات (CategoryResource).
class ProductCategory {
  const ProductCategory({required this.id, required this.name, required this.slug});

  final int id;
  final String name;
  final String slug;

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'All',
      slug: json['slug'] as String? ?? '',
    );
  }
}

/// منتج واحد قادم من Laravel (ProductResource) والمخزّن في MySQL.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    required this.rating,
    required this.reviewsCount,
    required this.stock,
    required this.imageUrl,
    required this.category,
    this.brand,
    this.oldPrice,
    this.discountPercent = 0,
    this.isFavorite = false,
    this.gallery = const <String>[],
  });

  final int id;
  final String name;
  final String slug;
  final String description;
  final String? brand;
  final double price;
  final double? oldPrice;
  final int discountPercent;
  final double rating;
  final int reviewsCount;
  final int stock;
  final String imageUrl;
  final List<String> gallery;
  final ProductCategory category;
  final bool isFavorite;

  bool get inStock => stock > 0;
  bool get hasDiscount => discountPercent > 0 && oldPrice != null;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String? ?? '',
      brand: json['brand'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      oldPrice: (json['old_price'] as num?)?.toDouble(),
      discountPercent: (json['discount_percent'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'] as String? ?? '',
      gallery: (json['gallery'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic e) => e.toString())
          .toList(growable: false),
      category: ProductCategory.fromJson(
        (json['category'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      isFavorite: json['is_favorite'] as bool? ?? false,
    );
  }

  Product copyWith({bool? isFavorite}) {
    return Product(
      id: id,
      name: name,
      slug: slug,
      description: description,
      brand: brand,
      price: price,
      oldPrice: oldPrice,
      discountPercent: discountPercent,
      rating: rating,
      reviewsCount: reviewsCount,
      stock: stock,
      imageUrl: imageUrl,
      gallery: gallery,
      category: category,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}