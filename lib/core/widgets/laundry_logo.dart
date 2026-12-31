import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The "Laundry On Demand" hanger logo from the mockups (step1):
/// teal outline hanger with a curled hook and a swoosh at the right end.
class LaundryLogo extends StatelessWidget {
  const LaundryLogo({super.key, this.size = 90, this.color = AppColors.primary});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.8,
      child: CustomPaint(painter: _HangerPainter(color)),
    );
  }
}

class _HangerPainter extends CustomPainter {
  _HangerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    double x(double v) => v * w / 100;
    double y(double v) => v * h / 80;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final apex = Offset(x(50), y(32));
    final leftEnd = Offset(x(13), y(63));
    final rightEnd = Offset(x(87), y(63));

    final path = Path()
      // left diagonal up to apex, then hook stem + curl
      ..moveTo(leftEnd.dx, leftEnd.dy)
      ..lineTo(apex.dx, apex.dy)
      ..lineTo(x(50), y(17));
    // hook curl: arc around (59, 15) starting at its leftmost point
    path.arcTo(
      Rect.fromCenter(center: Offset(x(59), y(15)), width: x(18), height: y(18)),
      math.pi,
      -math.pi * 1.45,
      false,
    );
    // right diagonal down to bar end
    path.moveTo(apex.dx, apex.dy);
    path.lineTo(rightEnd.dx, rightEnd.dy);
    // bottom bar
    path.moveTo(leftEnd.dx, leftEnd.dy);
    path.lineTo(rightEnd.dx, rightEnd.dy);
    canvas.drawPath(path, stroke);

    // swoosh / droplet at the right end of the bar
    canvas.save();
    canvas.translate(x(79), y(63));
    canvas.rotate(-0.32);
    final swoosh = Paint()..color = color;
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: x(30), height: y(13)), swoosh);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HangerPainter old) => old.color != color;
}

/// Multicolor Google "G" (approximated with arc segments + bar).
class GoogleGLogo extends StatelessWidget {
  const GoogleGLogo({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.34;
    final strokeWidth = size.width * 0.21;
    final rect = Rect.fromCircle(center: center, radius: radius);

    Paint arcPaint(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    const red = Color(0xFFEA4335);
    const yellow = Color(0xFFFBBC05);
    const green = Color(0xFF34A853);
    const blue = Color(0xFF4285F4);

    double deg(double d) => d * math.pi / 180;

    // clockwise from top (-90 deg): red, blue, yellow, green
    canvas.drawArc(rect, deg(-82), deg(62), false, arcPaint(red));
    canvas.drawArc(rect, deg(-14), deg(104), false, arcPaint(blue));
    canvas.drawArc(rect, deg(96), deg(64), false, arcPaint(yellow));
    canvas.drawArc(rect, deg(166), deg(98), false, arcPaint(green));

    // horizontal bar (blue)
    final bar = Paint()..color = blue;
    canvas.drawRect(
      Rect.fromLTRB(center.dx, center.dy - strokeWidth / 2, center.dx + radius + strokeWidth / 2, center.dy + strokeWidth / 2),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleGPainter old) => false;
}
