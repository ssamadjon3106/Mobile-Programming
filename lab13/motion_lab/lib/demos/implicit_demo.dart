import 'package:flutter/material.dart';

/// 4 · Implicit animations.
///
/// Nothing here owns a controller: every widget below is given a new end
/// value inside setState and animates from whatever it is showing now.
class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // T4: AnimatedPadding — the gap around the box is animated too.
            AnimatedPadding(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              padding: EdgeInsets.all(_big ? 32 : 8),
              child: AnimatedContainer(
                key: const ValueKey('box'),
                duration: const Duration(milliseconds: 600), // 1.
                curve: Curves.easeInOut,
                width: _big ? 220 : 100, // 2.
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              // T4: AnimatedDefaultTextStyle — size, weight and colour animate.
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                style: TextStyle(
                  fontSize: _big ? 28 : 16,
                  fontWeight: _big ? FontWeight.w700 : FontWeight.w400,
                  color: _big ? Colors.teal.shade700 : Colors.black54,
                ),
                child: const Text('Hello, motion!'),
              ),
            ),
            const SizedBox(height: 24),
            // T4: AnimatedAlign with Curves.easeOutBack — the dot overshoots
            // the far edge and settles back, because easeOutBack returns
            // values above 1.0 near the end of the curve.
            SizedBox(
              width: 260,
              height: 56,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.deepOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // T5: a changing number inside an AnimatedSwitcher.
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Taps: '),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  ),
                  child: Text(
                    // Remove this key and the switcher sees the same widget
                    // type with new data, so it never runs a transition.
                    key: ValueKey<int>(_count),
                    '$_count',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton.tonal(
                  onPressed: () => setState(() => _count++),
                  child: const Text('+1'),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big), // 3.
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
