import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/service_image.dart';
import '../../../booking/data/models/booking_data.dart';
import '../../../booking/presentation/screens/schedule_pickup_screen.dart';
import '../../data/models/service_model.dart';

/// Step 2 - Service Details, e.g. Wash & Iron $3.50/kg + Add to Order
class ServiceDetailsScreen extends StatefulWidget {
  const ServiceDetailsScreen({super.key, required this.service});

  final LaundryService service;

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  double _quantity = 1;

  String get _durationLabel {
    final d = widget.service.duration;
    if (d.endsWith('h')) {
      final hours = d.substring(0, d.length - 1);
      return hours == '1' ? '1 Hour' : '$hours Hours';
    }
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final qtyText = _quantity == _quantity.roundToDouble()
        ? '${_quantity.toInt()} ${service.unit}'
        : '${_quantity.toStringAsFixed(1)} ${service.unit}';

    return Scaffold(
      appBar: AppBar(title: const Text('Service Details', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ServiceImage(icon: service.icon, color: service.color, height: 230, borderRadius: 20, artKind: service.artKind),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  service.name,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${service.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  Text('/${service.unit}', style: const TextStyle(color: AppColors.textGrey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(service.details, style: const TextStyle(color: AppColors.textGrey, fontSize: 15, height: 1.4)),
          const SizedBox(height: 18),
          Row(
            children: [
              _chip(Icons.schedule, _durationLabel),
              const SizedBox(width: 10),
              _chip(Icons.shield_outlined, 'Premium Care'),
              const SizedBox(width: 10),
              _chip(Icons.checkroom, 'All Fabrics'),
            ],
          ),
          const SizedBox(height: 24),
          const Text("What's Included?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 12),
          ...service.includes.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.check, size: 13, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Text(item, style: const TextStyle(fontSize: 15, color: AppColors.textDark)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Text('Care Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              SizedBox(width: 6),
              Icon(Icons.info_outline, size: 18, color: AppColors.textGrey),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Please check pockets and remove personal items.',
            style: TextStyle(color: AppColors.textGrey, fontSize: 15, height: 1.4),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity -= service.unit == 'kg' ? 0.5 : 1)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text(qtyText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    IconButton(
                      onPressed: _quantity < 20
                          ? () => setState(() => _quantity += service.unit == 'kg' ? 0.5 : 1)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: PrimaryButton(
                  text: 'Add to Order',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SchedulePickupScreen(
                          booking: BookingData(service: service, quantity: _quantity),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6F6),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.textDark, size: 22),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark)),
            ],
          ),
        ),
      );
}
