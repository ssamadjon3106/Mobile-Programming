import 'package:flutter/material.dart';

import '../main.dart' show themeMode;

/// The optional stretch goals, kept off the ten-row home list so that list
/// stays exactly the ten types of T2.
class StretchGoalsScreen extends StatelessWidget {
  const StretchGoalsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Stretch goals')),
    body: ListView(
      children: [
        ListTile(
          title: const Text('2 · Circular theme reveal'),
          subtitle: const Text('ClipPath + explicit controller'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ThemeRevealDemo()),
          ),
        ),
        ListTile(
          title: const Text('3 · Staggered with implicit widgets only'),
          subtitle: const Text('chained through onEnd'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ImplicitStaggeredDemo()),
          ),
        ),
        const ListTile(
          title: Text('1 · Fling to dismiss'),
          subtitle: Text(
            'FrictionSimulation — in the Physics demo: fling the card hard '
            'and it leaves the screen, release it slowly and the spring '
            'brings it back.',
          ),
        ),
        const ListTile(
          title: Text('4 · Frame budget'),
          subtitle: Text(
            'Needs a DevTools performance recording on a real device; the '
            'RepaintBoundary it asks about is already around the wave. See '
            'NOTES.md.',
          ),
        ),
      ],
    ),
  );
}

/// Stretch goal 2 · a circle that grows from the tapped point and swaps the
/// app between the light and the dark theme.
class ThemeRevealDemo extends StatefulWidget {
  const ThemeRevealDemo({super.key});

  @override
  State<ThemeRevealDemo> createState() => _ThemeRevealDemoState();
}

class _ThemeRevealDemoState extends State<ThemeRevealDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  Offset? _origin;
  bool _incomingDark = true;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    // The circle now covers the screen: commit the theme and drop the clip.
    themeMode.value = _incomingDark ? ThemeMode.dark : ThemeMode.light;
    _controller.value = 0;
    setState(() => _origin = null);
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  void _reveal(Offset globalPosition, Size size, bool isDark) {
    final box = context.findRenderObject() as RenderBox?;
    final local = box?.globalToLocal(globalPosition) ?? globalPosition;
    setState(() {
      _origin = local;
      _incomingDark = !isDark;
    });
    _controller.forward(from: 0);
  }

  static double _maxRadius(Offset origin, Size size) {
    final dx = origin.dx > size.width / 2 ? origin.dx : size.width - origin.dx;
    final dy = origin.dy > size.height / 2
        ? origin.dy
        : size.height - origin.dy;
    return Offset(dx, dy).distance;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Circular theme reveal')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return GestureDetector(
            onTapDown: (d) => _reveal(d.globalPosition, size, isDark),
            child: Stack(
              children: [
                _panel(dark: isDark, hint: 'Tap anywhere'),
                if (_origin != null)
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) => ClipPath(
                      clipper: _CircleReveal(
                        _origin!,
                        _controller.value * _maxRadius(_origin!, size),
                      ),
                      child: child,
                    ),
                    child: _panel(dark: _incomingDark, hint: 'Tap anywhere'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _panel({required bool dark, required String hint}) {
    final theme = ThemeData(
      colorSchemeSeed: Colors.teal,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    return Theme(
      data: theme,
      child: Material(
        color: theme.colorScheme.surface,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                dark ? Icons.dark_mode : Icons.light_mode,
                size: 96,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                dark ? 'Dark theme' : 'Light theme',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(hint, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleReveal extends CustomClipper<Path> {
  const _CircleReveal(this.origin, this.radius);

  final Offset origin;
  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: origin, radius: radius));

  @override
  bool shouldReclip(_CircleReveal oldClipper) =>
      oldClipper.radius != radius || oldClipper.origin != origin;
}

/// Stretch goal 3 · the staggered demo again, with implicit widgets only.
///
/// Each step starts the next one from its `onEnd` callback, so the order
/// lives in four separate callbacks instead of one shared timeline.
class ImplicitStaggeredDemo extends StatefulWidget {
  const ImplicitStaggeredDemo({super.key});

  @override
  State<ImplicitStaggeredDemo> createState() => _ImplicitStaggeredDemoState();
}

class _ImplicitStaggeredDemoState extends State<ImplicitStaggeredDemo> {
  // 0 = nothing yet, 1 = faded in, 2 = widened, 3 = rounded, 4 = recoloured.
  int _step = 0;

  void _next(int from) {
    if (_step == from && from < 4) setState(() => _step = from + 1);
  }

  @override
  Widget build(BuildContext context) {
    final shown = _step >= 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered, implicit only')),
      body: Center(
        child: AnimatedOpacity(
          opacity: shown ? 1 : 0,
          duration: const Duration(milliseconds: 500),
          onEnd: () => _next(1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOut,
            width: _step >= 2 ? 200 : 50,
            height: 150,
            onEnd: () => _next(2),
            decoration: BoxDecoration(
              color: _step >= 4 ? Colors.orange : Colors.indigo,
              borderRadius: BorderRadius.circular(_step >= 3 ? 75 : 4),
            ),
            child: _step >= 2
                // A second implicit widget carries the two later steps, so
                // each one gets its own onEnd.
                ? AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    onEnd: () => _next(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        _step >= 3 ? 75 : 4,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _step = _step == 0 ? 1 : 0),
        child: Icon(_step == 0 ? Icons.play_arrow : Icons.replay),
      ),
    );
  }
}
