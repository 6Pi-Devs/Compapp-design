import 'dart:io';

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/spring_motion.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps a tree with or without reduce motion and returns its context.
Future<BuildContext> _context(
  WidgetTester tester, {
  required bool reduceMotion,
}) async {
  late BuildContext context;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Builder(
        builder: (inner) {
          context = inner;
          return const SizedBox();
        },
      ),
    ),
  );
  return context;
}

/// Runs [spring] from 0 to 1 and records the value of every frame, 1 ms
/// apart, until the controller stops.
Future<(List<double>, Duration)> _run(
  WidgetTester tester,
  AnimationController controller,
  AppSpring spring, {
  required bool reduceMotion,
}) async {
  final context = await _context(tester, reduceMotion: reduceMotion);
  final values = <double>[];
  var elapsed = Duration.zero;
  final done = SpringMotion.animateTo(context, controller, 1, spring: spring);
  var finished = false;
  done.whenCompleteOrCancel(() => finished = true);
  await tester.pump();
  while (controller.isAnimating) {
    await tester.pump(const Duration(milliseconds: 1));
    elapsed += const Duration(milliseconds: 1);
    values.add(controller.value);
  }
  await tester.pump();
  expect(finished, isTrue);
  return (values, elapsed);
}

void main() {
  late AnimationController controller;

  setUp(() => controller = AnimationController.unbounded(vsync: _vsync));
  tearDown(() => controller.dispose());

  testWidgets('without reduce motion the spring overshoots and settles', (
    tester,
  ) async {
    final (values, _) = await _run(
      tester,
      controller,
      AppMotion.toggleSpring,
      reduceMotion: false,
    );

    expect(values.reduce((a, b) => a > b ? a : b), greaterThan(1));
    expect(controller.value, closeTo(1, 0.01));
  });

  testWidgets('with reduce motion a fade spring runs its fade and never '
      'overshoots', (tester) async {
    final (values, elapsed) = await _run(
      tester,
      controller,
      AppMotion.toggleSpring,
      reduceMotion: true,
    );

    expect(elapsed, AppMotion.reducedFade);
    expect(values.every((value) => value <= 1), isTrue);
    for (var i = 1; i < values.length; i++) {
      expect(values[i], greaterThanOrEqualTo(values[i - 1]));
    }
    expect(controller.value, 1);
  });

  testWidgets('with reduce motion the press spring runs its own fade', (
    tester,
  ) async {
    final (_, elapsed) = await _run(
      tester,
      controller,
      AppMotion.pressSpring,
      reduceMotion: true,
    );

    expect(elapsed, AppMotion.pressSpring.reduced.duration);
    expect(controller.value, 1);
  });

  testWidgets('with reduce motion a spring reduced to none jumps', (
    tester,
  ) async {
    final context = await _context(tester, reduceMotion: true);

    final done = SpringMotion.animateTo(
      context,
      controller,
      1,
      spring: AppMotion.glideSpring,
    );

    expect(controller.value, 1);
    expect(controller.isAnimating, isFalse);
    await expectLater(done, completes);
  });

  testWidgets('the fade keeps its length when the platform disables '
      'animations', (tester) async {
    final bounded = AnimationController(vsync: _vsync);
    addTearDown(bounded.dispose);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final (_, elapsed) = await _run(
      tester,
      bounded,
      AppMotion.toggleSpring,
      reduceMotion: true,
    );

    expect(elapsed, AppMotion.reducedFade);
  });

  test('components run springs only through SpringMotion', () {
    final offenders = [
      for (final level in ['atoms', 'molecules', 'organisms', 'templates'])
        ...Directory('lib/src/$level')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))
            .where((file) {
              final source = file.readAsStringSync();
              return source.contains('SpringSimulation') ||
                  source.contains('animateWith(');
            })
            .map((file) => file.path),
    ];

    expect(offenders, isEmpty);
  });
}

const TickerProvider _vsync = TestVSync();
