import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/tween_demo.dart';

Widget _app(Widget home) => MaterialApp(home: home);

void main() {

  testWidgets('implicit: the box is mid-flight at 300 ms and 220 wide at rest', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const ImplicitDemo()));
    expect(tester.getSize(find.byKey(const ValueKey('box'))).width, 100);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump(); // start the animation
    await tester.pump(const Duration(milliseconds: 300));

    final midWidth = tester.getSize(find.byKey(const ValueKey('box'))).width;
    expect(midWidth, greaterThan(100));
    expect(midWidth, lessThan(220));

    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('box'))).width, 220);
  });

  testWidgets('implicit: the FadeTransition inside AnimatedOpacity reaches 1.0', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const ImplicitDemo()));

    FadeTransition fade() => tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      ),
    );

    expect(fade().opacity.value, closeTo(0.2, 0.001));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(fade().opacity.value, 1.0);
  });

  testWidgets('tween: the curve picker changes the curve', (tester) async {
    await tester.pumpWidget(_app(const TweenDemo()));

    await tester.tap(find.byType(DropdownButton<Curve>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('bounceOut').last);
    await tester.pumpAndSettle();

    final picker = tester.widget<DropdownButton<Curve>>(
      find.byType(DropdownButton<Curve>),
    );
    expect(picker.value, Curves.bounceOut);
    expect(tweenCurves.length, 5);
  });

  testWidgets('explicit: one second into a two second run it reads 50 %', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('staggered: the container settles at 200 wide', (tester) async {
    await tester.pumpWidget(_app(const StaggeredDemo()));
    expect(tester.getSize(find.byKey(const ValueKey('staggered-box'))).width, 50);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const ValueKey('staggered-box'))).width,
      200,
    );
  });

  test('fling: friction carries a hard fling at least half a screen', () {
    expect(flingSimulation(flingThreshold).finalX, greaterThan(0.5));
    expect(
      flingSimulation(3).finalX,
      greaterThan(flingSimulation(1.5).finalX),
    );
    // The ray starts where the drag ended and runs along the fling.
    const ray = AlignmentRay(Alignment.center, Alignment(2, 0));
    expect(ray.transform(0), Alignment.center);
    expect(ray.transform(0.5).x, 1.0);
  });
}
