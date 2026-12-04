import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/product.dart';

/// شعار التطبيق: علامة حقيبة متجر مع وميض ذهبي، مرسومة بالكود
/// حتى تبقى حادة في كل المقاسات وتُستخدم في Splash وOnboarding.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96, this.showWordmark = false});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final Widget mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: Icon(
              Icons.shopping_bag_outlined,
              size: size * 0.52,
              color: Colors.white,
            ),
          ),
          Positioned(
            top: size * 0.16,
            right: size * 0.16,
            child: Icon(Icons.auto_awesome, size: size * 0.2, color: AppColors.accent),
          ),
        ],
      ),
    );

    if (!showWordmark) return mark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        mark,
        SizedBox(height: size * 0.22),
        Text(
          'Smart Store',
          style: TextStyle(
            fontSize: size * 0.26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}