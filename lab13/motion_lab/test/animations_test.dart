import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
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
}
