import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';

const _label = 'Kitchen, Irene, today';

TurnTile _tile({
  String title = 'Kitchen',
  String? assignee = "Irene's turn",
  String? late,
  String label = _label,
}) => TurnTile(
  turn: TurnView(
    id: 'kitchen',
    title: title,
    assigneeLine: assignee,
    lateLabel: late,
  ),
  semanticLabel: label,
);

Finder get _turn => find.byKey(const Key('turn.kitchen'));
Finder get _square => find.byKey(const Key('turn.tile.kitchen'));

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find.descendant(of: _square, matching: find.byType(DecoratedBox)),
            )
            .decoration
        as BoxDecoration;

Finder _glyph(AppIcons icon) => find.byWidgetPredicate(
  (widget) => widget is AppIcon && widget.icon == icon,
);

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('look', () {
    for (final (name, theme) in themes) {
      testWidgets('the tasks glyph sits in a 48 rounded square, iris-soft '
          'when on time and ember-soft when late ($name)', (tester) async {
        final colors = theme.extension<AppColors>()!;
        for (final late in [false, true]) {
          await tester.pumpWidget(
            host(_tile(late: late ? 'Late since Monday' : null), theme: theme),
          );
          final decoration = _decoration(tester);
          final glyph = tester.widget<AppIcon>(_glyph(AppIcons.tasks));

          expect(tester.getSize(_square), const Size.square(AppSizes.rowTile));
          expect(decoration.shape, BoxShape.rectangle, reason: 'not a circle');
          expect(decoration.borderRadius, AppRadius.pebble(AppSizes.rowTile));
          expect(
            decoration.color,
            late ? colors.emberSoft : theme.colorScheme.primaryContainer,
          );
          expect(glyph.color, late ? colors.emberInk : colors.irisDeep);
          expect(glyph.size, AppSizes.glyphNav);
        }
      });
    }

    testWidgets('shows the title over the assignee line', (tester) async {
      await tester.pumpWidget(host(_tile()));
      final title = tester.getRect(find.text('Kitchen'));
      final line = tester.getRect(find.text("Irene's turn"));

      expect(line.top, greaterThanOrEqualTo(title.bottom));
      expect(title.left, line.left);
      expect(
        title.left - tester.getRect(_square).right,
        AppSpacing.sm + AppSpacing.xs,
      );
      expect(tester.getSize(_turn).height, AppSizes.rowTall);
      expect(_glyph(AppIcons.clock), findsNothing);
    });

    testWidgets('a late turn shows a clock and the late label, never who is '
        'behind', (tester) async {
      await tester.pumpWidget(host(_tile(late: 'Late since Monday')));

      expect(find.text('Late since Monday'), findsOneWidget);
      expect(find.text("Irene's turn"), findsNothing);
      expect(_glyph(AppIcons.clock), findsOneWidget);
      expect(
        tester.getRect(_glyph(AppIcons.clock)).right,
        lessThan(tester.getRect(find.text('Late since Monday')).left),
      );
    });

    testWidgets('without an assignee it shows the title alone', (tester) async {
      await tester.pumpWidget(host(_tile(assignee: null)));

      expect(find.byType(Text), findsOneWidget);
      expect(tester.getSize(_turn).height, AppSizes.rowTall);
    });

    testWidgets('in a Clay group it paints no surface and is 64 tall', (
      tester,
    ) async {
      await tester.pumpWidget(host(AppClay(child: _tile())));

      expect(tester.getSize(_turn).height, AppSizes.row);
      expect(tester.getRect(_square).left, tester.getRect(_turn).left);
    });
  });

  group('semantics', () {
    testWidgets('is one node named by the label, not interactive', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_tile(late: 'Late since Monday')));

      expect(semanticsLabels(tester), [_label]);
      final data = tester.getSemantics(_turn).getSemanticsData();
      expect(data.label, _label);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(find.byType(GestureDetector), findsNothing);
      handle.dispose();
    });

    testWidgets('needs a spoken label', (tester) async {
      expect(() => _tile(label: ''), throwsAssertionError);
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;

      test('glyphs reach 3:1 on their fill and the clock on clay ($name)', () {
        expectContrast(
          {
            'tasks glyph': (colors.irisDeep, scheme.primaryContainer),
            'late tasks glyph': (colors.emberInk, colors.emberSoft),
            'clock': (colors.emberInk, scheme.surface),
          },
          minimum: 3,
          reason: name,
        );
      });
    }
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const longTitle = 'Cocina, baño y pasillo de la planta de arriba';
    const longLate = 'Con retraso desde el lunes de la semana pasada';

    for (final direction in TextDirection.values) {
      testWidgets('wraps and grows at 2.0 at 320 wide, nothing clips '
          '(${direction.name})', (tester) async {
        await tester.pumpWidget(
          host(
            _tile(title: longTitle, late: longLate),
            textScale: 2,
            direction: direction,
          ),
        );
        final row = tester.getRect(_turn);
        final title = tester.getRect(find.text(longTitle));
        final late = tester.getRect(find.text(longLate));

        expect(tester.takeException(), isNull);
        expect(row.width, hostWidth);
        expect(title.height, greaterThan(2 * 20), reason: 'the title wraps');
        expect(late.bottom, lessThanOrEqualTo(row.bottom));
        expect(late.top, greaterThanOrEqualTo(title.bottom));
        expect(tester.getSize(_square), const Size.square(AppSizes.rowTile));
        if (direction == TextDirection.rtl) {
          expect(title.right, lessThanOrEqualTo(tester.getRect(_square).left));
        } else {
          expect(
            title.left,
            greaterThanOrEqualTo(tester.getRect(_square).right),
          );
        }
      });
    }
  });
}
