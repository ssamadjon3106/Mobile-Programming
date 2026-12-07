import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A sine wave that is repainted on every tick of [progress].
class WavePainter extends CustomPainter {
  WavePainter(this.progress, this.color) : super(repaint: progress); // 1.

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x++) {
      // 2. adding progress.value shifts the wave by exactly one wavelength
      // per loop, so the repeat has no visible seam.
      final y =
          size.height / 2 +
          math.sin((x / size.width + progress.value) * 2 * math.pi) * 20;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) =>
      oldDelegate.color != color; // 3.
}
