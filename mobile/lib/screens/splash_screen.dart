import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// شاشة البداية: تعرض الشعار ثم تفحص حالة المستخدم عبر SharedPreferences
/// لتحدد المسار التالي (Onboarding / Login / Home).
///
/// نستخدم AnimatedOpacity لانتقال هادئ بدل حزمة Splash خارجية،
/// مع قفل شريط الحالة على النمط الفاتح أثناء العرض.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onReady,
  });

  /// يُستدعى بعد انتهاء مدة العرض، ويُمرَّر قرار التوجيه من الأعلى.
  final VoidCallback onReady;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final Animation<double> _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  late final Animation<double> _scale = Tween<double>(begin: 0.9, end: 1).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
  );

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    _scheduleExit();
  }

  Future<void> _scheduleExit() async {
    await Future<void>.delayed(const Duration(milliseconds: 1900));
    if (!mounted) return;
    widget.onReady();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFF8F9F6), Color(0xFFE7F1ED)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              const Spacer(flex: 3),
              FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: const _SplashIdentity(),
                ),
              ),
              const Spacer(flex: 2),
              FadeTransition(
                opacity: _fade,
                child: Column(
                  children: <Widget>[
                    const SizedBox(
                      height: 26,
                      width: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.2, color: Color(0xFF0E7C66)),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Preparing your store…',
                      style: TextStyle(
                        fontSize: 12.5,
                        letterSpacing: 0.2,
                        color: const Color(0xFF101B18).withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashIdentity extends StatelessWidget {
  const _SplashIdentity();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          height: 108,
          width: 108,
          decoration: BoxDecoration(
            color: const Color(0xFF0E7C66),
            borderRadius: BorderRadius.circular(30),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF0E7C66).withValues(alpha: 0.26),
                blurRadius: 34,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              Center(
                child: Icon(Icons.shopping_bag_outlined, size: 56, color: Colors.white),
              ),
              Positioned(
                top: 17,
                right: 17,
                child: Icon(Icons.auto_awesome, size: 20, color: Color(0xFFF0B429)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Smart Store',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: Color(0xFF101B18),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Emerging tech, thoughtfully curated',
          style: TextStyle(
            fontSize: 13,
            color: const Color(0xFF101B18).withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}