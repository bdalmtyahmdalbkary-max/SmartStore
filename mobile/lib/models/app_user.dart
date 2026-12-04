/// نموذج المستخدم القادم من Laravel (UserResource).
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.city,
    this.avatarUrl,
    this.favoritesCount,
  });

  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? city;
  final String? avatarUrl;
  final int? favoritesCount;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      city: json['city'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      favoritesCount: (json['favorites_count'] as num?)?.toInt(),
    );
  }

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? city,
    int? favoritesCount,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      avatarUrl: avatarUrl,
      favoritesCount: favoritesCount ?? this.favoritesCount,
    );
  }

  /// الحروف الأولى من الاسم، تُستخدم في صورة الحساب الرمزية.
  String get initials {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }
}