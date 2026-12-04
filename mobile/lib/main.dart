import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/session_storage.dart';
import 'core/theme.dart';
import 'models/app_user.dart';
import 'models/product.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/api_service.dart';
import 'state/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  final SessionStorage storage = await SessionStorage.create();
  runApp(SmartStoreApp(storage: storage));
}

class SmartStoreApp extends StatefulWidget {
  const SmartStoreApp({super.key, required this.storage});

  final SessionStorage storage;

  @override
  State<SmartStoreApp> createState() => _SmartStoreAppState();
}

class _SmartStoreAppState extends State<SmartStoreApp> {
  late final ApiService _api = ApiService();
  late final AuthController _auth = AuthController(api: _api, storage: widget.storage);
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  bool _bootReady = false;
  bool _onboardingCompleted = false;

  @override
  void initState() {
    super.initState();
    _onboardingCompleted = widget.storage.onboardingCompleted;
    _auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _auth.dispose();
    _api.dispose();
    super.dispose();
  }

  void _onAuthChanged() => setState(() {});

  /// يُستدعى عند انتهاء مدة شاشة البداية: استعادة الجلسة ثم عرض الشاشة المناسبة.
  Future<void> _handleSplashFinished() async {
    await _auth.restore();
    if (!mounted) return;
    setState(() => _bootReady = true);
  }

  Future<void> _completeOnboarding() async {
    await widget.storage.setOnboardingCompleted(true);
    if (!mounted) return;
    setState(() => _onboardingCompleted = true);
  }

  Future<void> _skipOnboarding() async {
    await _completeOnboarding();
  }

  /// عند تسجيل الخروج: إغلاق أي شاشة متراكمة أولاً حتى لا تبقى فوق Login.
  Future<void> _handleLogout() async {
    _navigatorKey.currentState?.popUntil((Route<dynamic> route) => route.isFirst);
    await _auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Store',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      theme: AppTheme.light,
      home: _buildRoot(),
    );
  }

  Widget _buildRoot() {
    // 1) Splash: يفحص حالة المستخدم أثناء عرضه
    if (!_bootReady) {
      return SplashScreen(onReady: _handleSplashFinished);
    }

    // 2) Onboarding غير مكتمل
    if (!_onboardingCompleted) {
      return OnboardingScreen(
        onCompleted: _completeOnboarding,
        onSkip: _skipOnboarding,
      );
    }

    // 3) Onboarding مكتمل والمستخدم غير مسجل
    if (!_auth.isAuthenticated) {
      return LoginScreen(auth: _auth, api: _api);
    }

    // 4) مستخدم مسجل الدخول
    final AppUser user = _auth.user!;
    final String token = _auth.token!;

    return MainShell(
      key: ValueKey<String>('shell-${user.id}'),
      user: user,
      auth: _auth,
      api: _api,
      token: token,
      onLogout: _handleLogout,
      onLoadFeed: () => _api.fetchHome(token: token),
      onLoadFavorites: () => _api.fetchFavorites(token),
      onToggleFavorite: (Product product) =>
          _api.toggleFavorite(token: token, productId: product.id),
      onRefreshProfile: () async {
        final AppUser fresh = await _api.me(token);
        return fresh;
      },
    );
  }
}