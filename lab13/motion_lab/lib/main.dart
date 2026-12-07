import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

import 'demos/animated_list_demo.dart';
import 'demos/custom_demo.dart';
import 'demos/designer_demo.dart';
import 'demos/explicit_demo.dart';
import 'demos/hero_demo.dart';
import 'demos/implicit_demo.dart';
import 'demos/physics_demo.dart';
import 'demos/precanned_demo.dart';
import 'demos/staggered_demo.dart';
import 'demos/stretch_demos.dart';
import 'demos/tween_demo.dart';

void main() {
  timeDilation = 1.0; // try 5.0: everything runs 5x slower
  runApp(const MotionLabApp());
}

/// Which theme the whole app runs in. Stretch goal 2 flips this at the end of
/// its circular reveal.
final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);

class MotionLabApp extends StatelessWidget {
  const MotionLabApp({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: themeMode,
    builder: (context, mode, _) => MaterialApp(
      title: 'Motion Lab',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: mode,
      home: const HomeScreen(),
    ),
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

  // The ten rows of T2, in the same order and with the same numbers.
  static final demos = <Demo>[
    Demo('1 · Tween', 'Tween<double>, ColorTween', (_) => const TweenDemo()),
    Demo('2 · Physics', 'SpringSimulation, GravitySimulation', (_) => const PhysicsDemo()),
    Demo('3 · Pre-canned', 'OpenContainer, FadeThroughTransition', (_) => const PrecannedDemo()),
    Demo('4 · Implicit', 'AnimatedContainer, AnimatedOpacity', (_) => const ImplicitDemo()),
    Demo('5 · Explicit', 'AnimationController', (_) => const ExplicitDemo()),
    Demo('6 · Custom', 'CustomPainter', (_) => const CustomDemo()),
    Demo('7 · Lottie / Rive', 'Lottie.asset, RiveAnimation', (_) => const DesignerDemo()),
    Demo('8 · Shared element', 'Hero', (_) => const HeroDemo()),
    Demo('9 · Staggered', 'Interval', (_) => const StaggeredDemo()),
    Demo('10 · Animated list', 'AnimatedList, AnimatedGrid', (_) => const AnimatedListDemo()),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Motion Lab'),
      actions: [
        IconButton(
          tooltip: 'Stretch goals',
          icon: const Icon(Icons.auto_awesome),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const StretchGoalsScreen()),
          ),
        ),
      ],
    ),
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
