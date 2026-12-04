/// إعدادات الاتصال بخادم Laravel.
///
/// عند التشغيل على محاكي أندرويد استخدم 10.0.2.2 بدل 127.0.0.1،
/// لأن المحاكي يرى جهاز الكمبيوتر المضيف عبر هذا العنوان.
///
/// يمكن تجاوز العنوان وقت البناء:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const Duration requestTimeout = Duration(seconds: 20);
}