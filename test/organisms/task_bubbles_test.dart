import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';
import '../helpers/painted_color.dart';

TaskBubbleView _task(String id, {int days = 3, String? name}) => TaskBubbleView(
  id: id,
  name: name ?? 'Task $id',
  ageLabel: '$days days',
  semanticLabel: '${name ?? 'Task $id'}, waiting $days days',
  daysWaiting: days,
);

List<TaskBubbleView> _three() => [
  _task('a', days: 14),
  _task('b', days: 7),
  _task('c', days: 1),
];

Widget _bubbles(
  List<TaskBubbleView> items, {
  ValueChanged<String>? onTap,
  ValueChanged<bool>? onCannotFit,
  double width = hostWidth,
  bool enabled = true,
}) => TaskBubbles(
  items: items,
  caption: 'Bigger bubbles have waited longer',
  width: width,
  onTap: enabled ? (onTap ?? (_) {}) : null,
  onCannotFit: onCannotFit,
);

Widget _reduced(Widget child) =>
    AppAccessibilityScope(reduceMotion: true, child: child);

Finder _bubble(String id) => find.byKey(Key('task.bubble.$id'));

Offset _centre(WidgetTester tester, String id) => tester.getCenter(_bubble(id));

/// The scale and opacity the organism gives the bubble [id].
double _scaleOf(WidgetTester tester, String id) => tester
    .widget<Transform>(
      find.ancestor(of: _bubble(id), matching: find.byType(Transform)).first,
    )
    .transform
    .entry(0, 0);

double _opacityOf(WidgetTester tester, String id) => tester
    .widget<Opacity>(
      find.ancestor(of: _bubble(id), matching: find.byType(Opacity)).first,
    )
    .opacity;

List<Object?> _recordHaptics(WidgetTester tester) {
  final haptics = <Object?>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return haptics;
}

/// Runs [body] on a screen tall enough for every bubble and the caption.
void _testTall(String description, WidgetTesterCallback body) =>
    testWidgets(description, (tester) async {
      addTearDown(tester.view.reset);
      tester.view.physicalSize =
          const Size(800, 1600) * tester.view.devicePixelRatio;
      await body(tester);
    });

void main() {
  group('diameterOf', () {
    test('maps the days waited to bubble-min..bubble-max, clamped', () {
      expect(TaskBubbles.diameterOf(0), AppSizes.bubbleMin);
      expect(
        TaskBubbles.diameterOf(7),
        (AppSizes.bubbleMin + AppSizes.bubbleMax) / 2,
      );
      expect(TaskBubbles.diameterOf(14), AppSizes.bubbleMax);
      expect(TaskBubbles.diameterOf(30), AppSizes.bubbleMax);
      expect(TaskBubbles.diameterOf(-1), AppSizes.bubbleMin);
    });
  });

  test('holds at most five bubbles', () {
    expect(
      () => TaskBubbles(
        items: [for (var i = 0; i < 6; i++) _task('$i')],
        caption: 'c',
        width: hostWidth,
      ),
      throwsAssertionError,
    );
  });

  _testTall('rejects duplicate ids', (tester) async {
    await tester.pumpWidget(host(_bubbles([_task('a'), _task('a')])));

    expect(tester.takeException(), isA<AssertionError>());
  });

  _testTall('draws each bubble at its size, inside the width, with the '
      'caption under them', (tester) async {
    await tester.pumpWidget(host(_bubbles(_three())));

    expect(tester.getSize(_bubble('a')).width, AppSizes.bubbleMax);
    expect(tester.getSize(_bubble('c')).width, TaskBubbles.diameterOf(1));
    final box = tester.getRect(find.byType(TaskBubbles));
    for (final id in ['a', 'b', 'c']) {
      final rect = tester.getRect(_bubble(id));
      expect(rect.left, greaterThanOrEqualTo(box.left - 0.5));
      expect(rect.right, lessThanOrEqualTo(box.right + 0.5));
      expect(
        rect.bottom,
        lessThan(tester.getTopLeft(find.text(_captionText)).dy),
      );
    }
  });

  _testTall('one to five bubbles of any size fill the box from top to '
      'bottom, with no overlap', (tester) async {
    const mixes = [
      [0, 0, 0, 0, 0],
      [14, 14, 14, 14, 14],
      [14, 1, 7, 0, 10],
      [0, 3, 14, 5, 12],
    ];
    for (final days in mixes) {
      for (var count = 1; count <= days.length; count++) {
        final reason = '${days.take(count).toList()}';
        await tester.pumpWidget(host(const SizedBox()));
        await tester.pumpWidget(
          host(
            _bubbles([
              for (var i = 0; i < count; i++) _task('$i', days: days[i]),
            ]),
          ),
        );

        final box = tester.getRect(find.byType(TaskBubbles));
        final rects = [
          for (var i = 0; i < count; i++) tester.getRect(_bubble('$i')),
        ];
        expect(
          rects.map((r) => r.top).reduce(math.min),
          closeTo(box.top, 0.01),
          reason: reason,
        );
        expect(
          rects.map((r) => r.bottom).reduce(math.max),
          closeTo(
            tester.getTopLeft(find.text(_captionText)).dy - AppSpacing.md,
            0.01,
          ),
          reason: reason,
        );
        for (var i = 0; i < count; i++) {
          expect(rects[i].left, greaterThanOrEqualTo(box.left - 0.01));
          expect(rects[i].right, lessThanOrEqualTo(box.right + 0.01));
          for (var j = i + 1; j < count; j++) {
            expect(
              (rects[i].center - rects[j].center).distance,
              greaterThanOrEqualTo((rects[i].width + rects[j].width) / 2 - 0.1),
              reason: reason,
            );
          }
        }
      }
    }
  });

  _testTall('the age words are drawn inside their bubble', (tester) async {
    await tester.pumpWidget(host(_bubbles(_three())));

    expect(
      find.descendant(of: _bubble('a'), matching: find.text('14 days')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _bubble('c'), matching: find.text('1 days')),
      findsOneWidget,
    );
  });

  _testTall('a long name stops at two lines; the label holds all of it', (
    tester,
  ) async {
    const long =
        'Take the recycling down and rinse the glass jars before Thursday';
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(_bubbles([_task('a', name: long)])));

    final name = tester.widget<Text>(find.text(long));
    expect(name.maxLines, 2);
    expect(name.overflow, TextOverflow.ellipsis);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Task a|^Take'))),
      matchesSemantics(
        label: '$long, waiting 3 days',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  _testTall('paints an ember-soft fill inside an ember-edge rim, light and '
      'night', (tester) async {
    for (final theme in [CompappTheme.light, CompappTheme.dark]) {
      final colors = theme.extension<AppColors>()!;
      await tester.pumpWidget(host(_bubbles([_task('a')]), theme: theme));
      await tester.pumpAndSettle();
      final rect = tester
          .getRect(_bubble('a'))
          .shift(-tester.getTopLeft(find.byKey(hostBoundaryKey)));

      expect(
        await paintedColorAt(
          tester,
          hostBoundaryKey,
          Offset(rect.left + AppSizes.borderEmphasis / 2, rect.center.dy),
        ),
        colors.emberEdge,
      );
      expect(
        await paintedColorAt(
          tester,
          hostBoundaryKey,
          Offset(rect.left + rect.width / 10, rect.center.dy),
        ),
        colors.emberSoft,
      );
      final name = tester.widget<Text>(find.text('Task a'));
      expect(name.style?.color, colors.emberInk);
    }
  });

  group('tap', () {
    _testTall('reports the task and leaves every bubble as it was, with no '
        'haptic', (tester) async {
      final haptics = _recordHaptics(tester);
      final tapped = <String>[];
      await tester.pumpWidget(host(_bubbles(_three(), onTap: tapped.add)));
      Map<String, Rect> rects() => {
        for (final id in ['a', 'b', 'c']) id: tester.getRect(_bubble(id)),
      };
      final before = rects();

      await tester.tap(_bubble('b'));
      await tester.pumpAndSettle();
      expect(tapped, ['b']);
      expect(rects(), before);
      expect(_opacityOf(tester, 'b'), 1);
      expect(_scaleOf(tester, 'b'), 1);
      expect(haptics, isEmpty);

      await tester.tap(_bubble('b'));
      await tester.pumpAndSettle();
      expect(tapped, ['b', 'b'], reason: 'the bubble stays live');
    });

    _testTall('a screen reader tap reports the task', (tester) async {
      final handle = tester.ensureSemantics();
      final tapped = <String>[];
      await tester.pumpWidget(host(_bubbles(_three(), onTap: tapped.add)));

      tester.semantics.tap(find.semantics.byLabel('Task a, waiting 14 days'));
      await tester.pumpAndSettle();

      expect(tapped, ['a']);
      expect(_bubble('a'), findsOneWidget);
      handle.dispose();
    });

    _testTall('a null onTap disables the bubbles', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_bubbles(_three(), enabled: false)));

      await tester.tap(_bubble('a'));
      await tester.pumpAndSettle();
      final data = tester
          .getSemantics(find.bySemanticsLabel(RegExp('^Task a')))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      handle.dispose();
    });
  });

  group('changes', () {
    _testTall('once the list drops a task, the others re-pack on a spring', (
      tester,
    ) async {
      await tester.pumpWidget(host(_bubbles(_three())));
      final before = _centre(tester, 'b');

      await tester.pumpWidget(host(_bubbles(_three().sublist(1))));
      expect(_bubble('a'), findsNothing);
      await tester.pump(const Duration(milliseconds: 50));
      final during = _centre(tester, 'b');
      await tester.pumpAndSettle();
      final after = _centre(tester, 'b');

      expect(after, isNot(before));
      expect(during, isNot(after), reason: 'it moves, it does not jump');
    });

    _testTall('a new bubble appears from motion.pop-from-scale', (
      tester,
    ) async {
      await tester.pumpWidget(host(_bubbles(_three().sublist(1))));

      await tester.pumpWidget(host(_bubbles(_three())));
      expect(_scaleOf(tester, 'a'), AppMotion.popFromScale);
      await tester.pumpAndSettle();
      expect(_scaleOf(tester, 'a'), closeTo(1, 0.001));
      expect(_opacityOf(tester, 'a'), closeTo(1, 0.001));
    });

    _testTall('leaving the screen while a new bubble appears leaks nothing', (
      tester,
    ) async {
      await tester.pumpWidget(host(_bubbles(_three().sublist(1))));
      await tester.pumpWidget(host(_bubbles(_three())));
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(host(const SizedBox()));
      await tester.pumpAndSettle();
    });
  });

  group('reduce motion', () {
    _testTall('the others jump to their new places', (tester) async {
      await tester.pumpWidget(host(_reduced(_bubbles(_three()))));

      await tester.pumpWidget(host(_reduced(_bubbles(_three().sublist(1)))));
      final first = _centre(tester, 'b');
      await tester.pumpAndSettle();

      expect(_centre(tester, 'b'), first);
    });

    _testTall('a new bubble fades in over 150 ms', (tester) async {
      await tester.pumpWidget(host(_reduced(_bubbles(_three().sublist(1)))));

      await tester.pumpWidget(host(_reduced(_bubbles(_three()))));
      await tester.pump(AppMotion.reducedFade ~/ 2);
      expect(_scaleOf(tester, 'a'), 1);
      expect(_opacityOf(tester, 'a'), closeTo(0.5, 0.1));
      await tester.pump(AppMotion.reducedFade);
      expect(_opacityOf(tester, 'a'), 1);
    });
  });

  group('cannot fit', () {
    _testTall('from text scale 1.5 only the caption shows, reported once '
        'after the frame', (tester) async {
      final reports = <bool>[];
      await tester.pumpWidget(
        host(_bubbles(_three(), onCannotFit: reports.add), textScale: 1.49),
      );
      expect(reports, isEmpty);
      expect(_bubble('a'), findsOneWidget);

      await tester.pumpWidget(
        host(_bubbles(_three(), onCannotFit: reports.add), textScale: 1.5),
      );
      expect(reports, [true]);
      expect(_bubble('a'), findsNothing);
      expect(find.text(_captionText), findsOneWidget);

      await tester.pumpWidget(
        host(_bubbles(_three(), onCannotFit: reports.add), textScale: 1.51),
      );
      expect(reports, [true]);
      expect(_bubble('a'), findsNothing);

      await tester.pumpWidget(
        host(_bubbles(_three(), onCannotFit: reports.add), textScale: 2),
      );
      expect(reports, [true]);

      await tester.pumpWidget(
        host(_bubbles(_three(), onCannotFit: reports.add)),
      );
      expect(reports, [true, false]);
      expect(_bubble('a'), findsOneWidget);
    });

    _testTall('a bubble wider than the width cannot fit', (tester) async {
      final reports = <bool>[];
      await tester.pumpWidget(
        host(
          _bubbles(
            _three(),
            width: AppSizes.bubbleMax - 1,
            onCannotFit: reports.add,
          ),
        ),
      );

      expect(reports, [true]);
      expect(_bubble('a'), findsNothing);
    });

    _testTall('reports after the frame, never while it builds', (tester) async {
      final phases = <SchedulerPhase>[];
      await tester.pumpWidget(
        host(
          _bubbles(
            _three(),
            onCannotFit: (_) =>
                phases.add(SchedulerBinding.instance.schedulerPhase),
          ),
          textScale: 2,
        ),
      );

      expect(phases, [SchedulerPhase.postFrameCallbacks]);
    });
  });
}

const _captionText = 'Bigger bubbles have waited longer';
