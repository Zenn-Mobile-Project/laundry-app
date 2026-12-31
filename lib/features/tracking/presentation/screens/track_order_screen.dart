import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/laundry_illustration.dart';
import '../../../../core/widgets/map_placeholder.dart';
import '../../../../core/widgets/service_image.dart';

/// Step 4 - Track Your Order: live map + status timeline + driver card
class TrackOrderScreen extends StatelessWidget {
  const TrackOrderScreen({super.key, this.orderId = '#LW24873', this.trackingStep = 2});

  final String orderId;

  /// 0 Booked · 1 Picked Up · 2 Washing · 3 Ironing · 4 Delivering · 5 Done
  final int trackingStep;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Your Order', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: const [IconButton(onPressed: null, icon: Icon(Icons.local_shipping_outlined))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              Text('Order $orderId', style: const TextStyle(color: AppColors.textGrey, fontSize: 15)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F7EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 4, backgroundColor: Colors.green),
                    SizedBox(width: 6),
                    Text('Live', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('In Progress', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 4),
          const Text('Arriving Today, 2:15 PM - 2:45 PM', style: TextStyle(color: AppColors.textGrey)),
          const SizedBox(height: 22),
          _timeline(),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                const MapPlaceholder(height: 240, showVan: true),
                Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('2.5 km away', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
                          Text('≈ 12 min', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const ClipOval(
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: LaundryArt(kind: LaundryArtKind.avatarDriver),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ahmed Mohamed', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark, fontSize: 16)),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 15, color: Colors.amber),
                          const SizedBox(width: 4),
                          const Text('4.9', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark)),
                          Text('  (120 orders)', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFE6F2F1),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.call, size: 18, color: AppColors.primary),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Calling Ahmed Mohamed...')),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFE6F2F1),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.primary),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Chat with driver coming soon')),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                ServiceImage(
                  icon: Icons.local_laundry_service,
                  color: AppColors.primary,
                  height: 54,
                  width: 54,
                  borderRadius: 10,
                  artKind: LaundryArtKind.washingMachine,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Your clothes are being\ncleaned with care',
                    style: TextStyle(color: AppColors.textDark, fontSize: 15, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeline() {
    final step = trackingStep.clamp(0, 5);
    int stateFor(int i) => i < step ? 2 : (i == step ? 1 : 0);
    final steps = <(IconData, String, int)>[
      (Icons.check, 'Booked', stateFor(0)),
      (Icons.check, 'Picked\nUp', stateFor(1)),
      (Icons.local_laundry_service, 'Washing', stateFor(2)),
      (Icons.iron, 'Ironing', stateFor(3)),
      (Icons.local_shipping_outlined, 'Delivering', stateFor(4)),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          _step(steps[i].$1, steps[i].$2, steps[i].$3),
          if (i < steps.length - 1)
            Expanded(
              child: Container(
                height: 2.5,
                margin: const EdgeInsets.only(top: 21),
                color: steps[i].$3 == 2 ? AppColors.primary : Colors.grey.shade300,
              ),
            ),
        ],
      ],
    );
  }

  Widget _step(IconData icon, String label, int state) {
    // state: 2 done, 1 current, 0 upcoming
    return SizedBox(
      width: 58,
      child: Column(
        children: [
          CircleAvatar(
            radius: state == 1 ? 24 : 20,
            backgroundColor: state == 0 ? const Color(0xFFF0F0F0) : AppColors.primary,
            child: Icon(
              icon,
              size: state == 1 ? 24 : 18,
              color: state == 0 ? Colors.grey : Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: state == 0 ? AppColors.textGrey : AppColors.textDark,
              fontWeight: state == 1 ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
