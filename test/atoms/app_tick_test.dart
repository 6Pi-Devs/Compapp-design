import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/spinner.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/contrast.dart';

const _label = 'Milk';
const _busyLabel = 'Saving';

Widget _host(Widget child, {ThemeData? theme, bool disableAnimations = false}) {
  return MaterialApp(
    theme: theme ?? CompappTheme.light,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: disableAnimations),
      child: app!,
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

AppTick _tick({
  bool checked = false,
  ValueChanged<bool>? onChanged,
  bool enabled = true,
  bool busy = false,
}) => AppTick(
  checked: checked,
  onChanged: enabled ? (onChanged ?? (_) {}) : null,
  semanticLabel: _label,
  busy: busy,
  busyLabel: busy ? _busyLabel : null,
);

/// The drawn circle.
Finder get _face => find.descendant(
  of: find.byType(AppTick),
  matching: find.byType(DecoratedBox),
);

BoxDecoration _decoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_face.first).decoration as BoxDecoration;

Finder get _check => find.descendant(
  of: find.byType(AppTick),
  matching: find.byWidgetPredicate(
    (widget) => widget is AppIcon && widget.icon == AppIcons.check,
  ),
);

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('look', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      testWidgets('unchecked is an outline ring on Clay, no glyph ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_tick(), theme: theme));

        final decoration = _decoration(tester);
        expect(decoration.shape, BoxShape.circle);
        expect(decoration.color, isSameColorAs(scheme.surfaceContainerLowest));
        expect(
          (decoration.border! as Border).top.color,
          isSameColorAs(scheme.outline),
        );
        expect(_check, findsNothing);
      });

      testWidgets('checked is iris with an on-primary check ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_tick(checked: true), theme: theme));

        expect(_decoration(tester).color, isSameColorAs(scheme.primary));
        expect(_check, findsOneWidget);
        expect(
          tester.widget<AppIcon>(_check).color,
          isSameColorAs(scheme.onPrimary),
        );
      });

      testWidgets('disabled is sunken and keeps the check ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(_tick(checked: true, enabled: false), theme: theme),
        );

        expect(
          _decoration(tester).color,
          isSameColorAs(scheme.surfaceContainerHigh),
        );
        expect(
          tester.widget<AppIcon>(_check).color,
          isSameColorAs(scheme.onSurfaceVariant),
        );
      });

      test(
        'the ring keeps 3:1 on Clay and the check 4.5:1 on iris ($name)',
        () {
          expectContrast(
            {'ring/clay': (scheme.outline, scheme.surfaceContainerLowest)},
            minimum: 3,
            reason: name,
          );
          expectContrast(
            {'check/iris': (scheme.onPrimary, scheme.primary)},
            minimum: 4.5,
            reason: name,
          );
        },
      );
    }

    testWidgets('a change of state fades the colours over liquid cool', (
      tester,
    ) async {
      final scheme = CompappTheme.light.colorScheme;
      await tester.pumpWidget(_host(_tick()));
      await tester.pumpWidget(_host(_tick(checked: true)));
      await tester.pump(AppMotion.liquidCool ~/ 2);

      final middle = _decoration(tester).color!;
      expect(middle, isNot(isSameColorAs(scheme.primary)));
      expect(middle, isNot(isSameColorAs(scheme.surfaceContainerLowest)));

      await tester.pump(AppMotion.liquidCool);
      expect(_decoration(tester).color, isSameColorAs(scheme.primary));
    });

    testWidgets('with reduce motion the change ends within its reduced fade', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_tick(), disableAnimations: true));
      await tester.pumpWidget(
        _host(_tick(checked: true), disableAnimations: true),
      );
      await tester.pump(AppMotion.liquidCoolReduced.duration);

      expect(
        _decoration(tester).color,
        isSameColorAs(CompappTheme.light.colorScheme.primary),
      );
    });
  });

  group('size', () {
    testWidgets('a 44 circle in a 48 hit area', (tester) async {
      await tester.pumpWidget(_host(_tick()));

      expect(
        tester.getSize(find.byType(AppTick)),
        const Size.square(AppSizes.minTarget),
      );
      expect(tester.getSize(_face.first), const Size.square(AppSizes.minDrawn));
    });

    testWidgets('keeps its size at text scale 2', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(_tick(checked: true)),
        ),
      );

      expect(
        tester.getSize(find.byType(AppTick)),
        const Size.square(AppSizes.minTarget),
      );
    });
  });

  group('taps', () {
    testWidgets('a tap calls onChanged with the other value', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(_host(_tick(onChanged: calls.add)));
      await tester.tap(find.byType(AppTick));
      await tester.pumpWidget(
        _host(_tick(checked: true, onChanged: calls.add)),
      );
      await tester.tap(find.byType(AppTick));

      expect(calls, [true, false]);
    });

    testWidgets('Enter and Space toggle the focused tick', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(_host(_tick(onChanged: calls.add)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);

      expect(calls, [true, true]);
    });

    testWidgets('does nothing when disabled', (tester) async {
      await tester.pumpWidget(_host(_tick(enabled: false)));

      await tester.tap(find.byType(AppTick), warnIfMissed: false);

      expect(tester.takeException(), isNull);
    });

    testWidgets('a busy tick ignores taps and keys but keeps focus', (
      tester,
    ) async {
      final calls = <bool>[];
      await tester.pumpWidget(_host(_tick(onChanged: calls.add, busy: true)));

      await tester.tap(find.byType(AppTick), warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);

      expect(calls, isEmpty);
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<AppTick>(),
        isNotNull,
      );
    });

    testWidgets('a press scales the tick and springs it back', (tester) async {
      await tester.pumpWidget(_host(_tick()));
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
        tester.getCenter(find.byType(AppTick)),
      );
      await tester.pumpAndSettle();
      expect(scale(), closeTo(AppMotion.pressScale, 0.001));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(scale(), closeTo(1, 0.001));
    });
  });

  group('busy', () {
    testWidgets('a spinner replaces the check', (tester) async {
      await tester.pumpWidget(
        _host(_tick(checked: true, busy: true), disableAnimations: true),
      );

      expect(find.byType(Spinner), findsOneWidget);
      expect(_check, findsNothing);
    });

    testWidgets('the spinner turns, and stands still under reduce motion', (
      tester,
    ) async {
      double turns() => tester
          .widget<RotationTransition>(
            find.descendant(
              of: find.byType(Spinner),
              matching: find.byType(RotationTransition),
            ),
          )
          .turns
          .value;

      await tester.pumpWidget(_host(_tick(busy: true)));
      await tester.pump(AppMotion.spin ~/ 4);
      expect(turns(), greaterThan(0));

      await tester.pumpWidget(
        _host(_tick(busy: true), disableAnimations: true),
      );
      await tester.pump(AppMotion.spin ~/ 4);
      expect(turns(), 0);
    });

    test('needs a spoken label while busy', () {
      expect(
        () => AppTick(
          checked: false,
          onChanged: (_) {},
          semanticLabel: _label,
          busy: true,
        ),
        throwsAssertionError,
      );
    });
  });

  group('semantics', () {
    testWidgets('is one checkbox node named by its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_tick(checked: true)));

      final node = tester.getSemantics(find.byType(AppTick));
      expect(
        node,
        isSemantics(
          label: _label,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      expect(node.hasChildren, isFalse);
      handle.dispose();
    });

    testWidgets('reports unchecked and disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_tick(enabled: false)));

      expect(
        tester.getSemantics(find.byType(AppTick)),
        isSemantics(
          label: _label,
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
      await tester.pumpWidget(_host(_tick(onChanged: calls.add)));

      tester.semantics.tap(find.semantics.byLabel(_label));

      expect(calls, [true]);
      handle.dispose();
    });

    testWidgets('busy says so as its value in a live region', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_tick(busy: true), disableAnimations: true),
      );

      final data = tester.getSemantics(find.byType(AppTick)).getSemanticsData();
      expect(data.label, _label);
      expect(data.value, _busyLabel);
      expect(data.flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });

    test('needs a spoken label', () {
      expect(
        () => AppTick(checked: false, onChanged: (_) {}, semanticLabel: ''),
        throwsAssertionError,
      );
    });
  });
}
