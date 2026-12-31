import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/auth_session.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/service_image.dart';
import '../../../services/data/models/service_model.dart';
import '../../../services/presentation/screens/services_screen.dart';
import '../../../tracking/presentation/screens/track_order_screen.dart';
import 'order_details_screen.dart';

class _Order {
  const _Order({
    required this.id,
    required this.status,
    required this.dateTime,
    required this.amount,
    required this.service,
    this.trackingStep = 2,
  });

  final String id;
  final String status; // Delivered | In Progress | Completed | Cancelled
  final String dateTime;
  final double amount;
  final LaundryService service;
  final int trackingStep;
}

final _mockOrders = [
  _Order(id: '#LW24873', status: 'Delivered', dateTime: 'Mar 12, 2029 • 2:00 PM', amount: 15.50, service: laundryServices[0], trackingStep: 5),
  _Order(id: '#LW24872', status: 'In Progress', dateTime: 'Mar 10, 2029 • 11:00 AM', amount: 12.00, service: laundryServices[1], trackingStep: 2),
  _Order(id: '#LW24871', status: 'Completed', dateTime: 'Mar 7, 2029 • 1:30 PM', amount: 18.75, service: laundryServices[0], trackingStep: 5),
];

/// Step 5 - Order History: All / Active / Completed / Cancelled tabs
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  int _tab = 0;
  List<_Order> _orders = _mockOrders;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    if (!AuthSession.isLoggedIn) return;
    try {
      final fetched = await ApiClient.instance.fetchOrders();
      if (!mounted || fetched.isEmpty) return;
      setState(() => _orders = fetched.map(_fromApi).toList());
    } catch (_) {
      // Offline / logged out: keep the bundled sample orders.
    }
  }

  static _Order _fromApi(Map<String, dynamic> json) {
    final serviceName = json['serviceName'] as String? ?? '';
    final matches =
        laundryServices.where((s) => s.name == serviceName).toList();
    final service = matches.isNotEmpty ? matches.first : laundryServices[1];
    final pickup = DateTime.tryParse(json['pickupDate'] as String? ?? '');
    return _Order(
      id: '#${json['code'] ?? json['id'] ?? ''}',
      status: json['status'] as String? ?? 'In Progress',
      dateTime: pickup != null
          ? DateFormat('MMM d, yyyy • h:mm a').format(pickup)
          : '',
      amount: (json['total'] as num?)?.toDouble() ?? 0,
      service: service,
      trackingStep: (json['trackingStep'] as num?)?.toInt() ?? 2,
    );
  }
  static const _tabs = ['All', 'Active', 'Completed', 'Cancelled'];

  List<_Order> get _filtered {
    switch (_tab) {
      case 1:
        return _orders.where((o) => o.status == 'In Progress').toList();
      case 2:
        return _orders.where((o) => o.status == 'Completed' || o.status == 'Delivered').toList();
      case 3:
        return _orders.where((o) => o.status == 'Cancelled').toList();
      default:
        return _orders;
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = _filtered;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Filters coming soon')),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final selected = i == _tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: Text(_tabs[i]),
                    selected: selected,
                    onSelected: (_) => setState(() => _tab = i),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textDark,
                      fontSize: 13,
                    ),
                    backgroundColor: Colors.white,
                    side: BorderSide(color: selected ? AppColors.primary : Colors.grey.shade300),
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 56, color: AppColors.textGrey),
                        SizedBox(height: 12),
                        Text('No orders here yet', style: TextStyle(color: AppColors.textGrey, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: orders.map(_orderCard).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _orderCard(_Order order) {
    final isActive = order.status == 'In Progress';
    final buttonLabel = isActive
        ? 'Track Order'
        : order.status == 'Completed'
            ? 'Reorder'
            : 'View Details';
    final pillColor = isActive ? const Color(0xFFE3EEFD) : const Color(0xFFE6F7EE);
    final pillTextColor = isActive ? const Color(0xFF2563A8) : const Color(0xFF1E9E7A);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ServiceImage(icon: order.service.icon, color: order.service.color, height: 86, width: 72, borderRadius: 12, artKind: order.service.artKind),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: pillColor, borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(isActive ? Icons.schedule : Icons.check_circle, size: 13, color: pillTextColor),
                          const SizedBox(width: 4),
                          Text(order.status, style: TextStyle(color: pillTextColor, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(order.id, style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(order.dateTime, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  '\$${order.amount.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.textDark),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () => _openOrder(order),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      side: BorderSide(color: Colors.grey.shade300),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    ),
                    child: Text(buttonLabel, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openOrder(_Order order) {
    if (order.status == 'In Progress') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TrackOrderScreen(orderId: order.id, trackingStep: order.trackingStep),
        ),
      );
    } else if (order.status == 'Completed') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ServicesScreen()),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: order.id)),
      );
    }
  }
}
