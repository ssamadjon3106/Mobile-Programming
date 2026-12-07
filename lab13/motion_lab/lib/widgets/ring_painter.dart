import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T16 · a progress ring: a grey full circle with a teal arc on top of it.
///
/// [progress] is a plain double from 0 to 1, so the painter can be built and
/// compared in a unit test without a controller.
class RingPainter extends CustomPainter {
  const RingPainter(this.progress, {this.ringColor = const Color(0x1F000000), this.arcColor = Colors.teal, this.stroke = 14});

  final double progress;
  final Color ringColor;
  final Color arcColor;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side - stroke,
      height: side - stroke,
    );

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = ringColor;
    canvas.drawCircle(rect.center, rect.width / 2, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = arcColor;
    // Start at the top (-90°) and sweep clockwise.
    canvas.drawArc(rect, -math.pi / 2, progress * 2 * math.pi, false, arc);
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.arcColor != arcColor ||
      oldDelegate.stroke != stroke;
}
