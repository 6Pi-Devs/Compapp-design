import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/empty_illustration.dart';
import 'package:compapp_design/src/foundation/empty_illustration_painter.dart';
import 'package:compapp_design/src/foundation/empty_illustration_palette.dart';
import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/foundation/illustration_tone.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _size = Size(AppSizes.illustrationWidth, AppSizes.illustrationHeight);

EmptyIllustrationPalette _palette([ThemeData? theme]) {
  final t = theme ?? CompappTheme.light;
  return EmptyIllustrationPalette.of(t.colorScheme, t.extension<AppColors>()!);
}

List<RecordedInvocation> _record(EmptyIllustration illustration) {
  final canvas = TestRecordingCanvas();
  EmptyIllustrationPainter(
    illustration: illustration,
    palette: _palette(),
  ).paint(canvas, _size);
  return canvas.invocations;
}

/// Whether two colours match within the 8 bits a [Paint] keeps.
bool _same(Color a, Color b) =>
    (a.a - b.a).abs() < 0.005 &&
    (a.r - b.r).abs() < 0.005 &&
    (a.g - b.g).abs() < 0.005 &&
    (a.b - b.b).abs() < 0.005;

Matcher _like(Color color) =>
    predicate<Color>((c) => _same(c, color), 'like $color');

List<(Path, Paint)> _paths(List<RecordedInvocation> calls) => [
  for (final call in calls)
    if (call.invocation.memberName == #drawPath)
      (
        call.invocation.positionalArguments[0] as Path,
        call.invocation.positionalArguments[1] as Paint,
      ),
];

void main() {
  group('EmptyIllustrationPainter', () {
    test('fills the faces of a missing box and outlines them in iris '
        'dashes', () {
      final palette = _palette();
      final paths = _paths(_record(EmptyIllustration.items));
      final fills = [
        for (final (_, paint) in paths)
          if (paint.style == PaintingStyle.fill) paint.color,
      ];
      final strokes = [
        for (final (path, paint) in paths)
          if (paint.style == PaintingStyle.stroke) (path, paint),
      ];

      for (final face in [palette.front, palette.side, palette.top]) {
        expect(fills.where((c) => _same(c, face)), hasLength(2));
      }
      expect(fills, contains(_like(palette.tones[IllustrationTone.sky]!)));
      expect(fills, contains(_like(palette.tones[IllustrationTone.peach]!)));

      final dashes = [
        for (final (path, paint) in strokes)
          if ((paint.strokeWidth - AppSizes.illustrationStroke).abs() < 1e-6)
            path,
      ];
      expect(dashes.length, greaterThan(2 * 3 * 4), reason: 'dashed');
      for (final dash in dashes) {
        final length = dash.computeMetrics().fold<double>(
          0,
          (sum, m) => sum + m.length,
        );
        expect(length, lessThanOrEqualTo(AppSizes.wireDash + 1e-3));
      }
      for (final (_, paint) in strokes) {
        expect(_same(paint.color, palette.stroke), isTrue);
      }
    });

    test('paints furniture solid in the colours of the Glasshouse', () {
      final palette = _palette();
      final paths = _paths(_record(EmptyIllustration.rooms));
      final fills = [
        for (final (_, paint) in paths)
          if (paint.style == PaintingStyle.fill) paint.color,
      ];
      final bed = palette.house.furniture[FurnitureKind.bed]!;

      expect(fills, contains(_like(bed)));
      expect(fills, contains(_like(palette.house.front(bed))));
      expect(fills, contains(_like(palette.house.side(bed))));
      expect([
        for (final (_, paint) in paths)
          if (paint.style == PaintingStyle.stroke) paint.color,
      ], contains(_like(palette.house.edge)));
    });

    test('draws the glow first, a gradient with no blur', () {
      final calls = _record(EmptyIllustration.items);
      final first = calls.firstWhere(
        (c) => c.invocation.memberName == #drawCircle,
      );
      final paint = first.invocation.positionalArguments.last as Paint;

      expect(paint.shader, isNotNull);
      expect(paint.maskFilter, isNull);
      expect(
        calls.indexOf(first),
        lessThan(calls.indexWhere((c) => c.invocation.memberName == #drawPath)),
      );
      expect(
        calls.where((c) => c.invocation.memberName == #saveLayer),
        isEmpty,
      );
    });

    test('fits the scene inside its size', () {
      for (final illustration in AppEmptyIllustration.values) {
        final paths = _paths(_record(EmptyIllustration.of(illustration)));
        for (final (path, paint) in paths) {
          if ((paint.strokeWidth - AppSizes.illustrationStroke).abs() > 1e-6) {
            continue;
          }
          final bounds = path.getBounds();
          expect(
            (Offset.zero & _size).inflate(0.01).contains(bounds.topLeft) &&
                (Offset.zero & _size)
                    .inflate(0.01)
                    .contains(bounds.bottomRight),
            isTrue,
            reason: '${illustration.name}: $bounds',
          );
        }
      }
    });

    test('draws nothing in an empty size', () {
      final canvas = TestRecordingCanvas();
      EmptyIllustrationPainter(
        illustration: EmptyIllustration.items,
        palette: _palette(),
      ).paint(canvas, Size.zero);

      expect(canvas.invocations, isEmpty);
    });

    test('repaints only for another scene or palette', () {
      final painter = EmptyIllustrationPainter(
        illustration: EmptyIllustration.items,
        palette: _palette(),
      );

      expect(
        painter.shouldRepaint(
          EmptyIllustrationPainter(
            illustration: EmptyIllustration.items,
            palette: _palette(),
          ),
        ),
        isFalse,
      );
      expect(
        painter.shouldRepaint(
          EmptyIllustrationPainter(
            illustration: EmptyIllustration.tasks,
            palette: _palette(),
          ),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          EmptyIllustrationPainter(
            illustration: EmptyIllustration.items,
            palette: _palette(CompappTheme.dark),
          ),
        ),
        isTrue,
      );
    });
  });

  group('EmptyIllustrationPalette', () {
    test('derives every colour from the theme', () {
      for (final theme in [CompappTheme.light, CompappTheme.dark]) {
        final scheme = theme.colorScheme;
        final colors = theme.extension<AppColors>()!;
        final palette = _palette(theme);

        expect(palette.stroke, scheme.primary);
        expect(
          palette.top,
          scheme.surface.withValues(alpha: AppDecor.illustrationTop),
        );
        expect(
          palette.front,
          scheme.surface.withValues(alpha: AppDecor.illustrationFront),
        );
        expect(
          palette.side,
          scheme.primaryContainer.withValues(alpha: AppDecor.illustrationSide),
        );
        expect(
          palette.glow,
          colors.irisDeep.withValues(alpha: AppDecor.illustrationShadow),
        );
        expect(palette.tones, {
          IllustrationTone.sky: colors.foilSky,
          IllustrationTone.peach: colors.emberSoft,
          IllustrationTone.mint: colors.mintSoft,
          IllustrationTone.butter: colors.foilButter,
          IllustrationTone.iris: scheme.primaryContainer,
        });
      }
    });

    test('compares by value', () {
      expect(_palette(), _palette());
      expect(_palette().hashCode, _palette().hashCode);
      expect(_palette(), isNot(_palette(CompappTheme.dark)));
    });
  });
}
