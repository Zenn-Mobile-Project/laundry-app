import 'package:flutter/material.dart';

import '../../../../core/auth_session.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/laundry_illustration.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../support/presentation/screens/help_support_screen.dart';

/// Step 5 - My Profile: addresses, payment methods, preferences, settings
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;
  String _displayName = 'Omar Mohamed';
  String _displayPhone = '+20 100 123 4567';

  @override
  void initState() {
    super.initState();
    _displayName = AuthSession.userName ?? _displayName;
    _displayPhone = AuthSession.userPhone ?? _displayPhone;
    _refreshProfile();
  }

  Future<void> _refreshProfile() async {
    if (!AuthSession.isLoggedIn) return;
    try {
      final user = await AuthRepository.instance.fetchMe();
      if (!mounted) return;
      setState(() {
        _displayName = (user['name'] as String?) ?? _displayName;
        _displayPhone = (user['phone'] as String?) ?? _displayPhone;
      });
    } catch (_) {
      // Keep session/last-known values offline.
    }
  }

  void _showInfo(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showInfo('Settings', 'App settings will appear here.'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Center(
            child: Stack(
              children: [
                const ClipOval(
                  child: SizedBox(
                    width: 108,
                    height: 108,
                    child: LaundryArt(kind: LaundryArtKind.avatarUser),
                  ),
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: const Color(0xFFE6F2F1),
                      child: const Icon(Icons.edit, size: 13, color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(_displayName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone_outlined, size: 16, color: AppColors.textGrey),
              const SizedBox(width: 6),
              Text(_displayPhone, style: const TextStyle(color: AppColors.textGrey, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _menuTile(
                  Icons.location_on_outlined,
                  'Saved Addresses',
                  '2 Addresses',
                  onTap: () => _showInfo(
                    'Saved Addresses',
                    '1. 123 Main Street, Cairo (Home)\n2. Office — 45 Nile Corniche, Cairo',
                  ),
                ),
                _divider(),
                _menuTile(
                  Icons.credit_card_outlined,
                  'Payment Methods',
                  '•••• 4532',
                  onTap: () => _showInfo('Payment Methods', 'Visa ending in 4532'),
                ),
                _divider(),
                _menuTile(
                  Icons.checkroom,
                  'Laundry Preferences',
                  'Wash & Iron',
                  onTap: () => _showInfo('Laundry Preferences', 'Preferred service: Wash & Iron'),
                ),
                _divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_outlined, color: AppColors.primary, size: 24),
                      const SizedBox(width: 14),
                      const Expanded(child: Text('Notifications', style: TextStyle(fontSize: 16, color: AppColors.textDark))),
                      Switch(
                        value: _notifications,
                        activeColor: AppColors.primary,
                        onChanged: (v) => setState(() => _notifications = v),
                      ),
                    ],
                  ),
                ),
                _divider(),
                InkWell(
                  onTap: () => _showInfo('Language', 'English (Arabic coming soon)'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        Icon(Icons.language, color: AppColors.primary, size: 24),
                        SizedBox(width: 14),
                        Expanded(child: Text('Language', style: TextStyle(fontSize: 16, color: AppColors.textDark))),
                        Text('English', style: TextStyle(color: AppColors.textGrey)),
                        Icon(Icons.chevron_right, color: AppColors.textGrey),
                      ],
                    ),
                  ),
                ),
                _divider(),
                _menuTile(
                  Icons.shield_outlined,
                  'Privacy & Security',
                  null,
                  onTap: () => _showInfo('Privacy & Security', 'Your data is encrypted and never sold.'),
                ),
                _divider(),
                _menuTile(
                  Icons.headset_mic_outlined,
                  'Help & Support',
                  null,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () async {
                await AuthRepository.instance.logout();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, color: AppColors.primary),
              label: const Text('Log Out', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE6F2F1),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(height: 1, indent: 18, endIndent: 18, color: Colors.grey.shade200);

  Widget _menuTile(IconData icon, String title, String? subtitle, {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, color: AppColors.textDark)),
                  if (subtitle != null)
                    Text(subtitle, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
