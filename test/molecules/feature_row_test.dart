import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';

FeatureRow _row({
  String title = 'Unlimited homes',
  String description = 'Manage every home you share',
  AppIcons icon = AppIcons.home,
}) => FeatureRow(icon: icon, title: title, description: description);

Finder get _tile => find.byKey(const Key('feature.row.tile'));

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('look', () {
    for (final (name, theme) in themes) {
      testWidgets('an iris-soft circle of 40 holds the glyph in ink ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(host(_row(icon: AppIcons.oven), theme: theme));
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: _tile,
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration;
        final glyph = tester.widget<AppIcon>(find.byType(AppIcon));

        expect(tester.getSize(_tile), const Size.square(AppSizes.featureTile));
        expect(decoration.color, theme.colorScheme.primaryContainer);
        expect(decoration.borderRadius, AppRadius.orb(AppSizes.featureTile));
        expect(glyph.icon, AppIcons.oven);
        expect(glyph.color, theme.colorScheme.onSurface);
        expect(glyph.size, AppSizes.glyphNav);
      });

      testWidgets('the title is bold ink over a muted description ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(host(_row(), theme: theme));
        final title = tester.widget<Text>(find.text('Unlimited homes'));
        final description = tester.widget<Text>(
          find.text('Manage every home you share'),
        );

        expect(title.style?.fontSize, 15);
        expect(title.style?.fontWeight, FontWeight.w700);
        expect(title.style?.color, theme.colorScheme.onSurface);
        expect(description.style?.fontSize, 13);
        expect(description.style?.color, theme.colorScheme.onSurfaceVariant);
      });
    }

    testWidgets('the text sits beside the tile, under each other', (
      tester,
    ) async {
      await tester.pumpWidget(host(_row()));
      final title = tester.getRect(find.text('Unlimited homes'));
      final description = tester.getRect(
        find.text('Manage every home you share'),
      );

      expect(title.left - tester.getRect(_tile).right, AppSpacing.md);
      expect(description.left, title.left);
      expect(description.top, greaterThanOrEqualTo(title.bottom));
      expect(tester.getSize(find.byType(FeatureRow)).width, hostWidth);
    });
  });

  group('semantics', () {
    testWidgets('reads the title and the description as one node, not '
        'interactive', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_row()));

      expect(semanticsLabels(tester), [
        'Unlimited homes\nManage every home you share',
      ]);
      final data = tester
          .getSemantics(find.byType(FeatureRow))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(find.byType(GestureDetector), findsNothing);
      handle.dispose();
    });

    test('needs a title and a description', () {
      expect(() => _row(title: ''), throwsAssertionError);
      expect(() => _row(description: ''), throwsAssertionError);
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      test('the glyph reaches 3:1 and the texts 4.5:1 ($name)', () {
        expectContrast(
          {'glyph': (scheme.onSurface, scheme.primaryContainer)},
          minimum: 3,
          reason: name,
        );
        expectContrast(
          {
            'title': (scheme.onSurface, scheme.surface),
            'description': (scheme.onSurfaceVariant, scheme.surface),
          },
          minimum: 4.5,
          reason: name,
        );
      });
    }
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const longTitle = 'Un calendario compartido por todas las personas';
    const longDescription =
        'Turnos de limpieza, invitados y ausencias en un solo lugar para '
        'todo el hogar';

    for (final direction in TextDirection.values) {
      testWidgets('wraps and grows at 2.0, nothing is cut or overflows '
          '(${direction.name})', (tester) async {
        await tester.pumpWidget(
          host(
            _row(title: longTitle, description: longDescription),
            textScale: 2,
            direction: direction,
          ),
        );
        final row = tester.getRect(find.byType(FeatureRow));
        final title = tester.getRect(find.text(longTitle));
        final description = tester.getRect(find.text(longDescription));

        expect(tester.takeException(), isNull);
        expect(row.width, hostWidth);
        expect(title.height, greaterThan(2 * 20));
        expect(description.top, greaterThanOrEqualTo(title.bottom));
        expect(description.bottom, lessThanOrEqualTo(row.bottom));
        expect(tester.getSize(_tile), const Size.square(AppSizes.featureTile));
        if (direction == TextDirection.rtl) {
          expect(title.right, lessThanOrEqualTo(tester.getRect(_tile).left));
        } else {
          expect(title.left, greaterThanOrEqualTo(tester.getRect(_tile).right));
        }
      });
    }
  });
}
