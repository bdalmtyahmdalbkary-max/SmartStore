import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';
import '../core/session_storage.dart';
import '../models/app_user.dart';
import '../services/api_service.dart';

/// حالة المصادقة العامة للتطبيق.
///
/// تحمل المستخدم الحالي والتوكن، وتُبقي SharedPreferences
/// متزامنة مع كل تغيير في حالة الجلسة.
class AuthController extends ChangeNotifier {
  AuthController({required ApiService api, required SessionStorage storage})
      : _api = api,
        _storage = storage;

  final ApiService _api;
  final SessionStorage _storage;

  AppUser? _user;
  String? _token;
  bool _busy = false;

  AppUser? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isBusy => _busy;

  /// يستعيد الجلسة من SharedPreferences عند تشغيل التطبيق.
  Future<void> restore() async {
    _token = _storage.token;
    final Map<String, dynamic>? cached = _storage.readUser();

    if (_token == null || cached == null) {
      _token = null;
      _user = null;
      return;
    }

    _user = AppUser.fromJson(cached);

    // تحديث صامت لبيانات المستخدم من الخادم؛ الفشل لا يُسقط الجلسة.
    try {
      final AppUser fresh = await _api.me(_token!);
      _user = fresh;
      await _storage.updateUser(_toJson(fresh));
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await clearSession();
      }
    }
  }

  Future<void> login({required String email, required String password}) async {
    _setBusy(true);
    try {
      final AuthResult result = await _api.login(email: email, password: password);
      await _persist(result);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _setBusy(true);
    try {
      final AuthResult result = await _api.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      await _persist(result);
    } finally {
      _setBusy(false);
    }
  }

  /// إبطال التوكن في Laravel ثم حذف بيانات الجلسة محلياً.
  Future<void> logout() async {
    final String? current = _token;

    if (current != null) {
      try {
        await _api.logout(current);
      } on ApiException {
        // حتى لو فشل الاتصال، يجب أن ينتهي تسجيل الخروج محلياً.
      }
    }

    await clearSession();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? city,
  }) async {
    final String? current = _token;
    if (current == null) return;

    _setBusy(true);
    try {
      final AppUser updated = await _api.updateProfile(
        token: current,
        name: name,
        email: email,
        phone: phone,
        city: city,
      );
      _user = updated;
      await _storage.updateUser(_toJson(updated));
      notifyListeners();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> clearSession() async {
    await _storage.clearSession();
    _token = null;
    _user = null;
    notifyListeners();
  }

  Future<void> _persist(AuthResult result) async {
    _token = result.token;
    _user = result.user;
    await _storage.saveSession(token: result.token, user: _toJson(result.user));
    notifyListeners();
  }

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }

  Map<String, dynamic> _toJson(AppUser user) {
    return <String, dynamic>{
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'city': user.city,
      'avatar_url': user.avatarUrl,
      'favorites_count': user.favoritesCount,
    };
  }
}