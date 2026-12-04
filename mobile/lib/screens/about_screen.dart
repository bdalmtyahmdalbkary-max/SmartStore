import 'package:flutter/material.dart';

import '../core/api_config.dart';
import '../core/theme.dart';
import '../widgets/app_logo.dart';

/// صفحة "حول التطبيق": توضح البنية التقنية للمشروع
/// (Flutter + Laravel + MySQL) وهو مطلب تسليم جامعي.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<(String, String)> _stack = <(String, String)>[
    ('Frontend', 'Flutter + Dart'),
    ('Networking', 'package:http'),
    ('Local storage', 'shared_preferences'),
    ('Backend', 'Laravel REST API + PHP'),
    ('Database', 'MySQL'),
    ('App icon', 'flutter_launcher_icons'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
        ),
        title: const Text('About', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          const Center(child: AppLogo(size: 84, showWordmark: true)),
          const SizedBox(height: 18),
          const Center(
            child: Text(
              'Version 1.0.0',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'Smart Store is a Flutter storefront that reads its entire catalog from a Laravel REST API backed by MySQL. '
              'Accounts, favorites and password recovery are handled by the server, and the session is kept on the device with shared_preferences.',
              style: TextStyle(fontSize: 13.5, height: 1.6, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'TECHNOLOGY STACK',
            style: TextStyle(
              fontSize: 10.5,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 10),
          ..._stack.map(((String, String) item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      item.$1,
                      style: const TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ),
                  Text(
                    item.$2,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.cloud_outlined, size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'API: ${ApiConfig.baseUrl}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.primaryDark),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}