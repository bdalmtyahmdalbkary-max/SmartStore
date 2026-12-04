import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/app_logo.dart';

/// تعريف بثلاث شاشات: الهوية، المميزات، ثم رسالة الترحيب.
///
/// تُحفظ حالة الإكمال في SharedPreferences فلا تظهر مرة أخرى.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onCompleted,
    required this.onSkip,
  });

  final Future<void> Function() onCompleted;
  final VoidCallback onSkip;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  static const List<_OnboardingPage> _pages = <_OnboardingPage>[
    _OnboardingPage(
      badge: 'WELCOME',
      title: 'Everything tech,\nin one calm place.',
      body:
          'Smart Store curates the electronics worth owning — headphones, wearables, keyboards and power gear, all in a single clean storefront.',
      kind: _PageKind.identity,
    ),
    _OnboardingPage(
      badge: 'WHY SMART STORE',
      title: 'Built around\nthe way you shop.',
      body:
          'Live catalog straight from our servers, a favorites list that follows your account, and secure account recovery when you need it.',
      kind: _PageKind.features,
    ),
    _OnboardingPage(
      badge: 'READY WHEN YOU ARE',
      title: 'Welcome to\nSmart Store.',
      body:
          'Create an account to save favorites and keep your details in sync — or sign in if you are already one of us.',
      kind: _PageKind.welcome,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isLast => _index == _pages.length - 1;

  Future<void> _next() async {
    if (_isLast) {
      await widget.onCompleted();
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: <Widget>[
                  if (!_isLast)
                    TextButton(
                      onPressed: widget.onSkip,
                      style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                      child: const Text('Skip'),
                    )
                  else
                    const SizedBox(height: 40),
                  const Spacer(),
                  Text(
                    '${_index + 1} / ${_pages.length}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (int index) => setState(() => _index = index),
                itemBuilder: (BuildContext context, int index) {
                  return _PageBody(page: _pages[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(_pages.length, (int i) {
                      final bool active = i == _index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        height: 6,
                        width: active ? 22 : 6,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _next,
                      child: Text(_isLast ? 'Get Started' : 'Continue'),
                    ),
                  ),
                  if (_isLast) ...<Widget>[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: widget.onSkip,
                      child: const Text('I already have an account'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _PageKind { identity, features, welcome }

class _OnboardingPage {
  const _OnboardingPage({
    required this.badge,
    required this.title,
    required this.body,
    required this.kind,
  });

  final String badge;
  final String title;
  final String body;
  final _PageKind kind;
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Center(
              child: switch (page.kind) {
                _PageKind.identity => const _IdentityVisual(),
                _PageKind.features => const _FeaturesVisual(),
                _PageKind.welcome => const _WelcomeVisual(),
              },
            ),
          ),
          Text(
            page.badge,
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            page.title,
            style: const TextStyle(
              fontSize: 30,
              height: 1.16,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            page.body,
            style: const TextStyle(fontSize: 14, height: 1.55, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _IdentityVisual extends StatelessWidget {
  const _IdentityVisual();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const AppLogo(size: 104),
        const SizedBox(height: 20),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.verified_outlined, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Curated electronics · Real inventory',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FeaturesVisual extends StatelessWidget {
  const _FeaturesVisual();

  static const List<(IconData, String, String)> _items = <(IconData, String, String)>[
    (Icons.bolt_outlined, 'Live catalog', 'Products served from our Laravel API'),
    (Icons.favorite_border, 'Favorites', 'Saved to your account, not the device'),
    (Icons.lock_outline, 'Secure recovery', 'One-time codes sent to your email'),
    (Icons.person_outline, 'Your profile', 'Keep your details up to date'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: _items.map(((IconData, String, String) item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(item.$1, size: 19, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.$2,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.$3,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _WelcomeVisual extends StatelessWidget {
  const _WelcomeVisual();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(Icons.shopping_bag_outlined, size: 52, color: Colors.white),
          const SizedBox(height: 12),
          const Text(
            'Smart Store',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your next upgrade starts here',
            style: TextStyle(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}