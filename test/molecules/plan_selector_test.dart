import 'dart:ui' show Tristate;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';
import '../helpers/word_breaks.dart';

const _group = 'Choose a plan';

const _monthly = PlanOptionView(
  id: 'monthly',
  title: 'Monthly',
  price: '€4.99',
  period: 'per month',
  semanticLabel: 'Monthly, €4.99 per month',
);
const _yearly = PlanOptionView(
  id: 'yearly',
  title: 'Yearly',
  price: '€39.99',
  period: 'per year',
  semanticLabel: 'Yearly, €39.99 per year',
  badge: 'Best value',
);
const _lifetime = PlanOptionView(
  id: 'lifetime',
  title: 'Lifetime',
  price: '€99',
  period: 'one time',
  semanticLabel: 'Lifetime, €99 one time',
);

PlanSelector _selector({
  List<PlanOptionView> options = const [_monthly, _yearly],
  String? selectedId = 'monthly',
  ValueChanged<String>? onSelected,
  bool enabled = true,
  String label = _group,
}) => PlanSelector(
  options: options,
  selectedId: selectedId,
  onSelected: enabled ? (onSelected ?? (_) {}) : null,
  semanticLabel: label,
);

Finder _card(String id) => find.byKey(Key('plan.option.$id'));
Finder _check(String id) => find.byKey(Key('plan.check.$id'));

BoxDecoration _decoration(WidgetTester tester, String id) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: _card(id),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('look', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      testWidgets('the selected card has an iris outline of 2, an iris-soft '
          'fill and a check ($name)', (tester) async {
        await tester.pumpWidget(host(_selector(), theme: theme));
        final decoration = _decoration(tester, 'monthly');
        final border = decoration.border! as Border;

        expect(decoration.color, scheme.primaryContainer);
        expect(border.top.color, scheme.primary);
        expect(border.top.width, AppSizes.borderEmphasis);
        expect(decoration.borderRadius, BorderRadius.circular(AppRadius.tile));
        expect(_check('monthly'), findsOneWidget);
      });

      testWidgets('an unselected card is Clay with the hairline and no check '
          '($name)', (tester) async {
        await tester.pumpWidget(host(_selector(), theme: theme));
        final decoration = _decoration(tester, 'yearly');
        final border = decoration.border! as Border;

        expect(decoration.color, scheme.surfaceContainerLowest);
        expect(border.top.color, scheme.outlineVariant);
        expect(border.top.width, AppSizes.hairline);
        expect(_check('yearly'), findsNothing);
      });

      testWidgets('the check is an on-iris glyph on an iris disc ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(host(_selector(), theme: theme));
        final disc =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: _check('monthly'),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration;
        final glyph = tester.widget<AppIcon>(
          find.descendant(
            of: _check('monthly'),
            matching: find.byType(AppIcon),
          ),
        );

        expect(disc.color, scheme.primary);
        expect(disc.shape, BoxShape.circle);
        expect(glyph.icon, AppIcons.check);
        expect(glyph.color, scheme.onPrimary);
      });

      testWidgets('title, price, period are styled as the spec says ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(host(_selector(), theme: theme));
        final title = tester.widget<Text>(find.text('Monthly'));
        final price = tester.widget<Text>(find.text('€4.99'));
        final period = tester.widget<Text>(find.text('per month'));

        expect(title.style?.fontSize, 13);
        expect(title.style?.fontWeight, FontWeight.w600);
        expect(title.style?.color, scheme.onSurfaceVariant);
        expect(price.style?.fontFamily, AppTypography.planPrice.fontFamily);
        expect(price.style?.fontSize, 22);
        expect(price.style?.fontWeight, FontWeight.w700);
        expect(price.style?.color, scheme.onSurface);
        expect(period.style?.fontSize, 13);
        expect(period.style?.color, scheme.onSurfaceVariant);
      });
    }

    testWidgets('the cards share the width and the height, at least 96 tall', (
      tester,
    ) async {
      await tester.pumpWidget(host(_selector()));
      final monthly = tester.getRect(_card('monthly'));
      final yearly = tester.getRect(_card('yearly'));

      expect(monthly.width, yearly.width);
      expect(monthly.width, (hostWidth - AppSpacing.sm) / 2);
      expect(yearly.left - monthly.right, AppSpacing.sm);
      expect(monthly.height, yearly.height);
      expect(monthly.height, greaterThanOrEqualTo(AppSizes.planOption));
      expect(monthly.top, yearly.top);
    });

    testWidgets('three options share the width in thirds', (tester) async {
      await tester.pumpWidget(
        host(_selector(options: const [_monthly, _yearly, _lifetime])),
      );
      final widths = [
        for (final id in ['monthly', 'yearly', 'lifetime'])
          tester.getSize(_card(id)).width,
      ];

      expect(widths.toSet(), hasLength(1));
      expect(widths.first, (hostWidth - 2 * AppSpacing.sm) / 3);
    });

    testWidgets('the badge shows as a label badge under the period, and a '
        'card without one is as tall', (tester) async {
      await tester.pumpWidget(host(_selector()));
      final badge = find.descendant(
        of: _card('yearly'),
        matching: find.byType(AppBadge),
      );

      expect(find.text('Best value'), findsOneWidget);
      expect(
        tester.getRect(badge).top,
        greaterThan(tester.getRect(find.text('per year')).bottom),
      );
      expect(
        find.descendant(of: _card('monthly'), matching: find.byType(AppBadge)),
        findsNothing,
      );
      expect(
        tester.getRect(find.text('€4.99')).top,
        tester.getRect(find.text('€39.99')).top,
        reason: 'the prices line up',
      );
    });

    testWidgets('the title does not move when the selection does', (
      tester,
    ) async {
      await tester.pumpWidget(host(_selector()));
      final before = tester.getRect(find.text('Yearly'));
      await tester.pumpWidget(host(_selector(selectedId: 'yearly')));

      expect(tester.getRect(find.text('Yearly')), before);
    });

    testWidgets('with no selection every card is unselected', (tester) async {
      await tester.pumpWidget(host(_selector(selectedId: null)));

      expect(_check('monthly'), findsNothing);
      expect(_check('yearly'), findsNothing);
    });

    testWidgets('a disabled selector shows sunken Clay on the unselected '
        'cards and keeps the selected look', (tester) async {
      final scheme = CompappTheme.light.colorScheme;
      await tester.pumpWidget(host(_selector(enabled: false)));

      expect(_decoration(tester, 'yearly').color, scheme.surfaceContainerHigh);
      expect(_decoration(tester, 'monthly').color, scheme.primaryContainer);
      expect(_check('monthly'), findsOneWidget);
    });
  });

  group('interaction', () {
    testWidgets('a tap on an unselected card calls onSelected with its id', (
      tester,
    ) async {
      final chosen = <String>[];
      await tester.pumpWidget(host(_selector(onSelected: chosen.add)));

      await tester.tap(_card('yearly'));
      await tester.pumpAndSettle();

      expect(chosen, ['yearly']);
    });

    testWidgets('a tap anywhere on the card chooses it', (tester) async {
      final chosen = <String>[];
      await tester.pumpWidget(host(_selector(onSelected: chosen.add)));
      final rect = tester.getRect(_card('yearly'));

      await tester.tapAt(rect.bottomRight - const Offset(2, 2));
      await tester.pumpAndSettle();

      expect(chosen, ['yearly']);
    });

    testWidgets('choosing the selected card does nothing', (tester) async {
      final chosen = <String>[];
      await tester.pumpWidget(host(_selector(onSelected: chosen.add)));

      await tester.tap(_card('monthly'));
      await tester.pumpAndSettle();

      expect(chosen, isEmpty);
    });

    testWidgets('Enter and Space choose the focused card', (tester) async {
      final chosen = <String>[];
      await tester.pumpWidget(host(_selector(onSelected: chosen.add)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(chosen, ['yearly', 'yearly']);
    });

    testWidgets('a disabled selector takes no tap and no press', (
      tester,
    ) async {
      final chosen = <String>[];
      await tester.pumpWidget(
        host(_selector(onSelected: chosen.add, enabled: false)),
      );

      await tester.tap(_card('yearly'));
      await tester.pumpAndSettle();

      expect(chosen, isEmpty);
      expect(tester.widget<PressFeedback>(_card('yearly')).enabled, isFalse);
    });

    testWidgets('only an enabled, unselected card reacts to a press', (
      tester,
    ) async {
      await tester.pumpWidget(host(_selector()));

      expect(tester.widget<PressFeedback>(_card('yearly')).enabled, isTrue);
      expect(tester.widget<PressFeedback>(_card('monthly')).enabled, isFalse);
    });
  });

  group('semantics', () {
    testWidgets('is a group of one button for each option, one selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_selector()));

      expect(semanticsLabels(tester), [
        _group,
        'Monthly, €4.99 per month',
        'Yearly, €39.99 per year',
      ]);
      expect(
        tester.getSemantics(find.byKey(const Key('plan.selector'))),
        isSemantics(label: _group),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Monthly, €4.99 per month')),
        isSemantics(
          label: 'Monthly, €4.99 per month',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isInMutuallyExclusiveGroup: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Yearly, €39.99 per year')),
        isSemantics(
          label: 'Yearly, €39.99 per year',
          hint: 'Best value',
          isButton: true,
          isSelected: false,
          hasSelectedState: true,
          isInMutuallyExclusiveGroup: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('an option says its own label, not one built from its parts', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _selector(
            options: const [
              PlanOptionView(
                id: 'monthly',
                title: 'Mensual',
                price: '4,99 €',
                period: 'al mes',
                semanticLabel: 'Plan mensual por 4,99 € al mes',
              ),
              _yearly,
            ],
          ),
        ),
      );

      expect(semanticsLabels(tester), [
        _group,
        'Plan mensual por 4,99 € al mes',
        'Yearly, €39.99 per year',
      ]);
      expect(find.bySemanticsLabel('Mensual, 4,99 € al mes'), findsNothing);
      handle.dispose();
    });

    testWidgets('the group is a radio group', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_selector()));

      final data = tester
          .getSemantics(find.byKey(const Key('plan.selector')))
          .getSemanticsData();
      expect(data.role, SemanticsRole.radioGroup);
      handle.dispose();
    });

    testWidgets('a disabled selector keeps its labels and which is selected, '
        'and reports not enabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_selector(enabled: false)));

      for (final (label, selected) in [
        ('Monthly, €4.99 per month', true),
        ('Yearly, €39.99 per year', false),
      ]) {
        final data = tester
            .getSemantics(find.bySemanticsLabel(label))
            .getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(
          data.flagsCollection.isSelected,
          selected ? Tristate.isTrue : Tristate.isFalse,
        );
        expect(data.flagsCollection.isEnabled, Tristate.isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);
      }
      handle.dispose();
    });

    test('needs two or three options, a spoken label, unique ids and a '
        'selected id that exists', () {
      expect(() => _selector(options: const [_monthly]), throwsAssertionError);
      expect(
        () => _selector(options: [_monthly, _yearly, _lifetime, _monthly]),
        throwsAssertionError,
      );
      expect(() => _selector(label: ''), throwsAssertionError);
    });

    testWidgets('refuses duplicated ids and an unknown selected id', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(_selector(options: const [_monthly, _monthly])),
      );
      expect(tester.takeException(), isAssertionError);

      await tester.pumpWidget(host(_selector(selectedId: 'gone')));
      expect(tester.takeException(), isAssertionError);
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      test('texts reach 4.5:1 on Clay and on iris-soft, the outline and '
          'the check 3:1 ($name)', () {
        for (final fill in [
          scheme.surfaceContainerLowest,
          scheme.primaryContainer,
        ]) {
          expectContrast(
            {
              'title and period': (scheme.onSurfaceVariant, fill),
              'price': (scheme.onSurface, fill),
            },
            minimum: 4.5,
            reason: '$name on $fill',
          );
        }
        expectContrast(
          {
            'outline on the page': (scheme.primary, scheme.surface),
            'check': (scheme.onPrimary, scheme.primary),
          },
          minimum: 3,
          reason: name,
        );
      });
    }
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const longTitle = 'Anual con un solo cobro';
    const longPeriod = 'al año y se renueva hasta que canceles';

    final long = [
      const PlanOptionView(
        id: 'monthly',
        title: longTitle,
        price: '4,99 €',
        period: longPeriod,
        semanticLabel: '$longTitle, 4,99 €, $longPeriod',
        badge: 'Mejor valor del año',
      ),
      _yearly,
    ];

    for (final direction in TextDirection.values) {
      testWidgets('long text wraps at 1.0, the cards keep one height and '
          'nothing overflows (${direction.name})', (tester) async {
        await tester.pumpWidget(
          host(_selector(options: long), direction: direction, width: 328),
        );
        final first = tester.getRect(_card('monthly'));
        final second = tester.getRect(_card('yearly'));

        expect(tester.takeException(), isNull);
        expect(first.height, second.height);
        expect(first.height, greaterThan(AppSizes.planOption));
        expect(
          tester.getRect(find.text(longPeriod)).bottom,
          lessThan(first.bottom),
        );
        expectNoMidWordBreaks(tester, find.text(longTitle));
        expectNoMidWordBreaks(tester, find.text(longPeriod));
        if (direction == TextDirection.rtl) {
          expect(first.left, greaterThan(second.left));
        } else {
          expect(first.left, lessThan(second.left));
        }
      });
    }

    testWidgets('from 1.5 the cards stack at the full width and grow', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _selector(options: const [_monthly, _yearly, _lifetime]),
          textScale: 1.5,
        ),
      );
      final rects = [
        for (final id in ['monthly', 'yearly', 'lifetime'])
          tester.getRect(_card(id)),
      ];

      expect(tester.takeException(), isNull);
      for (final rect in rects) {
        expect(rect.width, hostWidth);
        expect(rect.height, greaterThanOrEqualTo(AppSizes.planOption));
      }
      expect(rects[1].top - rects[0].bottom, AppSpacing.sm);
      expect(rects[2].top - rects[1].bottom, AppSpacing.sm);
    });

    testWidgets('side by side below 1.5, at 1.4 and 1.49', (tester) async {
      for (final scale in [1.4, 1.49]) {
        await tester.pumpWidget(host(_selector(), textScale: scale));

        expect(
          tester.getRect(_card('monthly')).top,
          tester.getRect(_card('yearly')).top,
          reason: '${scale}x',
        );
      }
    });

    testWidgets('stacked at 1.5 and 1.51', (tester) async {
      for (final scale in [1.5, 1.51]) {
        await tester.pumpWidget(host(_selector(), textScale: scale));

        expect(
          tester.getRect(_card('yearly')).top,
          greaterThan(tester.getRect(_card('monthly')).bottom - 1),
          reason: '${scale}x',
        );
      }
    });

    testWidgets('at 2.0 in a narrow column the prices are not cut and '
        'nothing overflows', (tester) async {
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          _selector(options: const [_monthly, _yearly, _lifetime]),
          textScale: 2,
          width: 280,
        ),
      );

      expect(tester.takeException(), isNull);
      for (final id in ['monthly', 'yearly', 'lifetime']) {
        expect(tester.getSize(_card(id)).width, 280);
      }
      expectNoMidWordBreaks(tester, find.text('€39.99'));
    });
  });

  group('dark theme', () {
    testWidgets('renders both states without errors', (tester) async {
      await tester.pumpWidget(
        host(
          _selector(options: const [_monthly, _yearly, _lifetime]),
          theme: CompappTheme.dark,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_check('monthly'), findsOneWidget);
    });
  });
}
