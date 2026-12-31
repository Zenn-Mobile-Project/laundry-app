import 'package:flutter/material.dart';

import 'laundry_illustration.dart';

/// Image area for a service, rendered as a flat vector illustration
/// (machine / folded stack / shirt / iron / van) matching the mockup photos.
class ServiceImage extends StatelessWidget {
  const ServiceImage({
    super.key,
    required this.icon,
    required this.color,
    this.height = 120,
    this.width,
    this.borderRadius = 16,
    this.artKind,
  });

  final IconData icon;
  final Color color;
  final double height;
  final double? width;
  final double borderRadius;
  final LaundryArtKind? artKind;

  LaundryArtKind get _resolvedKind {
    if (artKind != null) return artKind!;
    if (icon == Icons.local_laundry_service) return LaundryArtKind.washingMachine;
    if (icon == Icons.checkroom) return LaundryArtKind.shirt;
    if (icon == Icons.dry_cleaning) return LaundryArtKind.suit;
    if (icon == Icons.iron) return LaundryArtKind.iron;
    if (icon == Icons.bolt) return LaundryArtKind.van;
    return LaundryArtKind.foldedStack;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: width,
        child: LaundryArt(kind: _resolvedKind),
      ),
    );
  }
}
