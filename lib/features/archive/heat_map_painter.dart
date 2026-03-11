import 'package:flutter/material.dart';

class HeatMapPainter extends CustomPainter {
  HeatMapPainter({required this.intensityByDay});

  final List<double> intensityByDay;

  @override
  void paint(Canvas canvas, Size size) {
    const columns = 7;
    final rows = (intensityByDay.length / columns).ceil().clamp(1, 6);
    final cellW = size.width / columns;
    final cellH = size.height / rows;
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < intensityByDay.length; i++) {
      final row = i ~/ columns;
      final col = i % columns;
      final v = intensityByDay[i].clamp(0.0, 1.0);
      paint.color = Color.lerp(const Color(0xFFE8EFEA), const Color(0xFF6F7A59), v)!;
      final rect = Rect.fromLTWH(
        col * cellW + 2,
        row * cellH + 2,
        cellW - 4,
        cellH - 4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant HeatMapPainter oldDelegate) {
    return oldDelegate.intensityByDay != intensityByDay;
  }
}
