import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../models/app_user.dart';
import '../models/home_feed.dart';
import '../models/product.dart';

/// نتيجة تسجيل الدخول/إنشاء الحساب: المستخدم + التوكن.
class AuthResult {
  const AuthResult({required this.user, required this.token});

  final AppUser user;
  final String token;
}

/// صفحة منتجات جاهزة للعرض مع معلومات الترقيم.
class ProductPage {
  const ProductPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<Product> items;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}

/// كل نداءات Laravel REST API في مكان واحد.
class ApiService {
  ApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  // ------------------------- المصادقة -------------------------

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final Map<String, dynamic> res = await _client.post('/register', body: <String, dynamic>{
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'device_name': 'smart-store-flutter',
    });

    return _authFrom(res);
  }

  Future<AuthResult> login({required String email, required String password}) async {
    final Map<String, dynamic> res = await _client.post('/login', body: <String, dynamic>{
      'email': email,
      'password': password,
      'device_name': 'smart-store-flutter',
    });

    return _authFrom(res);
  }

  /// إبطال التوكن في Laravel ثم تنظيف التخزين المحلي يقوم به المتحكم.
  Future<void> logout(String token) async {
    await _client.post('/logout', token: token);
  }

  Future<AppUser> me(String token) async {
    final Map<String, dynamic> res = await _client.get('/user', token: token);
    return AppUser.fromJson(_dataMap(res));
  }

  Future<AppUser> updateProfile({
    required String token,
    required String name,
    required String email,
    String? phone,
    String? city,
  }) async {
    final Map<String, dynamic> res = await _client.put('/profile', token: token, body: <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'city': city,
    });
    return AppUser.fromJson(_dataMap(res));
  }

  // ------------------------- استعادة كلمة المرور -------------------------

  /// يطلب من Laravel إنشاء OTP وإرساله بالبريد.
  Future<int> requestPasswordResetCode(String email) async {
    final Map<String, dynamic> res = await _client.post('/password/forgot', body: <String, dynamic>{
      'email': email,
    });
    final Map<String, dynamic> data = _dataMap(res);
    return (data['expires_in_minutes'] as num?)?.toInt() ?? 10;
  }

  /// يتحقق من الرمز ويعيد reset_token المطلوب لخطوة التعيين.
  Future<String> verifyResetCode({required String email, required String code}) async {
    final Map<String, dynamic> res = await _client.post('/password/verify', body: <String, dynamic>{
      'email': email,
      'code': code,
    });
    final String? token = _dataMap(res)['reset_token'] as String?;
    if (token == null || token.isEmpty) {
      throw ApiException('The server did not return a reset session. Please try again.');
    }
    return token;
  }

  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _client.post('/password/reset', body: <String, dynamic>{
      'email': email,
      'reset_token': resetToken,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  // ------------------------- المنتجات -------------------------

  Future<HomeFeed> fetchHome({String? token}) async {
    final Map<String, dynamic> res = await _client.get('/home', token: token);
    return HomeFeed.fromJson(_dataMap(res));
  }

  Future<ProductPage> fetchProducts({
    String? token,
    String? search,
    String? category,
    String sort = 'latest',
    int page = 1,
    int perPage = 10,
  }) async {
    final Map<String, dynamic> res = await _client.get(
      '/products',
      token: token,
      query: <String, String>{
        'page': '$page',
        'per_page': '$perPage',
        'sort': sort,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (category != null && category.isNotEmpty) 'category': category,
      },
    );

    final Map<String, dynamic> data = _dataMap(res);
    final List<dynamic> items = data['items'] as List<dynamic>? ?? <dynamic>[];
    final Map<String, dynamic> meta = (data['meta'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    return ProductPage(
      items: items.whereType<Map<String, dynamic>>().map(Product.fromJson).toList(growable: false),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? items.length,
    );
  }

  Future<Product> fetchProduct(String slug, {String? token}) async {
    final Map<String, dynamic> res = await _client.get('/products/$slug', token: token);
    final Map<String, dynamic> data = _dataMap(res);
    return Product.fromJson((data['product'] as Map<String, dynamic>?) ?? <String, dynamic>{});
  }

  // ------------------------- المفضلة -------------------------

  Future<List<Product>> fetchFavorites(String token) async {
    final Map<String, dynamic> res = await _client.get('/favorites', token: token);
    final List<dynamic> items = res['data'] as List<dynamic>? ?? <dynamic>[];
    return items.whereType<Map<String, dynamic>>().map(Product.fromJson).toList(growable: false);
  }

  /// يعيد الحالة الجديدة للمنتج بعد التبديل.
  Future<bool> toggleFavorite({required String token, required int productId}) async {
    final Map<String, dynamic> res = await _client.post(
      '/favorites/toggle',
      token: token,
      body: <String, dynamic>{'product_id': productId},
    );
    return (_dataMap(res)['is_favorite'] as bool?) ?? false;
  }

  // ------------------------- مساعدات -------------------------

  AuthResult _authFrom(Map<String, dynamic> res) {
    final Map<String, dynamic> data = _dataMap(res);
    final Map<String, dynamic>? userJson = data['user'] as Map<String, dynamic>?;
    final String? token = data['token'] as String?;

    if (userJson == null || token == null || token.isEmpty) {
      throw ApiException('The server response was incomplete. Please try again.');
    }

    return AuthResult(user: AppUser.fromJson(userJson), token: token);
  }

  Map<String, dynamic> _dataMap(Map<String, dynamic> res) {
    final Object? data = res['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  void dispose() => _client.dispose();
}