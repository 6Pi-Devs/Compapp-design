import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const Key _target = Key('target');

Widget _host({bool enabled = true, bool reduceMotion = false}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: PressFeedback(
          enabled: enabled,
          child: const ColoredBox(
            key: _target,
            color: Color(0xFF000000),
            child: SizedBox.square(dimension: 100),
          ),
        ),
      ),
    ),
  );
}

/// The scale the feedback draws its child at.
double _scale(WidgetTester tester) {
  final transform = tester.widget<Transform>(
    find.descendant(
      of: find.byType(PressFeedback),
      matching: find.byType(Transform),
    ),
  );
  // Transform.scale leaves z at 1, so read the x scale.
  return transform.transform.storage[0];
}

double _opacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(
        of: find.byType(PressFeedback),
        matching: find.byType(Opacity),
      ),
    )
    .opacity;

void main() {
  testWidgets('rests at full size', (tester) async {
    await tester.pumpWidget(_host());

    expect(_scale(tester), 1);
  });

  testWidgets('a press scales to the press scale and springs back past rest', (
    tester,
  ) async {
    await tester.pumpWidget(_host());

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_target)),
    );
    await tester.pumpAndSettle();
    expect(_scale(tester), closeTo(AppMotion.pressScale, 0.001));

    await gesture.up();
    var largest = 0.0;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      final scale = _scale(tester);
      if (scale > largest) largest = scale;
    }
    await tester.pumpAndSettle();
    expect(largest, greaterThan(1), reason: 'the spring overshoots rest');
    expect(_scale(tester), closeTo(1, 0.001));
  });

  testWidgets('a cancelled press springs back too', (tester) async {
    await tester.pumpWidget(_host());

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_target)),
    );
    await tester.pumpAndSettle();
    await gesture.cancel();
    await tester.pumpAndSettle();

    expect(_scale(tester), closeTo(1, 0.001));
  });

  testWidgets('a disabled control does not react to a press', (tester) async {
    await tester.pumpWidget(_host(enabled: false));

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_target)),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(_scale(tester), 1);
    await gesture.up();
  });

  testWidgets('disabling it while pressed brings it back to rest', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_target)),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(_host(enabled: false));
    await tester.pumpAndSettle();

    expect(_scale(tester), closeTo(1, 0.001));
    await gesture.up();
  });

  testWidgets('with reduce motion the opacity dips over 100 ms instead of a '
      'scale', (tester) async {
    await tester.pumpWidget(_host(reduceMotion: true));

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_target)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      _opacity(tester),
      inExclusiveRange(AppMotion.pressReducedOpacity, 1),
      reason: 'half way through the fade',
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacity(tester), closeTo(AppMotion.pressReducedOpacity, 0.001));
    expect(
      find.descendant(
        of: find.byType(PressFeedback),
        matching: find.byType(Transform),
      ),
      findsNothing,
    );

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    expect(_opacity(tester), 1);
  });
}
