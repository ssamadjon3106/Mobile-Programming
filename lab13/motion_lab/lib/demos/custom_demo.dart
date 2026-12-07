import 'package:flutter/material.dart';

import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

/// 6 · Custom painting.
///
/// Three painters on this screen: a wave and three dots driven by repeating
/// controllers, and a progress ring driven by a `TweenAnimationBuilder`.
class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with TickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat(); // 4.
  late final AnimationController _dots =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      )..repeat();

  // T16: the ring animates to this value with a TweenAnimationBuilder.
  double _ringTarget = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom animation')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Wave — repaint, not rebuild'),
          ),
          // Stretch goal 4: the wave repaints 60 times a second. The
          // RepaintBoundary keeps that repaint off the rest of the list.
          RepaintBoundary(
            child: SizedBox(
              height: 220,
              child: CustomPaint(
                painter: WavePainter(_controller, Colors.teal),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text('T16 — progress ring'),
          ),
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: _ringTarget),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => SizedBox(
                width: 160,
                height: 160,
                child: CustomPaint(
                  painter: RingPainter(value),
                  child: Center(
                    child: Text(
                      '${(value * 100).round()} %',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: OverflowBar(
                spacing: 8,
                children: [
                  for (final v in [0.0, 0.25, 0.75, 1.0])
                    OutlinedButton(
                      onPressed: () => setState(() => _ringTarget = v),
                      child: Text('${(v * 100).round()} %'),
                    ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text('T17 — loading dots'),
          ),
          SizedBox(
            height: 60,
            child: CustomPaint(
              painter: DotsPainter(_dots, Colors.deepOrange),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
