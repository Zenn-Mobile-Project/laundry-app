import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Flat vector illustrations standing in for the mockup photos
/// (folded towels in a basket, washing machine, shirts, iron, van...).
enum LaundryArtKind {
  washingMachine,
  foldedStack,
  basketTowels,
  shirt,
  suit,
  iron,
  van,
  shirtsHanging,
  avatarUser,
  avatarDriver,
}

class LaundryArt extends StatelessWidget {
  const LaundryArt({super.key, required this.kind, this.width, this.height});

  final LaundryArtKind kind;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _LaundryArtPainter(kind)),
    );
  }
}

class _LaundryArtPainter extends CustomPainter {
  _LaundryArtPainter(this.kind);

  final LaundryArtKind kind;

  // palette sampled from the mockup photos
  static const _denim = Color(0xFF5B84AE);
  static const _denimDark = Color(0xFF3E648C);
  static const _slate = Color(0xFF33404A);
  static const _stripe = Color(0xFFC7D5E0);
  static const _tealTowel = Color(0xFF2A9D8F);
  static const _basket = Color(0xFFD9B380);
  static const _basketDark = Color(0xFFB98F5F);
  static const _shirtBlue = Color(0xFF6FA8C9);
  static const _suitDark = Color(0xFF263238);
  static const _ironBlue = Color(0xFF7FB3C8);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // background
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF3F7F7), Color(0xFFDCE8E6)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    switch (kind) {
      case LaundryArtKind.washingMachine:
        _machine(canvas, w, h, 0.24, 0.10, 0.52, 0.82);
      case LaundryArtKind.foldedStack:
        _foldedStack(canvas, w, h, 0.5);
      case LaundryArtKind.basketTowels:
        _basketScene(canvas, w, h);
      case LaundryArtKind.shirt:
        _shirt(canvas, w, h, _shirtBlue, 0.5, 0.52, 0.34);
      case LaundryArtKind.suit:
        _suit(canvas, w, h);
      case LaundryArtKind.iron:
        _iron(canvas, w, h);
      case LaundryArtKind.van:
        _van(canvas, w, h);
      case LaundryArtKind.shirtsHanging:
        _hangingShirts(canvas, w, h);
      case LaundryArtKind.avatarUser:
        _avatar(canvas, w, h, skin: const Color(0xFFC98A5A), cap: false);
      case LaundryArtKind.avatarDriver:
        _avatar(canvas, w, h, skin: const Color(0xFF8D5A33), cap: true);
    }
  }

  Paint _fill(Color c) => Paint()..color = c;

  void _rr(Canvas c, Rect rect, double r, Color color) {
    c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)), _fill(color));
  }

  void _machine(Canvas c, double w, double h, double x, double y, double fw, double fh) {
    final body = Rect.fromLTWH(x * w, y * h, fw * w, fh * h);
    _rr(c, body, w * 0.04, Colors.white);
    c.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(w * 0.04)),
      Paint()
        ..color = const Color(0xFFB9C4C9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, w * 0.008),
    );
    // top panel
    _rr(c, Rect.fromLTWH(body.left + w * 0.05, body.top + h * 0.04, w * 0.16, h * 0.07), 4, const Color(0xFFD7DEE2));
    c.drawCircle(Offset(body.left + fw * w * 0.82, body.top + h * 0.075), w * 0.028, _fill(const Color(0xFF8FA3AD)));
    // door
    final doorC = Offset(body.center.dx, body.top + fh * h * 0.62);
    c.drawCircle(doorC, w * fw * 0.34, _fill(const Color(0xFFB9C4C9)));
    c.drawCircle(doorC, w * fw * 0.27, _fill(const Color(0xFF37474F)));
    final hl = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.02;
    c.drawArc(Rect.fromCircle(center: doorC, radius: w * fw * 0.20), -2.4, 1.1, false, hl);
    // feet + shadow
    c.drawOval(Rect.fromCenter(center: Offset(body.center.dx, body.bottom + h * 0.02), width: fw * w * 0.9, height: h * 0.045),
        _fill(Colors.black.withOpacity(0.08)));
  }

  void _foldedRect(Canvas c, double w, double cx, double topY, double widthF, double heightF, Color color, {bool stripes = false}) {
    final rect = Rect.fromCenter(center: Offset(cx * w, topY), width: widthF * w, height: heightF);
    _rr(c, rect, heightF * 0.45, color);
    if (stripes) {
      final line = Paint()
        ..color = const Color(0xFF8FA8BC)
        ..strokeWidth = 1.6;
      for (var i = 1; i <= 3; i++) {
        final yy = rect.top + rect.height * i / 4;
        c.drawLine(Offset(rect.left + 8, yy), Offset(rect.right - 8, yy), line);
      }
    }
    // fold crease on the right
    final crease = Paint()
      ..color = Colors.black.withOpacity(0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    c.drawArc(Rect.fromLTWH(rect.right - rect.width * 0.22, rect.top + 3, rect.width * 0.16, rect.height - 6), -1.2, 2.4, false, crease);
  }

  void _foldedStack(Canvas c, double w, double h, double cx) {
    final base = h * 0.86;
    final unit = h * 0.17;
    _foldedRect(c, w, cx, base - unit * 0.5, 0.60, unit, _slate);
    _foldedRect(c, w, cx, base - unit * 1.5, 0.63, unit, _stripe, stripes: true);
    _foldedRect(c, w, cx, base - unit * 2.5, 0.56, unit, const Color(0xFFE9EEF1));
    _foldedRect(c, w, cx, base - unit * 3.5, 0.52, unit, _denim);
    // surface shadow
    c.drawOval(Rect.fromCenter(center: Offset(cx * w, base + h * 0.03), width: w * 0.7, height: h * 0.05),
        _fill(Colors.black.withOpacity(0.08)));
  }

  void _basketScene(Canvas c, double w, double h) {
    // washing machine silhouette, back right
    _machine(c, w, h, 0.58, 0.06, 0.46, 0.74);
    // plant leaves, back left
    final leaf = _fill(const Color(0xFF5B9E6F));
    for (final (dx, dy, rot) in [(0.10, 0.30, -0.7), (0.16, 0.24, -0.2), (0.05, 0.38, -1.1), (0.20, 0.34, 0.3)]) {
      c.save();
      c.translate(dx * w, dy * h);
      c.rotate(rot);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: w * 0.07, height: h * 0.16), leaf);
      c.restore();
    }
    // towels stack
    _foldedRect(c, w, 0.40, h * 0.34, 0.46, h * 0.13, _denimDark);
    _foldedRect(c, w, 0.40, h * 0.47, 0.50, h * 0.13, _tealTowel);
    _foldedRect(c, w, 0.40, h * 0.60, 0.54, h * 0.13, Colors.white);
    // basket
    final basket = Path()
      ..moveTo(w * 0.10, h * 0.66)
      ..lineTo(w * 0.70, h * 0.66)
      ..lineTo(w * 0.64, h * 0.94)
      ..quadraticBezierTo(w * 0.40, h * 1.0, w * 0.16, h * 0.94)
      ..close();
    c.drawPath(basket, _fill(_basket));
    final weave = Paint()
      ..color = _basketDark
      ..strokeWidth = math.max(1.2, h * 0.012);
    for (var i = 1; i <= 3; i++) {
      final yy = h * (0.66 + i * 0.085);
      c.drawLine(Offset(w * 0.13, yy), Offset(w * 0.67, yy), weave);
    }
    for (var i = 0; i < 7; i++) {
      final xx = w * (0.18 + i * 0.075);
      c.drawLine(Offset(xx, h * 0.68), Offset(xx - w * 0.015, h * 0.92), weave);
    }
    _rr(c, Rect.fromLTWH(w * 0.08, h * 0.62, w * 0.64, h * 0.07), h * 0.03, _basketDark);
  }

  void _shirt(Canvas c, double w, double h, Color color, double cx, double topF, double widthF) {
    final top = topF * h;
    final sw = widthF * w;
    final body = Path()
      ..moveTo(cx * w - sw * 0.22, top)
      ..lineTo(cx * w - sw * 0.5, top + h * 0.10) // left sleeve out
      ..lineTo(cx * w - sw * 0.34, top + h * 0.24)
      ..lineTo(cx * w - sw * 0.30, top + h * 0.20)
      ..lineTo(cx * w - sw * 0.30, top + h * 0.52)
      ..lineTo(cx * w + sw * 0.30, top + h * 0.52)
      ..lineTo(cx * w + sw * 0.30, top + h * 0.20)
      ..lineTo(cx * w + sw * 0.34, top + h * 0.24)
      ..lineTo(cx * w + sw * 0.5, top + h * 0.10)
      ..lineTo(cx * w + sw * 0.22, top)
      ..quadraticBezierTo(cx * w, top + h * 0.09, cx * w - sw * 0.22, top)
      ..close();
    c.drawPath(body, _fill(color));
    // hanger hook + bar
    final hook = Paint()
      ..color = const Color(0xFF78909C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, w * 0.012)
      ..strokeCap = StrokeCap.round;
    final hp = Path()
      ..moveTo(cx * w, top - h * 0.02)
      ..lineTo(cx * w, top - h * 0.10);
    hp.arcTo(Rect.fromCenter(center: Offset(cx * w + w * 0.02, top - h * 0.11), width: w * 0.07, height: h * 0.07), math.pi, -math.pi * 1.3, false);
    c.drawPath(hp, hook);
    c.drawLine(Offset(cx * w - sw * 0.34, top + h * 0.06), Offset(cx * w + sw * 0.34, top + h * 0.06), hook);
  }

  void _suit(Canvas c, double w, double h) {
    final body = Rect.fromLTWH(w * 0.26, h * 0.18, w * 0.48, h * 0.72);
    _rr(c, body, w * 0.03, _suitDark);
    // white shirt V
    final shirt = Path()
      ..moveTo(w * 0.42, h * 0.18)
      ..lineTo(w * 0.58, h * 0.18)
      ..lineTo(w * 0.5, h * 0.52)
      ..close();
    c.drawPath(shirt, _fill(Colors.white));
    // lapels
    final lapel = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    c.drawLine(Offset(w * 0.42, h * 0.18), Offset(w * 0.5, h * 0.52), lapel);
    c.drawLine(Offset(w * 0.58, h * 0.18), Offset(w * 0.5, h * 0.52), lapel);
    c.drawCircle(Offset(w * 0.5, h * 0.62), w * 0.02, _fill(Colors.white70));
  }

  void _iron(Canvas c, double w, double h) {
    // handle
    final handle = Paint()
      ..color = _denimDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.045
      ..strokeCap = StrokeCap.round;
    c.drawArc(Rect.fromLTWH(w * 0.24, h * 0.22, w * 0.44, h * 0.30), math.pi, math.pi, false, handle);
    // body
    final body = Path()
      ..moveTo(w * 0.14, h * 0.66)
      ..lineTo(w * 0.20, h * 0.44)
      ..quadraticBezierTo(w * 0.30, h * 0.34, w * 0.52, h * 0.36)
      ..lineTo(w * 0.86, h * 0.58)
      ..quadraticBezierTo(w * 0.90, h * 0.66, w * 0.82, h * 0.66)
      ..close();
    c.drawPath(body, _fill(_ironBlue));
    _rr(c, Rect.fromLTWH(w * 0.12, h * 0.66, w * 0.72, h * 0.07), h * 0.03, const Color(0xFF90A4AE));
    // steam dots
    final steam = _fill(const Color(0xFFB0C4DE));
    c.drawCircle(Offset(w * 0.82, h * 0.34), w * 0.022, steam);
    c.drawCircle(Offset(w * 0.88, h * 0.26), w * 0.018, steam);
    c.drawCircle(Offset(w * 0.76, h * 0.24), w * 0.015, steam);
  }

  void _van(Canvas c, double w, double h) {
    // cargo box
    _rr(c, Rect.fromLTWH(w * 0.06, h * 0.28, w * 0.52, h * 0.46), w * 0.03, Colors.white);
    // cab
    final cab = Path()
      ..moveTo(w * 0.58, h * 0.74)
      ..lineTo(w * 0.58, h * 0.34)
      ..lineTo(w * 0.74, h * 0.34)
      ..lineTo(w * 0.90, h * 0.54)
      ..lineTo(w * 0.90, h * 0.74)
      ..close();
    c.drawPath(cab, _fill(Colors.white));
    // windows
    c.drawPath(
      Path()
        ..moveTo(w * 0.62, h * 0.38)
        ..lineTo(w * 0.72, h * 0.38)
        ..lineTo(w * 0.82, h * 0.52)
        ..lineTo(w * 0.62, h * 0.52)
        ..close(),
      _fill(const Color(0xFFBFE3EA)),
    );
    // stripe + outlines
    _rr(c, Rect.fromLTWH(w * 0.06, h * 0.56, w * 0.52, h * 0.07), 2, const Color(0xFF116B6B));
    final outline = Paint()
      ..color = const Color(0xFF78909C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.06, h * 0.28, w * 0.52, h * 0.46), Radius.circular(w * 0.03)), outline);
    // wheels
    for (final cx in [0.28, 0.74]) {
      c.drawCircle(Offset(w * cx, h * 0.76), w * 0.075, _fill(const Color(0xFF263238)));
      c.drawCircle(Offset(w * cx, h * 0.76), w * 0.032, _fill(Colors.white));
    }
    c.drawOval(Rect.fromCenter(center: Offset(w * 0.48, h * 0.90), width: w * 0.85, height: h * 0.06),
        _fill(Colors.black.withOpacity(0.08)));
  }

  void _hangingShirts(Canvas c, double w, double h) {
    // rail
    final rail = Paint()
      ..color = const Color(0xFF90A4AE)
      ..strokeWidth = math.max(1.6, h * 0.014);
    c.drawLine(Offset(w * 0.06, h * 0.16), Offset(w * 0.94, h * 0.16), rail);
    _shirt(c, w, h, const Color(0xFFA9C6DE), 0.28, 0.20, 0.34);
    _shirt(c, w, h, _shirtBlue, 0.52, 0.18, 0.38);
    _shirt(c, w, h, _denim, 0.76, 0.20, 0.34);
  }

  void _avatar(Canvas c, double w, double h, {required Color skin, required bool cap}) {
    // shoulders / shirt
    final shirt = Path()
      ..moveTo(w * 0.16, h)
      ..quadraticBezierTo(w * 0.20, h * 0.72, w * 0.42, h * 0.68)
      ..lineTo(w * 0.58, h * 0.68)
      ..quadraticBezierTo(w * 0.80, h * 0.72, w * 0.84, h)
      ..close();
    c.drawPath(shirt, _fill(const Color(0xFF116B6B)));
    // neck
    _rr(c, Rect.fromLTWH(w * 0.44, h * 0.54, w * 0.12, h * 0.16), 4, skin);
    // head
    c.drawCircle(Offset(w * 0.5, h * 0.40), w * 0.21, _fill(skin));
    if (cap) {
      // teal cap
      c.drawArc(Rect.fromCenter(center: Offset(w * 0.5, h * 0.34), width: w * 0.46, height: h * 0.34), math.pi, math.pi, true,
          _fill(const Color(0xFF0E7C7B)));
      c.drawOval(Rect.fromCenter(center: Offset(w * 0.62, h * 0.34), width: w * 0.30, height: h * 0.07),
          _fill(const Color(0xFF0B4F4F)));
    } else {
      // hair
      c.drawArc(Rect.fromCenter(center: Offset(w * 0.5, h * 0.33), width: w * 0.44, height: h * 0.36), math.pi * 1.02, math.pi * 0.96, true,
          _fill(const Color(0xFF2B211C)));
    }
    // eyes + smile
    final dark = _fill(const Color(0xFF263238));
    c.drawCircle(Offset(w * 0.43, h * 0.42), w * 0.016, dark);
    c.drawCircle(Offset(w * 0.57, h * 0.42), w * 0.016, dark);
    final smile = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, w * 0.012)
      ..strokeCap = StrokeCap.round;
    c.drawArc(Rect.fromCenter(center: Offset(w * 0.5, h * 0.47), width: w * 0.20, height: h * 0.16), 0.25, math.pi - 0.5, false, smile);
  }

  @override
  bool shouldRepaint(covariant _LaundryArtPainter old) => old.kind != kind;
}
