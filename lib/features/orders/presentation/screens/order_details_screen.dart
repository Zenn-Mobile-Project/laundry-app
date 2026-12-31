import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/laundry_illustration.dart';
import '../../../../core/widgets/service_image.dart';

/// Step 4 - Order Details (completed) + Download Invoice
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({
    super.key,
    this.orderId = '#LW24873',
    this.serviceName = 'Wash & Iron',
    this.pricePerUnit = 3.50,
    this.quantityKg = 4,
    this.promoDiscount = 1.50,
    this.pickupDate = 'Mar 12, 2029 • 10:00 AM',
    this.deliveryDate = 'Mar 12, 2029 • 2:00 PM',
  });

  final String orderId;
  final String serviceName;
  final double pricePerUnit;
  final double quantityKg;
  final double promoDiscount;
  final String pickupDate;
  final String deliveryDate;

  String _money(double v) => '\$${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final clothes = pricePerUnit * quantityKg;
    const delivery = 2.00;
    final totalPaid = clothes + delivery - promoDiscount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Order link copied (demo)')),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFF1E9E7A),
                child: Icon(Icons.check, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order $orderId', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.textDark)),
                    Text(deliveryDate, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F7EE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('Completed', style: TextStyle(color: Color(0xFF1E9E7A), fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ],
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
                const ServiceImage(icon: Icons.checkroom, color: Color(0xFF116B6B), height: 66, width: 66, borderRadius: 12, artKind: LaundryArtKind.shirt),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(serviceName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark)),
                      Text('${_money(pricePerUnit)} /kg', style: const TextStyle(color: AppColors.textDark, fontSize: 13)),
                      const Text('Clean and professionally ironed\nwith premium care.', style: TextStyle(color: AppColors.textGrey, fontSize: 12.5, height: 1.3)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text('Order Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 12),
          _summaryRow(Icons.checkroom_outlined, 'Clothes (${quantityKg.toInt()} kg)', _money(clothes)),
          _summaryRow(Icons.local_shipping_outlined, 'Delivery Fee', _money(delivery)),
          _summaryRow(Icons.percent, 'Promo Code', '-${_money(promoDiscount)}'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F2F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Expanded(child: Text('Total Paid', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark))),
                Text(_money(totalPaid), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textDark)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Pickup Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 10),
          _detailRow(Icons.location_on_outlined, '123 Main Street, Cairo'),
          _detailRow(Icons.calendar_month_outlined, pickupDate),
          const SizedBox(height: 16),
          const Text('Delivery Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 10),
          _detailRow(Icons.home_outlined, '123 Main Street, Cairo'),
          _detailRow(Icons.calendar_month_outlined, deliveryDate),
          const SizedBox(height: 26),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Invoice downloaded (demo)')),
              ),
              icon: const Icon(Icons.download_outlined, color: AppColors.primary),
              label: const Text('Download Invoice', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 15)),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                side: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textGrey, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textDark))),
          Text(value, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(color: AppColors.textDark, fontSize: 15)),
        ],
      ),
    );
  }
}
