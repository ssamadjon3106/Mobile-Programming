# Lab 13 — Move, Bounce, Fly: Ten Kinds of Animation in Flutter

| | |
| --- | --- |
| `motion_lab/` | the showcase app: ten demo screens, one per animation family |
| `motion_lab/NOTES.md` | every checkpoint and inline question, answered |
| `firebase_check/` | Part 6 (individual): connects a Flutter app to Firebase |
| `screenshots/` | Part 6 checkpoint screenshots |

## Run it

```bash
cd lab13/motion_lab && flutter run
```

```bash
cd lab13/motion_lab && flutter test
```

```bash
cd lab13/motion_lab && flutter analyze
```

## The ten demos

| # | Type | Screen | Main classes |
| --- | --- | --- | --- |
| 1 | Tween | `lib/demos/tween_demo.dart` | `TweenAnimationBuilder`, `ColorTween`, curve picker |
| 2 | Physics | `lib/demos/physics_demo.dart` | `SpringSimulation`, `GravitySimulation`, `FrictionSimulation` |
| 3 | Pre-canned | `lib/demos/precanned_demo.dart` | `OpenContainer`, `FadeThroughTransition`, `SharedAxisTransition`, `showModal` |
| 4 | Implicit | `lib/demos/implicit_demo.dart` | `AnimatedContainer`, `AnimatedOpacity`, `AnimatedPadding`, `AnimatedAlign`, `AnimatedDefaultTextStyle`, `AnimatedSwitcher` |
| 5 | Explicit | `lib/demos/explicit_demo.dart` | `AnimationController`, `RotationTransition`, slider scrub, status line |
| 6 | Custom | `lib/demos/custom_demo.dart` | `WavePainter`, `RingPainter`, `DotsPainter` |
| 7 | Lottie / Rive | `lib/demos/designer_demo.dart` | `Lottie.asset`, `RiveAnimation.asset`, `StateMachineController` |
| 8 | Shared element | `lib/demos/hero_demo.dart` | `Hero` ×2 per tile, `ClipRRect`, transparent `Material` |
| 9 | Staggered | `lib/demos/staggered_demo.dart` | `Interval`, staggered list entrance |
| 10 | Animated list | `lib/demos/animated_list_demo.dart` | `AnimatedList`, `AnimatedGrid`, shopping list |

The ✨ button in the home app bar opens the stretch goals.

## Tags

| Tag | Part |
| --- | --- |
| `p1-setup-lab13` | setup and the ten types — named with the lab suffix because `p1-setup` is already taken by an earlier lab in this repository |
| `p2-implicit` | implicit and tween animations |
| `p3-explicit` | explicit, staggered and physics |
| `p4-motion` | Hero, Material motion and animated lists |
| `p5-custom` | custom painting, Lottie and Rive |
| `p6-firebase` | Firebase setup (individual) |
