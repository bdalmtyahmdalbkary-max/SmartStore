import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/app_user.dart';

/// صفحة الحساب: بيانات المستخدم، تعديل الملف الشخصي، وزر Logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.favoriteCount,
    required this.onEditProfile,
    required this.onLogout,
    required this.onOpenFavorites,
    required this.onOpenAbout,
  });

  final AppUser user;
  final int favoriteCount;
  final VoidCallback onEditProfile;
  final Future<void> Function() onLogout;
  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenAbout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  height: 60,
                  width: 60,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                      ),
                      if (user.city != null && user.city!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            const Icon(Icons.place_outlined, size: 13, color: AppColors.muted),
                            const SizedBox(width: 3),
                            Text(
                              user.city!,
                              style: const TextStyle(fontSize: 12, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StatsRow(favoriteCount: favoriteCount, phone: user.phone),
          const SizedBox(height: 24),
          const _GroupLabel('Account'),
          _Tile(
            icon: Icons.edit_outlined,
            label: 'Edit profile',
            trailing: 'Name, email, city',
            onTap: onEditProfile,
          ),
          _Tile(
            icon: Icons.favorite_border,
            label: 'My favorites',
            trailing: '$favoriteCount saved',
            onTap: onOpenFavorites,
          ),
          _Tile(
            icon: Icons.info_outline,
            label: 'About Smart Store',
            trailing: 'v1.0.0',
            onTap: onOpenAbout,
          ),
          const SizedBox(height: 24),
          const _GroupLabel('Session'),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: OutlinedButton.icon(
              onPressed: () => _confirmLogout(context),
              icon: const Icon(Icons.logout_rounded, size: 19, color: AppColors.danger),
              label: const Text('Logout', style: TextStyle(color: AppColors.danger)),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.danger.withValues(alpha: 0.04),
                side: BorderSide(color: AppColors.danger.withValues(alpha: 0.28)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Logging out revokes your access token on the server and clears it from this device.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.45),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Log out?', style: TextStyle(fontWeight: FontWeight.w700)),
          content: const Text(
            'You will need to sign in again to access your favorites and profile.',
            style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(foregroundColor: AppColors.muted),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await onLogout();
    }
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.favoriteCount, this.phone});

  final int favoriteCount;
  final String? phone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _StatBox(label: 'Saved items', value: '$favoriteCount'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatBox(
            label: 'Phone',
            value: (phone == null || phone!.isEmpty) ? 'Not set' : phone!,
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(fontSize: 11, letterSpacing: 0.4, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 10.5,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, size: 20, color: AppColors.primary),
        title: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}