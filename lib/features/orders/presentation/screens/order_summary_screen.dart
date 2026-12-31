import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/service_image.dart';
import '../../../booking/data/models/booking_data.dart';
import '../../../payments/presentation/screens/payment_method_screen.dart';
import '../../../support/presentation/screens/help_support_screen.dart';

/// Step 3 - Order Summary + Confirm Order
class OrderSummaryScreen extends StatefulWidget {
  const OrderSummaryScreen({super.key, required this.booking});

  final BookingData booking;

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  double _discount = 0;
  bool _promoApplied = false;

  String _money(double v) => '\$${v.toStringAsFixed(2)}';

  Future<void> _addPromo() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Promo Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'Enter code (try WELCOME)'),
              textCapitalization: TextCapitalization.characters,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Apply')),
        ],
      ),
    );
    if (!mounted || code == null || code.isEmpty) return;
    if (code.toUpperCase() == 'WELCOME') {
      setState(() {
        _discount = 1.50;
        _promoApplied = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Promo applied: -\$1.50')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid promo code')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final service = booking.service;
    final total = booking.totalWithDiscount(_discount);
    final qtyText = booking.quantity == booking.quantity.roundToDouble()
        ? '${booking.quantity.toInt()} ${service.unit}'
        : '${booking.quantity} ${service.unit}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Summary', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.headset_mic_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                ServiceImage(icon: service.icon, color: service.color, height: 66, width: 66, borderRadius: 12, artKind: service.artKind),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark)),
                      const SizedBox(height: 2),
                      Text('Qty: $qtyText', style: const TextStyle(color: AppColors.primary, fontSize: 13)),
                      Text(service.details, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                    ],
                  ),
                ),
                Text(
                  '${_money(service.price)} /${service.unit}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _row(Icons.calendar_month_outlined, 'Pickup Date', DateFormat('EEE, MMM d, yyyy').format(booking.date)),
          _row(Icons.schedule_outlined, 'Pickup Time', _timeRange(booking.timeSlot)),
          _row(Icons.location_on_outlined, 'Pickup Address', booking.pickupAddress, chevron: true),
          const Divider(height: 32),
          _row(Icons.local_shipping_outlined, 'Delivery Fee', _money(booking.deliveryFee)),
          if (booking.expressPickup)
            _row(Icons.bolt_outlined, 'Express Pickup', _money(booking.expressFee)),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                const Icon(Icons.percent, color: AppColors.textGrey, size: 22),
                const SizedBox(width: 12),
                const Expanded(child: Text('Promo Code', style: TextStyle(color: AppColors.textDark))),
                if (_promoApplied)
                  Text('-${_money(_discount)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600))
                else
                  TextButton(onPressed: _addPromo, child: const Text('Add Code', style: TextStyle(color: AppColors.primary))),
              ],
            ),
          ),
          const Divider(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text('Estimated Total', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              ),
              Text(_money(total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F2F1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: AppColors.primary, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Your order will be confirmed and you'll receive updates.",
                    style: TextStyle(color: AppColors.textDark, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: PrimaryButton(
            text: 'Confirm Order',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PaymentMethodScreen(booking: booking, total: total, discount: _discount),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Mockup shows a 2-hour window, e.g. "1:00 PM – 3:00 PM".
  String _timeRange(String slot) {
    final start = DateFormat('h:mm a').parse(slot);
    final end = start.add(const Duration(hours: 2));
    return '$slot – ${DateFormat('h:mm a').format(end)}';
  }

  Widget _row(IconData icon, String label, String value, {bool chevron = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textGrey, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textDark))),
          Text(value, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w500)),
          if (chevron) const Icon(Icons.chevron_right, color: AppColors.textGrey, size: 18),
        ],
      ),
    );
  }
}
