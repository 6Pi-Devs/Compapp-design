import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/dashed_border.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bar_host.dart';
import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';

const _name = 'Bedroom';
const _caption = '2 rooms';
const _width = 171.0;

Widget _tile({
  bool selected = false,
  bool enabled = true,
  ValueChanged<bool>? onChanged,
  String? caption = _caption,
  String label = _name,
}) => Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(
    width: _width,
    child: AppSelectableTile(
      label: label,
      caption: caption,
      selected: selected,
      onChanged: enabled ? (onChanged ?? (_) {}) : null,
      semanticLabel: _name,
    ),
  ),
);

final Finder _badge = find.byKey(const Key('selectableTile.badge'));

/// The decoration of the card: the first box above the ink.
ShapeDecoration _card(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(PressFeedback),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as ShapeDecoration;

BoxDecoration _badgeDecoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_badge).decoration as BoxDecoration;

Finder get _check => find.descendant(
  of: find.byType(AppSelectableTile),
  matching: find.byWidgetPredicate(
    (widget) => widget is AppIcon && widget.icon == AppIcons.check,
  ),
);

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('look', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      testWidgets('unselected is a dashed outline on Clay with an empty ring '
          '($name)', (tester) async {
        await tester.pumpWidget(barHost(_tile(), theme: theme));

        final card = _card(tester);
        expect(card.color, scheme.surfaceContainerLowest);
        expect(card.shape, isA<DashedBorder>());
        final side = (card.shape as DashedBorder).side;
        expect(side.color, scheme.outline);
        expect(side.width, AppSizes.borderControl);
        final badge = _badgeDecoration(tester);
        expect(badge.shape, BoxShape.circle);
        expect(badge.color, isNull);
        expect((badge.border! as Border).top.color, scheme.outline);
        expect((badge.border! as Border).top.width, AppSizes.borderControl);
        expect(_check, findsNothing);
      });

      testWidgets('selected is a solid iris border, iris-soft fill, a filled '
          'badge with a check ($name)', (tester) async {
        await tester.pumpWidget(barHost(_tile(selected: true), theme: theme));

        final card = _card(tester);
        expect(card.color, scheme.primaryContainer);
        expect(card.shape, isNot(isA<DashedBorder>()));
        final side = (card.shape as RoundedRectangleBorder).side;
        expect(side.color, scheme.primary);
        expect(side.width, AppSizes.borderEmphasis);
        expect(_badgeDecoration(tester).color, scheme.primary);
        expect(_check, findsOneWidget);
        final glyph = tester.widget<AppIcon>(_check);
        expect(glyph.color, scheme.onPrimary);
        expect(glyph.size, AppSizes.glyphMd);
      });

      testWidgets('disabled is sunken and muted in both states ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(barHost(_tile(enabled: false), theme: theme));
        expect(_card(tester).color, scheme.surfaceContainerHigh);
        expect(_card(tester).shape, isA<DashedBorder>());
        expect(
          tester.widget<Text>(find.text(_name)).style!.color,
          scheme.onSurfaceVariant,
        );
        expect(_check, findsNothing);

        await tester.pumpWidget(
          barHost(_tile(selected: true, enabled: false), theme: theme),
        );
        expect(_card(tester).color, scheme.surfaceContainerHigh);
        expect(_card(tester).shape, isNot(isA<DashedBorder>()));
        expect(_check, findsOneWidget);
        expect(tester.widget<AppIcon>(_check).color, scheme.onSurfaceVariant);
      });

      test('text and boundaries keep their contrast ($name)', () {
        expectContrast(
          {
            'label/clay': (scheme.onSurface, scheme.surfaceContainerLowest),
            'caption/clay': (
              scheme.onSurfaceVariant,
              scheme.surfaceContainerLowest,
            ),
            'label/iris-soft': (scheme.onSurface, scheme.primaryContainer),
            'caption/iris-soft': (
              scheme.onSurfaceVariant,
              scheme.primaryContainer,
            ),
            'check/iris': (scheme.onPrimary, scheme.primary),
            'disabled/sunken': (
              scheme.onSurfaceVariant,
              scheme.surfaceContainerHigh,
            ),
          },
          minimum: 4.5,
          reason: name,
        );
        expectContrast(
          {
            'outline/clay': (scheme.outline, scheme.surfaceContainerLowest),
            'border/iris-soft': (scheme.primary, scheme.primaryContainer),
          },
          minimum: 3,
          reason: name,
        );
      });
    }

    testWidgets('radius 24, at least 88 tall, as wide as it is given', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_tile()));

      expect(
        (_card(tester).shape as DashedBorder).borderRadius,
        const BorderRadius.all(Radius.circular(AppRadius.selectableTile)),
      );
      expect(tester.getSize(find.byType(AppSelectableTile)).width, _width);
      expect(
        tester.getSize(find.byType(AppSelectableTile)).height,
        greaterThanOrEqualTo(88),
      );
    });

    testWidgets('the text is bottom-aligned in the label and caption styles', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_tile()));
      final scheme = CompappTheme.light.colorScheme;

      final label = tester.widget<Text>(find.text(_name));
      expect(label.style!.fontSize, AppTypography.labelSm.fontSize);
      expect(label.style!.fontWeight, FontWeight.w700);
      expect(label.style!.color, scheme.onSurface);
      final caption = tester.widget<Text>(find.text(_caption));
      expect(caption.style!.fontSize, AppTypography.caption.fontSize);
      expect(caption.style!.color, scheme.onSurfaceVariant);
      final tile = tester.getRect(find.byType(AppSelectableTile));
      expect(
        tile.bottom - tester.getRect(find.text(_caption)).bottom,
        AppSpacing.sm + AppSpacing.xs,
      );
    });

    testWidgets('without a caption only the label shows', (tester) async {
      await tester.pumpWidget(barHost(_tile(caption: null)));

      expect(find.text(_name), findsOneWidget);
      expect(find.text(_caption), findsNothing);
    });

    testWidgets('a 22 badge 8 from the top and the start edge corner', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_tile()));
      final tile = tester.getRect(find.byType(AppSelectableTile));

      expect(
        tester.getSize(_badge),
        const Size.square(AppSizes.selectableBadge),
      );
      expect(tester.getTopRight(_badge).dy - tile.top, 8);
      expect(tile.right - tester.getTopRight(_badge).dx, 8);
    });

    testWidgets('the badge moves to the left in right to left', (tester) async {
      await tester.pumpWidget(barHost(_tile(), direction: TextDirection.rtl));
      final tile = tester.getRect(find.byType(AppSelectableTile));

      expect(tester.getTopLeft(_badge).dx - tile.left, 8);
    });
  });

  group('taps', () {
    testWidgets('a tap calls onChanged with the other value', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(barHost(_tile(onChanged: calls.add)));
      await tester.tap(find.byType(AppSelectableTile));
      await tester.pumpWidget(
        barHost(_tile(selected: true, onChanged: calls.add)),
      );
      await tester.tap(find.byType(AppSelectableTile));

      expect(calls, [true, false]);
    });

    testWidgets('Enter and Space toggle the focused tile', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(barHost(_tile(onChanged: calls.add)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);

      expect(calls, [true, true]);
    });

    testWidgets('disabled does not call onChanged', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(
        barHost(_tile(enabled: false, onChanged: calls.add)),
      );

      await tester.tap(find.byType(AppSelectableTile), warnIfMissed: false);

      expect(calls, isEmpty);
    });

    testWidgets('a press scales the tile and springs it back', (tester) async {
      await tester.pumpWidget(barHost(_tile()));
      double scale() => tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(PressFeedback),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .storage[0];

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(AppSelectableTile)),
      );
      await tester.pumpAndSettle();
      expect(scale(), closeTo(AppMotion.pressScale, 0.001));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(scale(), closeTo(1, 0.001));
    });
  });

  group('semantics', () {
    testWidgets('is one checkbox node named by its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_tile(selected: true)));

      final node = tester.getSemantics(find.byType(AppSelectableTile));
      expect(
        node,
        isSemantics(
          label: _name,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      expect(node.hasChildren, isFalse);
      expect(node.getSemanticsData().label, isNot(contains(_caption)));
      handle.dispose();
    });

    testWidgets('reports unselected and disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_tile(enabled: false)));

      expect(
        tester.getSemantics(find.byType(AppSelectableTile)),
        isSemantics(
          label: _name,
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('a semantic tap toggles', (tester) async {
      final handle = tester.ensureSemantics();
      final calls = <bool>[];
      await tester.pumpWidget(barHost(_tile(onChanged: calls.add)));

      tester.semantics.tap(find.semantics.byLabel(_name));

      expect(calls, [true]);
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

    test('needs a spoken label', () {
      expect(
        () => AppSelectableTile(
          label: _name,
          selected: false,
          onChanged: (_) {},
          semanticLabel: '',
        ),
        throwsAssertionError,
      );
    });
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    testWidgets('wraps and grows without overflow', (tester) async {
      await tester.pumpWidget(
        barHost(
          _tile(
            selected: true,
            label: 'A bedroom with a long name',
            caption: 'Two rooms on the first floor',
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(AppSelectableTile)).height,
        greaterThan(88),
      );
      for (final text in [
        'A bedroom with a long name',
        'Two rooms on the first floor',
      ]) {
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(text))
              .didExceedMaxLines,
          isFalse,
        );
      }
    });

    testWidgets('the text never runs under the badge', (tester) async {
      await tester.pumpWidget(
        barHost(
          _tile(label: 'A bedroom with a long name', caption: 'Two rooms'),
          textScale: 2,
        ),
      );

      expect(
        tester.getRect(find.text('A bedroom with a long name')).top,
        greaterThanOrEqualTo(tester.getBottomLeft(_badge).dy),
      );
    });
  });
}
