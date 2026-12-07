import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// 2 · Physics.
///
/// Two simulations on two controllers: a spring that pulls the dragged card
/// back to the centre, and a gravity fall that ends in a short bounce (T10).
class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

// T10: two controllers in one State, so SingleTickerProviderStateMixin is
// no longer enough.
class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  // 9. unbounded, so the spring may overshoot past the centre.
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
  );
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(
    Alignment.center,
  );

  // Stretch goal 1: true once a fling has carried the card off screen.
  bool _dismissed = false;

  // T10: the falling ball runs on a bounded 0 → 1 controller.
  late final AnimationController _ball = AnimationController(vsync: this);
  bool _bounced = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onSpringTick);
    _ball.addStatusListener(_onBallStatus);
  }

  void _onSpringTick() => setState(() => _dragAlignment = _animation.value);

  void _onBallStatus(AnimationStatus status) {
    // 11. the fall is over; play a short spring so the ball bounces once.
    if (status == AnimationStatus.completed && !_bounced) {
      _bounced = true;
      _ball.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 200, damping: 12),
          1, // start at the floor
          1, // and come back to the floor
          -1.8, // with an upward kick
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onSpringTick);
    _controller.dispose();
    _ball.removeStatusListener(_onBallStatus);
    _ball.dispose();
    super.dispose();
  }

  /// Stretch goal 1: a hard fling leaves the screen on a `FrictionSimulation`,
  /// a slow release springs back to the centre.
  void _release(Offset pixelsPerSecond, Size size) {
    final normalized = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    );
    final speed = normalized.distance;
    if (speed >= flingThreshold) {
      _fling(normalized, speed);
    } else {
      _runSpring(speed);
    }
  }

  void _runSpring(double velocity) {
    _animation = _controller.drive(
      AlignmentTween(begin: _dragAlignment, end: Alignment.center),
    );
    const spring = SpringDescription(
      mass: 1,
      stiffness: 180,
      damping: 12,
    ); // 10.
    _controller.value = 0;
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity)); // 11.
  }

  void _fling(Offset normalized, double speed) {
    final unit = normalized / speed;
    _animation = _controller.drive(
      // Alignment units are half a screen each, so ×2 turns the unit vector
      // into "one screen per unit of friction distance".
      AlignmentRay(_dragAlignment, Alignment(unit.dx * 2, unit.dy * 2)),
    );
    _controller.value = 0;
    _controller.animateWith(flingSimulation(speed)).whenCompleteOrCancel(() {
      if (mounted) setState(() => _dismissed = true);
    });
  }

  void _bringBack() {
    setState(() {
      _dismissed = false;
      _dragAlignment = Alignment.center;
    });
    _controller.stop();
  }

  void _drop() {
    _bounced = false;
    _ball.value = 0;
    // T10: constant acceleration 2.0 from 0 to 1 with no starting velocity,
    // so the fall takes one second.
    _ball.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring and gravity')),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                return GestureDetector(
                  onPanDown: (_) => _controller.stop(),
                  onPanUpdate: (details) => setState(() {
                    _dragAlignment += Alignment(
                      details.delta.dx / (size.width / 2),
                      details.delta.dy / (size.height / 2),
                    );
                  }),
                  onPanEnd: (details) =>
                      _release(details.velocity.pixelsPerSecond, size),
                  child: ColoredBox(
                    color: Colors.transparent,
                    child: Stack(
                      children: [
                        Align(
                          alignment: _dragAlignment,
                          child: const Card(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: FlutterLogo(size: 96),
                            ),
                          ),
                        ),
                        if (_dismissed)
                          Center(
                            child: FilledButton.tonal(
                              onPressed: _bringBack,
                              child: const Text('Bring the card back'),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          // T10: the gravity lane.
          SizedBox(
            height: 220,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _ball,
                      builder: (context, child) => Align(
                        alignment: Alignment(0, -1 + 2 * _ball.value),
                        child: child,
                      ),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Colors.deepOrange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton(
                        onPressed: _drop,
                        child: const Text('Drop'),
                      ),
                      const SizedBox(height: 8),
                      const SizedBox(
                        width: 160,
                        child: Text(
                          'Drag and let go: a spring brings the card back; '
                          'fling it hard and friction carries it off screen. '
                          'Drop the ball: gravity, then one bounce.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stretch goal 1 · the ray a flung card travels along.
///
/// `FrictionSimulation` gives a distance from 0 upwards, and this maps that
/// distance onto the direction of the fling.
class AlignmentRay extends Animatable<Alignment> {
  const AlignmentRay(this.origin, this.direction);

  final Alignment origin;
  final Alignment direction;

  @override
  Alignment transform(double t) => origin + direction * t;
}

/// How fast (in screens per second) a release has to be before it counts as a
/// fling instead of a drag that springs back.
const flingThreshold = 1.2;

/// The simulation a flung card follows. Pulled out so a unit test can check
/// that a hard fling really does carry the card off the screen.
FrictionSimulation flingSimulation(double speed) =>
    FrictionSimulation(0.135, 0, speed);
