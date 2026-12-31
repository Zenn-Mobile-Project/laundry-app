import 'package:flutter/material.dart';

import '../../../../core/auth_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/laundry_illustration.dart';
import '../../../../core/widgets/service_image.dart';
import '../../../orders/presentation/screens/order_history_screen.dart';
import '../../../services/data/models/service_model.dart';
import '../../../services/presentation/screens/service_details_screen.dart';
import '../../../services/presentation/screens/services_screen.dart';
import '../../../tracking/presentation/screens/track_order_screen.dart';

/// Step 2 - Home: greeting, address, Our Services, Express Laundry, Recent Orders
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openService(BuildContext context, LaundryService service) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ServiceDetailsScreen(service: service)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts = <(String, LaundryService, LaundryArtKind)>[
      ('Washing', laundryServices[0], LaundryArtKind.washingMachine),
      ('Wash &\nIroning', laundryServices[1], LaundryArtKind.basketTowels),
      ('Dry\nCleaning', laundryServices[2], LaundryArtKind.shirt),
      ('Ironing\nOnly', laundryServices[3], LaundryArtKind.iron),
    ];

    final sessionName = AuthSession.userName?.trim();
    final displayName =
        (sessionName == null || sessionName.isEmpty) ? 'Omar' : sessionName.split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Good Morning,', style: TextStyle(color: AppColors.textGrey, fontSize: 15)),
                      Text(
                        displayName,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
                          const SizedBox(width: 4),
                          const Text('123 Main Street, Cairo', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                          const Icon(Icons.chevron_right, size: 16, color: AppColors.textGrey),
                          const Spacer(),
                        ],
                      ),
                    ],
                  ),
                ),
                Stack(
                  children: [
                    IconButton(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No new notifications')),
                      ),
                      icon: const Icon(Icons.notifications_none, size: 26),
                    ),
                    const Positioned(
                      right: 10,
                      top: 8,
                      child: CircleAvatar(radius: 4, backgroundColor: Colors.orange),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Promo card
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ServicesScreen()),
              ),
              child: Container(
                height: 150,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(colors: [Color(0xFF0E7C7B), Color(0xFF4FA3A5)]),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Fresh Clothes.\nMore Time.',
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, height: 1.2),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryDark,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Book a Pickup', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                SizedBox(width: 6),
                                Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: const SizedBox(
                        width: 128,
                        height: 112,
                        child: LaundryArt(kind: LaundryArtKind.basketTowels),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text('Our Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ServicesScreen()),
                  ),
                  child: const Row(
                    children: [
                      Text('See All', style: TextStyle(color: AppColors.primary)),
                      Icon(Icons.chevron_right, size: 16, color: AppColors.primary),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: shortcuts.map((s) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _openService(context, s.$2),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            ServiceImage(
                              icon: s.$2.icon,
                              color: s.$2.color,
                              height: 54,
                              width: 66,
                              borderRadius: 12,
                              artKind: s.$3,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.$1,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: AppColors.textDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            // Express card
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _openService(context, laundryServices[4]),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F2F1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const ServiceImage(
                        icon: Icons.local_shipping_outlined,
                        color: AppColors.primary,
                        height: 48,
                        width: 64,
                        borderRadius: 12,
                        artKind: LaundryArtKind.van,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Express Laundry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark)),
                          Row(
                            children: [
                              Icon(Icons.bolt, size: 14, color: Colors.orange),
                              SizedBox(width: 2),
                              Text('Within 2 Hours', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textGrey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text('Recent Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                  ),
                  child: const Row(
                    children: [
                      Text('See All', style: TextStyle(color: AppColors.primary)),
                      Icon(Icons.chevron_right, size: 16, color: AppColors.primary),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const TrackOrderScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: const Color(0xFFE6F2F1), borderRadius: BorderRadius.circular(12)),
                      child: const ServiceImage(
                        icon: Icons.checkroom,
                        color: AppColors.primary,
                        height: 52,
                        width: 52,
                        borderRadius: 12,
                        artKind: LaundryArtKind.shirt,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('#10248', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6F2F1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text('In Progress', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text('Mar 12, 2025 • 5:30 PM', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textGrey),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
