import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../orders/data/repositories/orders_repository.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/service_image.dart';
import '../../../main/presentation/screens/main_shell.dart';
import '../../../support/presentation/screens/help_support_screen.dart';
import '../../../booking/data/models/booking_data.dart';

/// Step 4 - Payment Method: Cash on Delivery / Card / Mobile Wallet
class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({
    super.key,
    required this.booking,
    required this.total,
    this.discount = 0,
  });

  final BookingData booking;
  final double total;
  final double discount;

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  int _selected = 0;
  String? _cardLast4;

  List<(IconData, String)> get _methods => [
        (Icons.money_outlined, 'Cash on Delivery'),
        (Icons.credit_card, 'Credit / Debit Card'),
        (Icons.phone_android, 'Mobile Wallet'),
        _cardLast4 == null
            ? (Icons.add_card, 'Add New Card')
            : (Icons.credit_card, 'Card •••• $_cardLast4'),
      ];

  Future<void> _addCard() async {
    final number = TextEditingController();
    final expiry = TextEditingController();
    final cvc = TextEditingController();
    String? error;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          void save() {
            final digits = number.text.replaceAll(RegExp(r'\D'), '');
            final exp = expiry.text;
            final expMatch = RegExp(r'^(\d{2})\/(\d{2})$').firstMatch(exp);
            final month = expMatch != null ? int.parse(expMatch.group(1)!) : 0;
            final year = expMatch != null ? int.parse(expMatch.group(2)!) : 0;
            final nowYear = DateTime.now().year % 100;
            String? err;
            if (digits.length != 16) {
              err = 'Enter the 16-digit card number';
            } else if (month < 1 || month > 12 || year < nowYear) {
              err = 'Enter a valid future expiry (MM/YY)';
            } else if (cvc.text.replaceAll(RegExp(r'\D'), '').length < 3) {
              err = 'Enter the 3-digit CVC';
            }
            if (err != null) {
              setDialogState(() => error = err);
              return;
            }
            setState(() {
              _cardLast4 = digits.substring(digits.length - 4);
              _selected = 3;
            });
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Card added •••• $_cardLast4')),
            );
          }

          return AlertDialog(
            title: const Text('Add New Card'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: number,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Card Number', hintText: '1234 5678 9012 3456'),
                  onChanged: (v) {
                    final d = v.replaceAll(RegExp(r'\D'), '');
                    final grouped = StringBuffer();
                    for (var i = 0; i < d.length && i < 16; i++) {
                      if (i > 0 && i % 4 == 0) grouped.write(' ');
                      grouped.write(d[i]);
                    }
                    number.value = TextEditingValue(
                      text: grouped.toString(),
                      selection: TextSelection.collapsed(offset: grouped.length),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: expiry,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Expiry', hintText: 'MM/YY'),
                        onChanged: (v) {
                          final d = v.replaceAll(RegExp(r'\D'), '');
                          var text = d;
                          if (d.length > 2) text = '${d.substring(0, 2)}/${d.substring(2, 4)}';
                          expiry.value = TextEditingValue(
                            text: text,
                            selection: TextSelection.collapsed(offset: text.length),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: cvc,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'CVC', hintText: '123'),
                      ),
                    ),
                  ],
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!, style: const TextStyle(color: Colors.red)),
                ],
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              TextButton(onPressed: save, child: const Text('Add Card')),
            ],
          );
        },
      ),
    );
    number.dispose();
    expiry.dispose();
    cvc.dispose();
  }

  bool _paying = false;

  Future<void> _pay() async {
    setState(() => _paying = true);
    String? orderCode;
    try {
      final order = await OrdersRepository.instance.createOrder(
        booking: widget.booking,
        paymentMethod: _methods[_selected].$2,
        promoCode: widget.discount > 0 ? 'WELCOME' : null,
      );
      orderCode = order['code'] as String?;
    } catch (_) {
      // Server unreachable: fall back to local demo confirmation.
      orderCode = null;
    }
    if (!mounted) return;
    setState(() => _paying = false);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.check, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 16),
            const Text(
              'Order Confirmed!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 8),
            Text(
              orderCode != null
                  ? 'Order #$orderCode confirmed.\nTrack your order live.'
                  : 'Your laundry pickup is booked.\nTrack your order live.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textGrey, height: 1.4),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Track Your Order',
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(this.context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 2)),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold)),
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Order Total', style: TextStyle(color: AppColors.textGrey, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(
                        '\$${widget.total.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                    ],
                  ),
                ),
                ServiceImage(
                  icon: widget.booking.service.icon,
                  color: widget.booking.service.color,
                  height: 74,
                  width: 110,
                  borderRadius: 12,
                  artKind: widget.booking.service.artKind,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text('Choose Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 14),
          ...List.generate(_methods.length, (i) {
            final (icon, label) = _methods[i];
            final selected = i == _selected;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  if (i == 3 && _cardLast4 == null) {
                    _addCard();
                  } else {
                    setState(() => _selected = i);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: selected ? AppColors.primary : Colors.grey.shade300, width: selected ? 1.6 : 1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: selected ? AppColors.primary : Colors.transparent,
                        child: selected
                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                            : const Icon(Icons.circle_outlined, size: 18, color: AppColors.textGrey),
                      ),
                      const SizedBox(width: 12),
                      Icon(icon, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(label, style: const TextStyle(fontSize: 15, color: AppColors.textDark))),
                      if (i == 1) ...[
                        const Text('VISA', style: TextStyle(color: Color(0xFF1A1F71), fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            CircleAvatar(radius: 8, backgroundColor: Colors.red.withOpacity(0.85)),
                            Transform.translate(
                              offset: const Offset(-4, 0),
                              child: CircleAvatar(radius: 8, backgroundColor: Colors.orange.withOpacity(0.85)),
                            ),
                          ],
                        ),
                      ],
                      if (i == 2) ...[
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.apple, size: 17, color: Colors.black),
                            Text(' Pay', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0E7C7B),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('mada', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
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
                Expanded(child: Text('Your payment is secure\nand encrypted', style: TextStyle(color: AppColors.textDark, height: 1.35))),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: PrimaryButton(
            text: _paying ? 'Processing...' : 'Pay & Confirm',
            onPressed: _paying ? null : _pay,
          ),
        ),
      ),
    );
  }
}
