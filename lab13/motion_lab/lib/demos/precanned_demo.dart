import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

/// 3 · Pre-canned (Material motion).
///
/// Four ready-made patterns from the `animations` package: fade through
/// between tabs, container transform for a list row, shared axis for an
/// onboarding flow and fade-scale for a dialog (T13).
class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned (Material motion)')),
      body: PageTransitionSwitcher(
        // 3.
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _tab == 0
            ? const Inbox(key: ValueKey('inbox'))
            : const Starred(key: ValueKey('starred')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (var i = 1; i <= 5; i++)
        OpenContainer(
          // 4.
          closedBuilder: (context, open) =>
              ListTile(title: Text('Message $i'), onTap: open),
          openBuilder: (context, close) => Scaffold(
            appBar: AppBar(title: Text('Message $i')),
            body: const Center(child: Text('The tile grew into this page.')),
          ),
        ),
    ],
  );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('No starred messages'),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const OnboardingDemo()),
          ),
          child: const Text('Shared axis onboarding'),
        ),
        const SizedBox(height: 12),
        // T13: a dialog that arrives with the Material fade-scale pattern
        // instead of the default fade.
        FilledButton.tonal(
          onPressed: () => showModal<void>(
            context: context,
            configuration: const FadeScaleTransitionConfiguration(),
            builder: (context) => AlertDialog(
              title: const Text('Fade through scale'),
              content: const Text(
                'showModal with FadeScaleTransitionConfiguration: the dialog '
                'fades in while it grows from 80 % to full size.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
          child: const Text('Open dialog (fade scale)'),
        ),
      ],
    ),
  );
}

/// T13 · a three-step onboarding driven by `SharedAxisTransition`.
///
/// The horizontal axis says "these pages are next to each other in space",
/// so Next slides forward and Back slides the other way.
class OnboardingDemo extends StatefulWidget {
  const OnboardingDemo({super.key});

  @override
  State<OnboardingDemo> createState() => _OnboardingDemoState();
}

class _OnboardingDemoState extends State<OnboardingDemo> {
  static const _steps = <(String, String, IconData)>[
    ('Welcome', 'Motion Lab shows ten kinds of Flutter animation.', Icons.waving_hand),
    ('Pick a demo', 'Every row on the home list opens one of them.', Icons.list),
    ('Watch it move', 'Set timeDilation to 5.0 to slow everything down.', Icons.slow_motion_video),
  ];

  int _step = 0;
  // Which way the next transition should run.
  bool _forward = true;

  void _go(int next) => setState(() {
    _forward = next > _step;
    _step = next;
  });

  @override
  Widget build(BuildContext context) {
    final (title, body, icon) = _steps[_step];
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding (shared axis)')),
      body: PageTransitionSwitcher(
        reverse: !_forward,
        transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
          animation: primary,
          secondaryAnimation: secondary,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        ),
        child: Padding(
          key: ValueKey<int>(_step),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 96, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 24),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(body, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text('Step ${_step + 1} of ${_steps.length}'),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _step == 0 ? null : () => _go(_step - 1),
                child: const Text('Back'),
              ),
              FilledButton(
                onPressed: _step == _steps.length - 1
                    ? null
                    : () => _go(_step + 1),
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
