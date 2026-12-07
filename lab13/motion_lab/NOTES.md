# Motion Lab — lab notes (Lab 13)

Ten kinds of Flutter animation in one app. Everything below was written while
building `lib/`, and every number in it was measured in this project rather
than remembered.

* App: `lab13/motion_lab`
* Flutter 3.50.1 · Dart 3.14.0 · `animations` 3.0.0 · `lottie` 3.8.2 · `rive` 0.13.20
* `flutter analyze` → no issues · `flutter test` → 15 tests pass

---

## Asset sources and licences

| File | Source | Licence |
| --- | --- | --- |
| `assets/lottie/heart.json` | `TwitterHeartButton.json` from the `lottie-flutter` example assets — <https://github.com/xvrh/lottie-flutter/blob/master/example/assets/TwitterHeartButton.json> | MIT (the `lottie-flutter` repository ships under the MIT licence; the heart is one of the original LottieFiles/Airbnb sample animations) |
| `assets/lottie/success.json` | `check_pop.json` from the LottieFiles collection bundled with `lottie-flutter` — <https://github.com/xvrh/lottie-flutter/blob/master/example/assets/lottiefiles/check_pop.json> | MIT via that repository; the original is a free LottieFiles animation under the Lottie Simple Licence (free use, attribution to LottieFiles) |
| `assets/rive/vehicles.riv` | Rive's own public sample — <https://cdn.rive.app/animations/vehicles.riv> (the file the lab sheet links to in §5.2) | Free Rive community sample, published by Rive for use in runtime demos |

The `.riv` file carries two artboards, each with its own state machine:

| Artboard | State machine | Input |
| --- | --- | --- |
| `Jeep` | `weather` | `Raining` — `SMIBool` |
| `Truck` | `bumpy` | `bump` — `SMITrigger` |

Both are read with `StateMachineController.fromArtboard` in `onInit` and driven
from Flutter widgets (a `SwitchListTile` and a button) in
`lib/demos/designer_demo.dart`.

---

## Part 1 — setup and the ten types

**The decision tree on `docs.flutter.dev/ui/animations`, first question.**
The tree starts at *"I want a Flutter animation!"* and its first question is:
**"Is my animation more like a drawing? Does my animation involve layout
movement far beyond standard primitives like rows and columns?"** The question
that actually splits implicit from explicit comes two steps later: *"Is it okay
if my animation goes 'always forwards'? … Am I animating a single child?"* —
yes leads to `AnimatedFoo` / `TweenAnimationBuilder`, no leads to
`FooTransition` / `AnimatedBuilder`.

**Three rows of T2 that are really controller uses, although I never create
one.**

1. **3 · Pre-canned.** `FadeThroughTransition`, `SharedAxisTransition` and
   `OpenContainer` are handed the route's own `AnimationController` by the
   navigator.
2. **8 · Shared element.** The `Hero` flight runs on the controller of the
   `PageRoute` that is being pushed; the flight lasts exactly as long as the
   page transition.
3. **10 · Animated list.** `AnimatedList` creates one controller per row and
   passes me its `Animation<double>` in `itemBuilder`; `SizeTransition` and
   `FadeTransition` read it.

**`timeDilation = 5.0`: which animation I did not write also became slow.**
The `MaterialPageRoute` push itself — the page slides in five times more
slowly. So does the ink ripple under the tapped `ListTile`, and the
`DropdownButton` menu opening in the tween demo. `timeDilation` scales the
`SchedulerBinding` clock, so every `Ticker` in the process slows down, not just
mine.

---

## Part 2 — implicit and tween

**Tapping the FAB twice quickly while the box is growing.**
It **turns around**. It does not jump and it does not restart from 100: the box
is 160 wide at that moment and animates from 160 back down to 100. That is the
whole point of an implicit animation — it starts from the value it is showing
right now, never from a `begin`.

**`begin: 0` → `begin: 0.5` in the tween demo.**
`begin` is used **once**, for the first build of `TweenAnimationBuilder`: the
logo starts half way along and animates to `end`. After that first run, every
new `end` animates from the current value and `begin` is ignored completely.
Restarting the screen is what makes it visible again, because that builds a new
`TweenAnimationBuilder` state.

**Which curve sends the logo past its end point.**
`Curves.elasticOut`. Measured over 200 samples: `elasticOut` peaks at
**1.2747**, `easeOutBack` at **1.0869**, while `bounceOut` never goes above
**1.0000** — bounceOut approaches the end from below, so it is not the answer.

It is still a tween between exactly two values. The curve maps time 0 → 1 to a
fraction that may leave the 0 → 1 range; `Tween.transform` then maps 1.27 past
`end`. `begin` and `end` never change — the overshoot lives entirely in the
curve, which is why the `AnimationController` itself stays clamped and only the
`CurvedAnimation` goes out of range.

**T5 — what breaks when the `ValueKey(count)` is removed.**
`AnimatedSwitcher` compares the old child with the new one with
`Widget.canUpdate`, which looks at runtime type and key. Without a key both
children are a plain `Text`, so it decides nothing changed, updates the existing
`Text` in place and **never runs a transition** — the number just snaps from 3
to 4. With `ValueKey(count)` each number is a different widget, so the old one
fades and scales out while the new one fades and scales in.

---

## Part 3 — explicit, staggered and physics

**Press Repeat, comment out `_controller.dispose()`, go back.**
The console throws

```
_ExplicitDemoState#xxxxx(ticker active) was disposed with an active Ticker.
SingleTickerProviderStateMixin should always call dispose() on its
AnimationController...
```

The line of mine that causes it is the Repeat button,
`onPressed: () => _controller.repeat()` in `lib/demos/explicit_demo.dart` — it
leaves the ticker running, and `SingleTickerProviderStateMixin.dispose` asserts
that the ticker is not active when the State goes away. Without Repeat the
controller is idle, so the same missing `dispose()` leaks quietly instead of
shouting.

**`damping: 12` → `damping: 30`.**
At 12 the card is **under-damped**: it shoots past the centre and wobbles back
two or three times. At 30 it is **over-damped**: it slides back to the centre,
slower, and never crosses it.

Critical damping is `2 × √(stiffness × mass)`. The drag spring in
`lib/demos/physics_demo.dart` uses `stiffness: 180, mass: 1`, so critical
damping is `2 × √180 = 26.83`. Any value from **26.83** up gives no overshoot at
all; 30 is just past it. (The bounce spring uses `stiffness: 200`, where the
figure is `2 × √200 = 28.28`.)

**Which parts of the staggered animation run at the same time.**
The intervals in `lib/demos/staggered_demo.dart` are

| part | interval |
| --- | --- |
| opacity | 0.00 – 0.25 |
| width | 0.25 – 0.60 |
| border radius | 0.50 – 0.80 |
| colour | 0.75 – 1.00 |

So **width and border radius overlap** on 0.50 – 0.60, and **border radius and
colour overlap** on 0.75 – 0.80. Opacity and width only touch at 0.25, which is
a hand-off, not an overlap.

Strictly sequential version — four equal, non-overlapping slices:

```dart
Interval(0.00, 0.25)   // opacity
Interval(0.25, 0.50)   // width
Interval(0.50, 0.75)   // radius
Interval(0.75, 1.00)   // colour
```

**Why `AnimatedBuilder` and not `setState` inside an `addListener`.**
`AnimatedBuilder` listens to the animation and rebuilds **only its own
`builder`** — one small subtree, sixty times a second, and the widget passed as
`child` is not rebuilt at all. `setState` inside a listener marks the whole
`State` dirty, so the entire screen's `build` runs on every frame: app bar,
buttons, text and all. In the explicit demo that is the difference between
rebuilding one `Text` and rebuilding a `Scaffold`.

The physics demo is the exception that proves the rule: it *does* use
`setState` in a listener, because the value it needs (`_dragAlignment`) is also
written by the drag handlers, so the State really is the owner of that value.

---

## Part 4 — Hero, Material motion and lists

**Two Heroes with the same tag on one screen.**
Flutter throws

```
There are multiple heroes that share the same tag within a subtree.
```

and it throws it **at the moment the route transition starts**, not at build
time — the error comes from the Hero machinery collecting every hero on the
outgoing route to pair it with the incoming one. A screen with duplicate tags
renders perfectly until someone navigates.

**Why `removeItem` needs a builder when the item is already gone from
`_items`.**
Because the row has to stay on screen for the 300 ms it takes to fade and
shrink, and the list can no longer get it from `itemBuilder`: the data is gone
and every index after it has shifted. So `removeItem` asks for one last widget
for the row that is leaving. That is also why the leaving row in the shopping
list still shows its own name — the removed `ShoppingItem` is captured in the
closure.

**`FadeThroughTransition` or `SharedAxisTransition` for "next to each other in
space".**
`SharedAxisTransition` — it moves both children along one axis, which reads as
"these two live side by side". `FadeThroughTransition` deliberately has no
direction, which reads as "unrelated destination".

In this app: `SharedAxisTransition(horizontal)` for the three onboarding steps
in `lib/demos/precanned_demo.dart`, because step 2 really is after step 1;
`FadeThroughTransition` for the Inbox/Starred bottom-navigation tabs, because
neither comes before the other.

**T14.5 — what changed when the shopping list became an `AnimatedGrid`.**
Three things, all in `lib/demos/animated_list_demo.dart`:

1. `GlobalKey<AnimatedListState>` became `GlobalKey<AnimatedGridState>`. The
   `insertItem` / `removeItem` calls are otherwise identical.
2. `AnimatedGrid` needs a `gridDelegate`
   (`SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)`); the list
   needed nothing.
3. The leave animation had to change. A grid cell's height is fixed by the
   delegate, so `SizeTransition` has nothing to shrink and the row would just
   vanish. The grid version fades and **scales** instead
   (`FadeTransition` + `ScaleTransition`), and the row layout became a
   `Card` + `Column` because a `ListTile` is far too wide for a half-width cell.

**A bug this part turned up.** The first version swapped the `AnimatedList` out
for the "Nothing to buy yet." message whenever `_items` was empty. Adding an
item to an empty list then crashed on `_listKey.currentState!`, because the
`AnimatedList` was not in the tree and the `GlobalKey` had no state. The fix is
to keep the list mounted and put the message over it in a `Stack`; the
regression test is *"shopping list: clears out and takes a new item
afterwards"*.

---

## Part 5 — custom and designer-made

**Remove `super(repaint: progress)` from `WavePainter`.**
The wave **stops dead** on its first frame. `repaint:` is what subscribes the
painter to the animation; without it nothing ever marks the `RenderCustomPaint`
as needing paint.

Setting `shouldRepaint` to `true` does not help, because `shouldRepaint` is only
consulted when the widget tree is rebuilt with a **new painter object**. The
controller is still ticking, but nothing rebuilds `CustomDemo`, so a new
`WavePainter` is never created and `shouldRepaint` is never called. The two
mechanisms answer different questions: `repaint:` asks "paint again now",
`shouldRepaint` asks "is this new painter different from the old one".

**`fr`, `ip` and `op` of the Lottie files.**

| file | `fr` | `ip` | `op` | `(op − ip) / fr` | `composition.duration` |
| --- | --- | --- | --- | --- | --- |
| `heart.json` | 60 | 0 | 116 | **1.933 s** | 1.933 s (1933 ms) |
| `success.json` | 60 | 0 | 43 | **0.717 s** | 0.717 s (717 ms) |

They agree exactly — `composition.duration` is computed from those three
numbers, which is why `_lottie.duration` can only be set inside `onLoaded`,
after the JSON has been read.

**One thing a Rive state machine can do that a Lottie file cannot.**
React to input at runtime. `vehicles.riv` carries a `weather` state machine with
a `Raining` boolean: flipping it from Flutter makes Rive *blend* from the sunny
state to the rainy one, and it holds that state afterwards. The logic — states,
transitions, conditions, blend times — lives inside the file. A Lottie file is a
fixed timeline; the only control a player has is which frames to play and in
which direction, which is exactly what the like button does with `forward()` and
`reverse()`.

**When a `CustomPainter` beats a Lottie file.**
When the drawing depends on something only the app knows:

* **Data.** The progress ring draws a real number. A Lottie file would need one
  exported animation per value, or frame-seeking hacks.
* **Theme colours.** `RingPainter` takes its colours as parameters, so it
  follows light/dark and the brand palette. A Lottie file bakes its colours in.
* **File size.** `ring_painter.dart` is about 1.5 KB of source. `heart.json` is
  35 KB and `success.json` is 14 KB, and `lottie` + `rive` add real weight to
  the bundle.

Lottie or Rive wins the moment the motion is hand-drawn art — an illustrated
character, a logo animation — that nobody wants to re-express as paths and
curves in Dart.

---

## Checkpoint questions

### 1 · One frame of the explicit demo, from screen refresh to rotated logo

| # | object | where it is created |
| --- | --- | --- |
| 1 | engine vsync pulse → `SchedulerBinding.handleBeginFrame` | Flutter engine / `scheduler/binding.dart` |
| 2 | `Ticker` | made by `SingleTickerProviderStateMixin` for `_ExplicitDemoState`, i.e. by `vsync: this` in `lib/demos/explicit_demo.dart` |
| 3 | `AnimationController _controller` | `lib/demos/explicit_demo.dart` — turns the elapsed duration into a linear 0 → 1 value and calls `notifyListeners()` |
| 4 | `CurvedAnimation _turns` | `lib/demos/explicit_demo.dart` — reads the controller's value and applies `Curves.easeInOut` |
| 5 | `RotationTransition` | built in `build()` of `lib/demos/explicit_demo.dart`; it listens to `_turns` and does **not** rebuild |
| 6 | `RenderTransform` (through `MatrixTransition`/`Transform`) | Flutter framework, `widgets/transitions.dart` → `rendering/proxy_box.dart`; it gets a fresh rotation matrix and calls `markNeedsPaint()` |
| 7 | layer tree → engine → pixels | Flutter engine |

Nothing between steps 5 and 6 rebuilds a widget: the transition owns a render
object and only repaints it. In parallel, the `AnimatedBuilder` at step 5 *does*
rebuild — but only the one `Text` that prints the percentage.

### 2 · Implicit or explicit, one demo each

* **Implicit — `4 · Implicit`.** The box, the padding, the alignment and the
  text style only ever move between two states, triggered by a tap. There is no
  reverse button, no scrubbing and no second animation to coordinate with, so a
  controller would be four extra fields and a `dispose()` for nothing.
* **Explicit — `5 · Explicit`.** The screen has Forward, Reverse, Repeat,
  Repeat ↔, Stop, a slider that writes `_controller.value` directly and a line
  that prints the latest `AnimationStatus`. Every one of those needs the
  controller object itself.

**When to switch.** Go from implicit to explicit as soon as you need any of:
reverse or repeat, scrubbing, the status, one timeline shared by several
animations (the staggered demo), or a physics simulation instead of a duration.
Go the other way when a screen has one widget that only ever moves forward
between two values — the staggered demo rebuilt with implicit widgets (stretch
goal 3) shows how quickly that falls apart once there are four steps.

### 3 · What a `Tween` decides and what a `Curve` decides

A **`Tween` decides which values** — it maps a fraction 0 → 1 onto a range, here
100 → 200, and it is the only part that knows about the type being animated
(`double`, `Color`, `BorderRadius`). A **`Curve` decides how fast** — it maps
time 0 → 1 onto that fraction, and it knows nothing about the values.

For `Tween<double>(begin: 100, end: 200)` at **half the duration**, measured in
this project:

* `Curves.linear` → `transform(0.5) = 0.5000` → **150.0**
* `Curves.easeIn` → `transform(0.5) = 0.3164` → **131.64**

So with `easeIn` the value is **smaller**: an ease-in starts slowly, so half the
time has covered less than half the distance.

### 4 · What a `Hero` needs, and what an `AnimatedList` needs

**`Hero` needs a matching `tag`** on both routes — the same object by `==`.
Without it there is no partner, so no flight happens at all: the widget simply
appears on the new page with the ordinary page transition. With the tag on two
heroes in one subtree it is worse — `There are multiple heroes that share the
same tag within a subtree`, thrown when the transition starts.

**`AnimatedList` needs every change to the data reported through its state**,
at the same index and in the same order: change `_items` first, then call
`insertItem` / `removeItem` with that index. Its item count is its own private
number. When the two disagree the list builds the wrong row — the name under the
wrong avatar — or throws a `RangeError` when its count is higher than the
list's length.

### 5 · Why every `AnimationController` must be disposed, and why `vsync` is required

**`dispose()`** gives the controller's `Ticker` back. A controller that is still
ticking after its State is gone keeps calling into a dead widget and keeps the
whole element subtree alive. The bug it prevents is the one in the Part 3
question: *"… was disposed with an active Ticker"*, plus the memory leak that
hides behind it when the animation happens to be idle at that moment.

**`vsync`** ties the ticker to a `TickerProvider` — the State — and through it
to the `TickerMode` of the subtree. That is what lets Flutter **mute a ticker
whose screen is not visible**: push another route on top of the explicit demo
and the controller stops being driven, instead of burning a frame of work and
battery every 16 ms behind a page the user cannot see. It is also what makes
`SingleTickerProviderStateMixin` able to assert that the ticker was disposed, so
the two rules are really one rule seen from both ends.

---

## Stretch goals

Reachable from the ✨ button in the home app bar (kept off the ten-row list, so
that list stays exactly the ten types of T2).

### 1 · Fling to dismiss — **done**

`lib/demos/physics_demo.dart`. `onPanEnd` measures the release velocity in
screens per second. Below `flingThreshold = 1.2` it runs the `SpringSimulation`
as before; at or above it, it drives an `AlignmentRay` with
`FrictionSimulation(0.135, 0, speed)`, which carries the card off screen and
slows to a stop. A "Bring the card back" button resets it. Unit-tested in
*"fling: friction carries a hard fling at least half a screen"*.

### 2 · Circular theme reveal — **done**

`ThemeRevealDemo` in `lib/demos/stretch_demos.dart`. `onTapDown` stores the
local tap point, an `AnimationController` runs 0 → 1 over 700 ms, and a
`ClipPath` with a `CustomClipper<Path>` grows a circle of
`value × maxRadius` around that point over a panel built with the *other*
brightness. When the status reaches `completed` the app-wide
`themeMode` `ValueNotifier` is flipped and the clip is dropped, so the rest of
the app is already in the new theme when you navigate back.

### 3 · Implicit-only staggered — **done**

`ImplicitStaggeredDemo` in `lib/demos/stretch_demos.dart`. `AnimatedOpacity` →
`onEnd` → width on an `AnimatedContainer` → `onEnd` → radius → `onEnd` →
colour, with a single `_step` counter deciding every end value.

**Which version is easier to change?** The `Interval` version, clearly. In the
staggered demo all four timings sit in one block of four `Interval`s, so
overlapping two steps or reordering them is a one-line edit and the total
duration stays `const Duration(seconds: 2)`. In the implicit version the timing
is spread over four `duration:` fields and four `onEnd:` callbacks; steps can
only ever be strictly sequential (an `onEnd` fires *after* the previous step),
the total length is whatever the four durations happen to add up to, and
reversing the sequence means rewriting the `_step` ladder. The implicit version
is easier only for the two-step case — one widget, no controller, no `dispose`.

### 4 · Frame budget — **not done**

This one needs a DevTools performance recording on a real device, which is not
something I can commit as a number. What the goal asks for in code *is* in
place: the wave `CustomPaint` in `lib/demos/custom_demo.dart` is wrapped in a
`RepaintBoundary`, so its 60-per-second repaint no longer dirties the rest of
the `ListView`. To finish the goal: run `flutter run --profile`, open DevTools →
Performance, record ten seconds of the Custom demo, read the average build and
raster times per frame, then remove the `RepaintBoundary` and record again.

---

## Part 6 — Firebase

Individual work: it needs a Firebase project created with my own Google
account, so it lives in `lab13/firebase_check` with its own `README.md` listing
the exact commands, and the two checkpoint screenshots go in
`lab13/screenshots/`. `lib/firebase_options.dart` is generated by
`flutterfire configure` and is deliberately not committed — grading rule 7 scores
a shared Firebase project or options file as zero for both students.

---

## One note on the toolchain

Flutter 3.50 marks `package:flutter/material.dart` as deprecated in favour of
`package:material_ui/material_ui.dart`. The lab sheet samples use
`package:flutter/material.dart`, and that import works on every Flutter 3.x
while `material_ui` only exists from 3.47 on, so the whole app keeps the lab's
import and `analysis_options.yaml` silences that one deprecation with a comment
explaining why. Nothing else is silenced: `flutter analyze` reports no issues.
