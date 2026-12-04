import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// تخزين محلي دائم فوق SharedPreferences.
///
/// يحفظ:
/// - حالة إكمال Onboarding
/// - توكن المصادقة (Sanctum)
/// - بيانات المستخدم الحالي (JSON)
class SessionStorage {
  SessionStorage(this._prefs);

  final SharedPreferences _prefs;

  static const String _kOnboardingKey = 'onboarding_completed';
  static const String _kTokenKey = 'auth_token';
  static const String _kUserKey = 'auth_user';

  static Future<SessionStorage> create() async {
    return SessionStorage(await SharedPreferences.getInstance());
  }

  bool get onboardingCompleted => _prefs.getBool(_kOnboardingKey) ?? false;

  Future<void> setOnboardingCompleted(bool value) =>
      _prefs.setBool(_kOnboardingKey, value);

  String? get token => _prefs.getString(_kTokenKey);

  Future<void> saveSession({required String token, required Map<String, dynamic> user}) async {
    await _prefs.setString(_kTokenKey, token);
    await _prefs.setString(_kUserKey, jsonEncode(user));
  }

  Map<String, dynamic>? readUser() {
    final String? raw = _prefs.getString(_kUserKey);
    if (raw == null) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> updateUser(Map<String, dynamic> user) =>
      _prefs.setString(_kUserKey, jsonEncode(user));

  /// حذف التوكن وبيانات المستخدم مع الإبقاء على حالة Onboarding،
  /// حتى لا يرى المستخدم شاشات التعريف مرة أخرى بعد تسجيل الخروج.
  Future<void> clearSession() async {
    await _prefs.remove(_kTokenKey);
    await _prefs.remove(_kUserKey);
  }
}