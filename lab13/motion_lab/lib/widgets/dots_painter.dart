import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T17 · three loading dots that grow and shrink one after another, all from
/// one repeating controller.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const dots = 3;
  static const minRadius = 5.0;
  static const maxRadius = 13.0;

  /// The radius of dot [i] at [t] (0 → 1). Each dot is a third of a turn
  /// behind the one before it.
  static double radiusFor(int i, double t) {
    final s = math.sin((t + i / dots) * 2 * math.pi); // −1 → 1
    return minRadius + (maxRadius - minRadius) * (s + 1) / 2;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final gap = size.width / (dots + 1);
    for (var i = 0; i < dots; i++) {
      canvas.drawCircle(
        Offset(gap * (i + 1), size.height / 2),
        radiusFor(i, progress.value),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
