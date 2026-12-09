import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bar_host.dart';
import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';

Widget _tile({VoidCallback? onTap = _noop, String label = 'Washing machine'}) =>
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 114,
        child: AppTypeTile(label: label, icon: AppIcons.washer, onTap: onTap),
      ),
    );

void _noop() {}

final Finder _button = find.byType(TextButton);
final Finder _glyph = find.byKey(const Key('typeTile.glyph'));

BoxDecoration _clay(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .ancestor(of: _button, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

void main() {
  group('taps', () {
    testWidgets('reports a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(barHost(_tile(onTap: () => taps++)));

      await tester.tap(find.byType(AppTypeTile));
      expect(taps, 1);
    });

    testWidgets('Enter and Space activate it once focused', (tester) async {
      var taps = 0;
      await tester.pumpWidget(barHost(_tile(onTap: () => taps++)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(taps, 2);
    });

    testWidgets('a null onTap disables it', (tester) async {
      await tester.pumpWidget(barHost(_tile(onTap: null)));

      expect(tester.widget<TextButton>(_button).onPressed, isNull);
      await tester.tap(find.byType(AppTypeTile), warnIfMissed: false);
    });
  });

  group('look', () {
    testWidgets('a Clay tile at least 92 tall with radius 28', (tester) async {
      await tester.pumpWidget(barHost(_tile()));

      final clay = _clay(tester);
      expect(clay.color, CompappTheme.light.colorScheme.surface);
      expect(clay.boxShadow, AppShadows.clay);
      expect(
        clay.borderRadius,
        const BorderRadius.all(Radius.circular(AppRadius.typeTile)),
      );
      expect(
        tester.getSize(find.byType(AppTypeTile)).height,
        greaterThanOrEqualTo(AppSizes.typeTile),
      );
      expect(tester.getSize(find.byType(AppTypeTile)).width, 114);
    });

    testWidgets('the glyph sits on a 40 iris-soft plate over the 13 px label', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_tile()));
      final scheme = CompappTheme.light.colorScheme;

      expect(tester.getSize(_glyph), const Size.square(40));
      final plate =
          tester.widget<DecoratedBox>(_glyph).decoration as BoxDecoration;
      expect(plate.color, scheme.primaryContainer);
      expect(plate.shape, BoxShape.circle);
      final label = tester.widget<Text>(find.text('Washing machine'));
      expect(label.style!.fontSize, 13);
      expect(label.style!.fontWeight, FontWeight.w700);
      expect(label.style!.color, scheme.onSurface);
      expect(
        tester.getRect(_glyph).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Washing machine')).top),
      );
    });

    testWidgets('disabled is sunken with a muted label', (tester) async {
      await tester.pumpWidget(barHost(_tile(onTap: null)));
      final scheme = CompappTheme.light.colorScheme;

      final clay = _clay(tester);
      expect(clay.color, scheme.surfaceContainerHigh);
      expect(clay.boxShadow, isNull);
      expect(
        tester.widget<Text>(find.text('Washing machine')).style!.color,
        scheme.onSurfaceVariant,
      );
    });
  });

  group('semantics', () {
    testWidgets('one focusable button named by its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_tile()));

      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: 'Washing machine',
          isButton: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(labeledNodes(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('disabled keeps its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_tile(onTap: null)));

      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: 'Washing machine',
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('passes the Flutter tap target guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_tile()));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      test('label and glyph ($name)', () {
        final scheme = theme.colorScheme;
        final colors = theme.extension<AppColors>()!;
        expectContrast(
          {
            'label/clay': (scheme.onSurface, scheme.surface),
            'disabled/sunken': (
              scheme.onSurfaceVariant,
              scheme.surfaceContainerHigh,
            ),
          },
          minimum: 4.5,
          reason: name,
        );
        expectContrast(
          {'glyph/plate': (colors.irisDeep, scheme.primaryContainer)},
          minimum: 3,
          reason: name,
        );
      });
    }
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    testWidgets('wraps and grows without overflow', (tester) async {
      await tester.pumpWidget(barHost(_tile(), textScale: 2));

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(AppTypeTile)).height,
        greaterThan(AppSizes.typeTile),
      );
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Washing machine'))
            .didExceedMaxLines,
        isFalse,
      );
    });
  });
}
