import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/tween_demo.dart';
import 'package:motion_lab/main.dart';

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

  testWidgets('list: Item 4 is inserted and then removed', (tester) async {
    await tester.pumpWidget(_app(const AnimatedListDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();

    expect(find.text('Item 4'), findsNothing);
  });

  testWidgets('shopping list: clears out and takes a new item afterwards', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const ShoppingListScreen()));
    expect(find.text('3 items'), findsOneWidget);

    await tester.tap(find.text('Clear all'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    expect(find.text('Nothing to buy yet.'), findsOneWidget);
    expect(find.text('0 items'), findsOneWidget);

    // The AnimatedList stays mounted while the list is empty, so insertItem
    // still has a state to talk to.
    await tester.enterText(find.byType(TextField), 'Coffee');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
  });

  testWidgets('hero: tapping the first box opens the box-0 detail', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const HeroDemo()));

    await tester.tap(find.text('Box 0'));
    await tester.pumpAndSettle();

    expect(find.text('box-0'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'box-0'), findsOneWidget);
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

  testWidgets('home: the list offers all ten demos', (tester) async {
    await tester.pumpWidget(const MotionLabApp());

    expect(HomeScreen.demos.length, 10);
    expect(find.text('1 · Tween'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('10 · Animated list'), 200);
    expect(find.text('10 · Animated list'), findsOneWidget);

    await tester.tap(find.text('10 · Animated list'));
    await tester.pumpAndSettle();
    expect(find.byType(AnimatedListDemo), findsOneWidget);
  });
}
