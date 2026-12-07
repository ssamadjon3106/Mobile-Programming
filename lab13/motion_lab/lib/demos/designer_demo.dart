import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

/// 7 · Lottie and Rive.
///
/// Animations drawn outside Flutter: a Lottie JSON exported from After
/// Effects, and a Rive file that carries its own state machines.
class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with TickerProviderStateMixin {
  // 5. no duration here: it comes from the file in onLoaded.
  late final AnimationController _lottie = AnimationController(vsync: this);
  // T18: the like button has its own controller so it can be reversed.
  late final AnimationController _like = AnimationController(vsync: this);
  bool _liked = false;

  // T19: inputs found on the Rive state machines.
  StateMachineController? _weather;
  StateMachineController? _bumpy;
  SMIBool? _raining;
  SMITrigger? _bump;

  @override
  void dispose() {
    _lottie.dispose();
    _like.dispose();
    _weather?.dispose();
    _bumpy?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    // T18: first tap plays it forward, the next one plays it backwards.
    if (_liked) {
      _like.forward();
    } else {
      _like.reverse();
    }
  }

  void _onJeepInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(
      artboard,
      'weather',
    );
    if (controller == null) return;
    artboard.addController(controller);
    _weather = controller;
    setState(
      () => _raining = controller.findInput<bool>('Raining') as SMIBool?,
    );
  }

  void _onTruckInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller == null) return;
    artboard.addController(controller);
    _bumpy = controller;
    setState(() => _bump = controller.findInput<bool>('bump') as SMITrigger?);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: exported from After Effects as JSON'),
          Lottie.asset(
            'assets/lottie/success.json',
            controller: _lottie,
            height: 200,
            onLoaded: (composition) {
              _lottie
                ..duration = composition.duration // 6.
                ..forward();
            },
          ),
          FilledButton(
            onPressed: () => _lottie.forward(from: 0),
            child: const Text('Play again'),
          ),
          const SizedBox(height: 32),
          const Text('T18 — a Lottie like button that obeys the controller'),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _toggleLike,
                child: Lottie.asset(
                  'assets/lottie/heart.json',
                  controller: _like,
                  height: 120,
                  onLoaded: (composition) =>
                      _like.duration = composition.duration,
                ),
              ),
              const SizedBox(width: 16),
              Text(_liked ? 'Liked' : 'Tap the heart'),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Rive: a .riv file with its own state machines'),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              artboard: 'Jeep',
              fit: BoxFit.contain,
              onInit: _onJeepInit, // 7.
            ),
          ),
          // T19: a bool input on the "weather" state machine.
          SwitchListTile(
            title: const Text('Raining (SMIBool on "weather")'),
            value: _raining?.value ?? false,
            onChanged: _raining == null
                ? null
                : (v) => setState(() => _raining!.value = v),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              artboard: 'Truck',
              fit: BoxFit.contain,
              onInit: _onTruckInit,
            ),
          ),
          // T19: a trigger input on the "bumpy" state machine.
          Center(
            child: FilledButton.tonal(
              onPressed: _bump == null ? null : () => _bump!.fire(),
              child: const Text('Bump (SMITrigger on "bumpy")'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
