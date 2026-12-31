import 'package:intl/intl.dart';

import '../../../services/data/models/service_model.dart';

class LaundryOrder {
  const LaundryOrder({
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
  factory LaundryOrder.fromApi(Map<String, dynamic> json) {
    final serviceName = json['serviceName'] as String? ?? '';
    final matches =
        laundryServices.where((s) => s.name == serviceName).toList();
    final service = matches.isNotEmpty ? matches.first : laundryServices[1];
    final pickup = DateTime.tryParse(json['pickupDate'] as String? ?? '');
    return LaundryOrder(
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
}

final sampleOrders = [
  LaundryOrder(
      id: '#LW24873',
      status: 'Delivered',
      dateTime: 'Mar 12, 2029 • 2:00 PM',
      amount: 15.50,
      service: laundryServices[0],
      trackingStep: 5),
  LaundryOrder(
      id: '#LW24872',
      status: 'In Progress',
      dateTime: 'Mar 10, 2029 • 11:00 AM',
      amount: 12.00,
      service: laundryServices[1],
      trackingStep: 2),
  LaundryOrder(
      id: '#LW24871',
      status: 'Completed',
      dateTime: 'Mar 7, 2029 • 1:30 PM',
      amount: 18.75,
      service: laundryServices[0],
      trackingStep: 5),
];
