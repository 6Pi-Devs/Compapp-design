import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/contrast.dart';
import '../helpers/host.dart';
import '../helpers/painted_color.dart';

const _label = 'Step 2 of 4';
const _width = 200.0;

AppStepProgress _bar({int step = 2, int stepCount = 4}) =>
    AppStepProgress(step: step, stepCount: stepCount, semanticLabel: _label);

Widget _hosted(
  Widget child, {
  ThemeData? theme,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) => host(
  child,
  theme: theme,
  textScale: textScale,
  direction: direction,
  width: _width,
);

/// The colour painted in the middle of segment [index] (0-based) of a bar of
/// [count] segments in [_width].
Future<Color> _segment(WidgetTester tester, int index, int count) {
  const padding = AppSpacing.xs;
  const gap = AppSizes.stepSegment;
  final segment = (_width - 2 * padding - gap * (count - 1)) / count;
  final x = padding + index * (segment + gap) + segment / 2;
  return paintedColorAt(
    tester,
    hostBoundaryKey,
    Offset(x, AppSizes.stepSegment / 2),
  );
}

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('look', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      testWidgets('segments up to the step are iris, the rest the track '
          '($name)', (tester) async {
        for (final (step, count) in const [(1, 4), (2, 4), (4, 4), (3, 5)]) {
          await tester.pumpWidget(
            _hosted(
              _bar(step: step, stepCount: count),
              theme: theme,
            ),
          );

          for (var i = 0; i < count; i++) {
            expect(
              await _segment(tester, i, count),
              isSameColorAs(
                i < step ? scheme.primary : scheme.surfaceContainerHigh,
              ),
              reason: 'step $step of $count, segment ${i + 1}',
            );
          }
        }
      });

      test('the filled segment keeps 3:1 on the track ($name)', () {
        expectContrast(
          {'iris/track': (scheme.primary, scheme.surfaceContainerHigh)},
          minimum: 3,
          reason: name,
        );
      });
    }

    testWidgets('is 6 tall, inset by 4, with 6 between equal segments', (
      tester,
    ) async {
      await tester.pumpWidget(_hosted(_bar()));

      expect(
        tester.getSize(find.byType(AppStepProgress)),
        const Size(_width, 6),
      );
      final segments = find.descendant(
        of: find.byType(AppStepProgress),
        matching: find.byType(DecoratedBox),
      );
      expect(segments, findsNWidgets(4));
      final rects = [
        for (var i = 0; i < 4; i++) tester.getRect(segments.at(i)),
      ];
      expect(
        rects.first.left - tester.getTopLeft(find.byType(AppStepProgress)).dx,
        4,
      );
      for (var i = 1; i < 4; i++) {
        expect(rects[i].left - rects[i - 1].right, 6);
        expect(rects[i].width, closeTo(rects.first.width, 0.001));
      }
      final decoration =
          tester.widget<DecoratedBox>(segments.first).decoration
              as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(3));
    });

    testWidgets('keeps its height at text scale 2.0', (tester) async {
      await tester.pumpWidget(_hosted(_bar(), textScale: 2));

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(AppStepProgress)),
        const Size(_width, 6),
      );
    });

    testWidgets('a single step is one full segment', (tester) async {
      await tester.pumpWidget(_hosted(_bar(step: 1, stepCount: 1)));

      expect(
        await _segment(tester, 0, 1),
        isSameColorAs(CompappTheme.light.colorScheme.primary),
      );
    });
  });

  group('right to left', () {
    testWidgets('fills from the right, the start edge', (tester) async {
      final scheme = CompappTheme.light.colorScheme;
      await tester.pumpWidget(
        _hosted(_bar(step: 1), direction: TextDirection.rtl),
      );

      final first = tester.getRect(
        find
            .descendant(
              of: find.byType(AppStepProgress),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(first.right, greaterThan(_width / 2));
      expect(
        (tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byType(AppStepProgress),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color,
        scheme.primary,
      );
    });
  });

  group('semantics', () {
    testWidgets('is one node named by its label with the progress as value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_hosted(_bar(step: 3)));

      final node = tester.getSemantics(find.byType(AppStepProgress));
      final data = node.getSemanticsData();
      expect(data.label, _label);
      expect(data.value, '3/4');
      expect(node.hasChildren, isFalse);
      expect(semanticsLabels(tester), [_label]);
      handle.dispose();
    });
  });

  group('asserts', () {
    test('a step out of range fails, it is not clamped', () {
      for (final (step, count) in const [(0, 4), (5, 4), (-1, 4), (1, 0)]) {
        expect(
          () => AppStepProgress(
            step: step,
            stepCount: count,
            semanticLabel: _label,
          ),
          throwsAssertionError,
          reason: 'step $step of $count',
        );
      }
    });

    test('needs a spoken label', () {
      expect(
        () => AppStepProgress(step: 1, stepCount: 2, semanticLabel: ''),
        throwsAssertionError,
      );
    });
  });
}
