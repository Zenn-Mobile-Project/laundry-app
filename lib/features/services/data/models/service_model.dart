import 'package:flutter/material.dart';

import '../../../../core/widgets/laundry_illustration.dart';

/// A laundry service as shown in the Step/*.jpg mockups (step2).
class LaundryService {
  const LaundryService({
    required this.name,
    required this.subtitle,
    required this.price,
    required this.unit,
    required this.duration,
    required this.icon,
    required this.color,
    required this.details,
    required this.includes,
    required this.artKind,
  });

  final String name;
  final String subtitle;
  final double price;
  final String unit; // 'kg' or 'pc'
  final String duration;
  final IconData icon;
  final Color color;
  final String details;
  final List<String> includes;
  final LaundryArtKind artKind;

  String get priceLabel => '\$${price.toStringAsFixed(2)} /$unit';

  /// Build from an API service object (loundry-api `GET /services`).
  /// Icon/artwork are derived from the service name (backend stores catalogue data only).
  factory LaundryService.fromApi(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? 'Laundry Service';
    return LaundryService(
      name: name,
      subtitle: json['subtitle'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? 'kg',
      duration: json['duration'] as String? ?? '',
      icon: _iconForName(name),
      color: _colorForName(name),
      artKind: _artForName(name),
      details: json['details'] as String? ?? '',
      includes: ((json['includes'] as List?) ?? const [])
          .whereType<String>()
          .toList(),
    );
  }

  static IconData _iconForName(String name) {
    switch (name) {
      case 'Wash & Iron':
        return Icons.checkroom;
      case 'Dry Cleaning':
        return Icons.dry_cleaning;
      case 'Ironing Only':
        return Icons.iron;
      case 'Express Laundry':
        return Icons.bolt;
      default:
        return Icons.local_laundry_service;
    }
  }

  static LaundryArtKind _artForName(String name) {
    switch (name) {
      case 'Wash & Iron':
        return LaundryArtKind.shirtsHanging;
      case 'Dry Cleaning':
        return LaundryArtKind.suit;
      case 'Ironing Only':
        return LaundryArtKind.iron;
      default:
        return LaundryArtKind.foldedStack;
    }
  }

  static Color _colorForName(String name) {
    switch (name) {
      case 'Wash & Fold':
        return const Color(0xFF7FB3C8);
      case 'Dry Cleaning':
        return const Color(0xFF5B84AE);
      case 'Ironing Only':
        return const Color(0xFF9DB8C6);
      case 'Express Laundry':
        return const Color(0xFF0E7C7B);
      default:
        return const Color(0xFF116B6B);
    }
  }
}

const List<LaundryService> laundryServices = [
  LaundryService(
    name: 'Wash & Fold',
    subtitle: 'Clean • Fresh • Folded',
    price: 2.50,
    unit: 'kg',
    duration: '24h',
    icon: Icons.local_laundry_service,
    color: Color(0xFF7FB3C8),
    artKind: LaundryArtKind.foldedStack,
    details: 'Washed, dried and neatly folded clothes, ready to wear.',
    includes: ['Washing', 'Drying', 'Folding', 'Fresh Fragrance'],
  ),
  LaundryService(
    name: 'Wash & Iron',
    subtitle: 'Clean & Ironed',
    price: 3.50,
    unit: 'kg',
    duration: '24h',
    icon: Icons.checkroom,
    color: Color(0xFF116B6B),
    artKind: LaundryArtKind.shirtsHanging,
    details: 'Clean and professionally ironed with premium care.',
    includes: ['Washing', 'Ironing', 'Fresh Fragrance'],
  ),
  LaundryService(
    name: 'Dry Cleaning',
    subtitle: 'For delicate fabrics',
    price: 6.00,
    unit: 'pc',
    duration: '48h',
    icon: Icons.dry_cleaning,
    color: Color(0xFF5B7DB1),
    artKind: LaundryArtKind.suit,
    details: 'Gentle specialist cleaning for delicate fabrics and garments.',
    includes: ['Pre-treatment', 'Dry Cleaning', 'Finishing', 'Garment Bag'],
  ),
  LaundryService(
    name: 'Ironing Only',
    subtitle: 'Perfectly Pressed',
    price: 2.00,
    unit: 'pc',
    duration: '24h',
    icon: Icons.iron,
    color: Color(0xFF9DB8C6),
    artKind: LaundryArtKind.iron,
    details: 'Professional pressing for a crisp, perfectly pressed finish.',
    includes: ['Ironing', 'Steam Finish', 'Hanging / Folding'],
  ),
  LaundryService(
    name: 'Express Laundry',
    subtitle: 'Super Fast Service',
    price: 4.00,
    unit: 'kg',
    duration: '2h',
    icon: Icons.bolt,
    color: Color(0xFF0E7C7B),
    artKind: LaundryArtKind.foldedStack,
    details: 'Our fastest service — washed and ready within 2 hours.',
    includes: ['Washing', 'Drying', 'Folding', 'Priority Handling'],
  ),
];
