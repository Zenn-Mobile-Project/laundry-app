import 'package:flutter/material.dart';

/// Stylised street-map placeholder (swap for google_maps_flutter in production).
class MapPlaceholder extends StatelessWidget {
  const MapPlaceholder({super.key, this.height = 220, this.showVan = false});

  final double height;
  final bool showVan;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: const BoxDecoration(color: Color(0xFFE9EFE7)),
      child: Stack(
        children: [
          // streets
          Positioned(left: 0, right: 0, top: height * 0.34, child: Container(height: 10, color: Colors.white)),
          Positioned(left: 0, right: 0, top: height * 0.68, child: Container(height: 8, color: Colors.white)),
          Positioned(top: 0, bottom: 0, left: 70, child: Container(width: 9, color: Colors.white)),
          Positioned(top: 0, bottom: 0, right: 90, child: Container(width: 9, color: Colors.white)),
          Positioned(left: 30, top: 24, child: Container(width: 90, height: 44, color: const Color(0xFFCFE3C8))),
          Positioned(right: 36, bottom: 26, child: Container(width: 70, height: 52, color: const Color(0xFFCFE3C8))),
          // route
          Positioned(
            left: 40,
            bottom: height * 0.28,
            child: Container(width: 150, height: 4, color: const Color(0xFF116B6B)),
          ),
          Positioned(
            left: 182,
            bottom: height * 0.28,
            child: Container(width: 4, height: 64, color: const Color(0xFF116B6B)),
          ),
          Positioned(
            left: 182,
            top: height * 0.34,
            child: Container(width: 120, height: 4, color: const Color(0xFF116B6B)),
          ),
          // current location dot
          const Positioned(
            left: 62,
            bottom: 44,
            child: CircleAvatar(radius: 9, backgroundColor: Color(0xFF3B82F6)),
          ),
          // destination pin
          const Positioned(
            right: 54,
            top: 36,
            child: Icon(Icons.location_on, color: Color(0xFF0E7C7B), size: 42),
          ),
          if (showVan)
            const Positioned(
              left: 96,
              bottom: 58,
              child: CircleAvatar(
                radius: 17,
                backgroundColor: Colors.white,
                child: Icon(Icons.local_shipping, color: Color(0xFF116B6B), size: 19),
              ),
            ),
          Positioned(
            top: 14,
            right: 14,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: Icon(Icons.my_location, size: 18, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}
