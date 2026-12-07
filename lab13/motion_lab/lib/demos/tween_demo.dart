import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T6: the five curves of the picker. A `DropdownButton` needs values that
/// compare equal, and the `Curves` constants are const instances, so they do.
const tweenCurves = <String, Curve>{
  'linear': Curves.linear,
  'easeIn': Curves.easeIn,
  'easeOutCubic': Curves.easeOutCubic,
  'elasticOut': Curves.elasticOut,
  'bounceOut': Curves.bounceOut,
};

/// 1 · Tween.
///
/// One `TweenAnimationBuilder` moves and spins the logo, a second one runs a
/// `ColorTween` behind it. Both use the curve picked in the dropdown (T6).
class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  void _run() => setState(() => _target = _target == 0 ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 220,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // T6: ColorTween behind the logo, grey while the target is 0
                  // and teal once it is 1.
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(
                      begin: Colors.grey,
                      end: _target == 0 ? Colors.grey : Colors.teal,
                    ),
                    duration: const Duration(seconds: 1),
                    curve: _curve,
                    builder: (context, color, child) => Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: _target), // 4.
                    duration: const Duration(seconds: 1),
                    curve: _curve, // 5.
                    builder: (context, value, child) => Transform.translate(
                      offset: Offset(value * 160 - 80, 0),
                      child: Transform.rotate(
                        angle: value * 2 * math.pi,
                        child: child,
                      ),
                    ),
                    child: const FlutterLogo(size: 80), // 6.
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('value: ${_target.toStringAsFixed(0)}'),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Curve: '),
              DropdownButton<Curve>(
                value: _curve,
                onChanged: (c) => setState(() => _curve = c!),
                items: [
                  for (final e in tweenCurves.entries)
                    DropdownMenuItem<Curve>(value: e.value, child: Text(e.key)),
                ],
              ),
              const SizedBox(width: 16),
              FilledButton(onPressed: _run, child: const Text('Run')),
            ],
          ),
        ),
      ),
    );
  }
}
