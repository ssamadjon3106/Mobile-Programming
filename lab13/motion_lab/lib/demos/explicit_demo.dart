import 'package:flutter/material.dart';

/// 5 · Explicit animations.
///
/// The State owns the controller, so the buttons, the slider and the status
/// line can all drive the same 0 → 1 value.
class ExplicitDemo extends StatefulWidget {
  const ExplicitDemo({super.key});

  @override
  State<ExplicitDemo> createState() => _ExplicitDemoState();
}

class _ExplicitDemoState extends State<ExplicitDemo>
    with SingleTickerProviderStateMixin {
  // 1.
  late final AnimationController _controller = AnimationController(
    vsync: this, // 2.
    duration: const Duration(seconds: 2),
  );
  late final Animation<double> _turns = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  ); // 3.

  // T8: the latest status reported by the controller.
  AnimationStatus _status = AnimationStatus.dismissed;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    if (mounted) setState(() => _status = status);
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose(); // 4.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explicit animation')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RotationTransition(
              turns: _turns,
              child: const FlutterLogo(size: 120),
            ), // 5.
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) =>
                  Text('${(_controller.value * 100).round()} %'),
            ),
            const SizedBox(height: 8),
            // T8: a slider bound to the controller value, so dragging it
            // scrubs the animation by hand.
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Slider(
                value: _controller.value.clamp(0.0, 1.0),
                onChanged: (v) {
                  _controller.stop();
                  _controller.value = v;
                },
              ),
            ),
            // T8: the latest AnimationStatus from addStatusListener.
            Text('status: ${_status.name}'),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: OverflowBar(
            alignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => _controller.forward(),
                child: const Text('Forward'),
              ),
              FilledButton(
                onPressed: () => _controller.reverse(),
                child: const Text('Reverse'),
              ),
              FilledButton(
                onPressed: () => _controller.repeat(),
                child: const Text('Repeat'),
              ),
              // T8: repeat back and forth instead of jumping to the start.
              FilledButton(
                onPressed: () => _controller.repeat(reverse: true),
                child: const Text('Repeat ↔'),
              ),
              OutlinedButton(
                onPressed: () => _controller.stop(),
                child: const Text('Stop'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
