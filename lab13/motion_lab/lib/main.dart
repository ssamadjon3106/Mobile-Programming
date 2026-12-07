import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

void main() {
  timeDilation = 1.0; // try 5.0: everything runs 5x slower
  runApp(const MotionLabApp());
}

class MotionLabApp extends StatelessWidget {
  const MotionLabApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Motion Lab',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const HomeScreen(),
  );
}

class Demo {
  const Demo(this.title, this.subtitle, this.builder);
  final String title;
  final String subtitle;
  final WidgetBuilder builder;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // The ten rows of T2. Each Placeholder is replaced part by part.
  static final demos = <Demo>[
    Demo('1 · Tween', 'Tween<double>, ColorTween', (_) => const Placeholder()),
    Demo('2 · Physics', 'SpringSimulation, GravitySimulation', (_) => const Placeholder()),
    Demo('3 · Pre-canned', 'OpenContainer, FadeThroughTransition', (_) => const Placeholder()),
    Demo('4 · Implicit', 'AnimatedContainer, AnimatedOpacity', (_) => const Placeholder()),
    Demo('5 · Explicit', 'AnimationController', (_) => const Placeholder()),
    Demo('6 · Custom', 'CustomPainter', (_) => const Placeholder()),
    Demo('7 · Lottie / Rive', 'Lottie.asset, RiveAnimation', (_) => const Placeholder()),
    Demo('8 · Shared element', 'Hero', (_) => const Placeholder()),
    Demo('9 · Staggered', 'Interval', (_) => const Placeholder()),
    Demo('10 · Animated list', 'AnimatedList, AnimatedGrid', (_) => const Placeholder()),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Motion Lab')),
    body: ListView(
      children: [
        for (final d in demos)
          ListTile(
            title: Text(d.title),
            subtitle: Text(d.subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: d.builder)),
          ),
      ],
    ),
  );
}
