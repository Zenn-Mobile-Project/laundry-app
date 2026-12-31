import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/map_placeholder.dart';
import '../../data/models/booking_data.dart';
import '../../../orders/presentation/screens/order_summary_screen.dart';

/// Step 3 - Delivery Address: map pin + building/floor fields
class DeliveryAddressScreen extends StatefulWidget {
  const DeliveryAddressScreen({super.key, required this.booking});

  final BookingData booking;

  @override
  State<DeliveryAddressScreen> createState() => _DeliveryAddressScreenState();
}

class _DeliveryAddressScreenState extends State<DeliveryAddressScreen> {
  late final TextEditingController _building;
  late final TextEditingController _instructions;
  late String _floor;
  late String _address;

  @override
  void initState() {
    super.initState();
    _building = TextEditingController(text: widget.booking.buildingNumber);
    _instructions = TextEditingController(text: widget.booking.deliveryInstructions);
    _floor = widget.booking.floorApartment;
    _address = widget.booking.pickupAddress;
  }

  @override
  void dispose() {
    _building.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _editAddress() async {
    final controller = TextEditingController(text: _address);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pickup Address'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'e.g. 123 Main Street, Cairo'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result.isNotEmpty) {
      setState(() => _address = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.send_outlined, color: AppColors.primary),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Opening maps for this address (demo)')),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          const MapPlaceholder(height: 300),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _editAddress,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.home_outlined, color: AppColors.primary),
                        SizedBox(width: 10),
                        Expanded(child: Text('Home Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark))),
                        Icon(Icons.chevron_right, color: AppColors.textGrey),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_address, style: const TextStyle(fontSize: 15, color: AppColors.textDark))),
                    TextButton(onPressed: _editAddress, child: const Text('Edit', style: TextStyle(color: AppColors.primary))),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Building Number', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _building,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Floor & Apartment', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _floor,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                            items: const ['1 - 1', '2 - 4', '4 - 12', '5 - 2', '7 - 3']
                                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                                .toList(),
                            onChanged: (v) => setState(() => _floor = v ?? _floor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _instructions,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Add Delivery Instructions (Optional)\ne.g. Ring the bell',
                    hintStyle: const TextStyle(color: AppColors.textGrey, height: 1.4),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
            text: 'Confirm Address',
            onPressed: () {
              widget.booking.pickupAddress = _address;
              widget.booking.buildingNumber = _building.text.trim();
              widget.booking.floorApartment = _floor;
              widget.booking.deliveryInstructions = _instructions.text.trim();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => OrderSummaryScreen(booking: widget.booking)),
              );
            },
          ),
        ),
      ),
    );
  }
}
