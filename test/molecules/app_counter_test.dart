import 'dart:ui' show Tristate;

import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/host.dart';

const _group = 'Bedrooms';

AppCounter _counter({
  int value = 2,
  int min = 0,
  int max = 6,
  ValueChanged<int>? onChanged,
  bool enabled = true,
  bool spokenNeighbours = true,
}) => AppCounter(
  value: value,
  min: min,
  max: max,
  onChanged: enabled ? (onChanged ?? (_) {}) : null,
  semanticLabel: _group,
  valueLabel: '$value bedrooms',
  decrementLabel: 'Fewer bedrooms',
  incrementLabel: 'More bedrooms',
  valueLabelOf: spokenNeighbours ? (number) => '$number bedrooms' : null,
);

Finder get _minus => find.byKey(const Key('counter.decrement'));
Finder get _plus => find.byKey(const Key('counter.increment'));
Finder get _value => find.byKey(const Key('counter.value'));

VoidCallback? _onPressed(WidgetTester tester, Finder button) =>
    tester.widget<AppButton>(button).onPressed;

void main() {
  group('the value', () {
    testWidgets('is the plain integer between the buttons', (tester) async {
      await tester.pumpWidget(host(_counter(value: 12, max: 20)));

      expect(tester.widget<Text>(_value).data, '12');
      final minus = tester.getRect(_minus);
      final value = tester.getRect(_value);
      final plus = tester.getRect(_plus);
      expect(minus.right, lessThanOrEqualTo(value.left));
      expect(value.right, lessThanOrEqualTo(plus.left));
    });

    testWidgets('keeps the buttons where they are from one digit to two', (
      tester,
    ) async {
      await tester.pumpWidget(host(_counter(value: 9, max: 20)));
      final plusAtNine = tester.getTopLeft(_plus);
      await tester.pumpWidget(host(_counter(value: 10, max: 20)));

      expect(tester.getTopLeft(_plus), plusAtNine);
    });

    testWidgets('is centered in a box at least 36 wide', (tester) async {
      await tester.pumpWidget(host(_counter()));

      final minus = tester.getRect(_minus);
      final plus = tester.getRect(_plus);
      expect(plus.left - minus.right, greaterThanOrEqualTo(36));
      expect(
        tester.getCenter(_value).dx,
        closeTo((minus.right + plus.left) / 2, 0.5),
      );
    });
  });

  group('the bounds', () {
    testWidgets('between them both buttons work', (tester) async {
      await tester.pumpWidget(host(_counter(value: 3, min: 1, max: 5)));

      expect(_onPressed(tester, _minus), isNotNull);
      expect(_onPressed(tester, _plus), isNotNull);
    });

    testWidgets('at min the minus button is disabled', (tester) async {
      await tester.pumpWidget(host(_counter(value: 1, min: 1, max: 5)));

      expect(_onPressed(tester, _minus), isNull);
      expect(_onPressed(tester, _plus), isNotNull);
    });

    testWidgets('at max the plus button is disabled', (tester) async {
      await tester.pumpWidget(host(_counter(value: 5, min: 1, max: 5)));

      expect(_onPressed(tester, _minus), isNotNull);
      expect(_onPressed(tester, _plus), isNull);
    });

    testWidgets('min defaults to 0', (tester) async {
      await tester.pumpWidget(host(_counter(value: 0)));

      expect(_onPressed(tester, _minus), isNull);
    });

    testWidgets('a counter with min equal to max has both buttons disabled', (
      tester,
    ) async {
      await tester.pumpWidget(host(_counter(value: 3, min: 3, max: 3)));

      expect(_onPressed(tester, _minus), isNull);
      expect(_onPressed(tester, _plus), isNull);
    });

    test('asserts a value outside min to max and min above max', () {
      expect(() => _counter(value: 7), throwsAssertionError);
      expect(() => _counter(value: -1), throwsAssertionError);
      expect(() => _counter(value: 3, min: 4, max: 2), throwsAssertionError);
    });

    test('asserts an empty spoken text', () {
      expect(
        () => AppCounter(
          value: 1,
          max: 2,
          onChanged: (_) {},
          semanticLabel: '',
          valueLabel: '1',
          decrementLabel: '-',
          incrementLabel: '+',
        ),
        throwsAssertionError,
      );
    });
  });

  group('taps', () {
    testWidgets('minus calls onChanged with the value minus one', (
      tester,
    ) async {
      final calls = <int>[];
      await tester.pumpWidget(host(_counter(onChanged: calls.add)));

      await tester.tap(_minus);

      expect(calls, [1]);
    });

    testWidgets('plus calls onChanged with the value plus one', (tester) async {
      final calls = <int>[];
      await tester.pumpWidget(host(_counter(onChanged: calls.add)));

      await tester.tap(_plus);

      expect(calls, [3]);
    });

    testWidgets('a tap on a disabled end calls nothing', (tester) async {
      final calls = <int>[];
      await tester.pumpWidget(host(_counter(value: 0, onChanged: calls.add)));
      await tester.tap(_minus, warnIfMissed: false);
      await tester.pumpWidget(host(_counter(value: 6, onChanged: calls.add)));
      await tester.tap(_plus, warnIfMissed: false);

      expect(calls, isEmpty);
    });

    testWidgets('the counter does not keep the value: the caller does', (
      tester,
    ) async {
      await tester.pumpWidget(host(_counter()));

      await tester.tap(_plus);
      await tester.pump();

      expect(tester.widget<Text>(_value).data, '2');
    });
  });

  group('without onChanged', () {
    testWidgets('both buttons are disabled', (tester) async {
      await tester.pumpWidget(host(_counter(enabled: false)));

      expect(_onPressed(tester, _minus), isNull);
      expect(_onPressed(tester, _plus), isNull);
      expect(tester.widget<Text>(_value).data, '2');
    });

    testWidgets('the semantics say it is not enabled and offer no action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_counter(enabled: false)));

      final data = tester.getSemantics(_groupFinder).getSemanticsData();
      expect(data.label, _group);
      expect(data.value, '2 bedrooms');
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      handle.dispose();
    });
  });

  group('semantics', () {
    testWidgets('are one group with the value, and the buttons named by '
        'their labels', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_counter()));

      final group = tester.getSemantics(_groupFinder).getSemanticsData();
      expect(group.label, _group);
      expect(group.value, '2 bedrooms');
      expect(group.increasedValue, '3 bedrooms');
      expect(group.decreasedValue, '1 bedrooms');
      expect(group.flagsCollection.isEnabled, Tristate.isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Fewer bedrooms')),
        isSemantics(
          label: 'Fewer bedrooms',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('More bedrooms')),
        isSemantics(
          label: 'More bedrooms',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('increased and decreased values use the wording of the value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_counter(value: 4)));

      final group = tester.getSemantics(_groupFinder).getSemanticsData();
      expect(group.value, '4 bedrooms');
      expect(group.increasedValue, '5 bedrooms');
      expect(group.decreasedValue, '3 bedrooms');
      handle.dispose();
    });

    testWidgets('without valueLabelOf they announce the bare number', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_counter(spokenNeighbours: false)));

      final group = tester.getSemantics(_groupFinder).getSemanticsData();
      expect(group.increasedValue, '3');
      expect(group.decreasedValue, '1');
      handle.dispose();
    });

    testWidgets('valueLabelOf is not asked for a value outside min to max', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final asked = <int>[];
      await tester.pumpWidget(
        host(
          AppCounter(
            value: 0,
            max: 1,
            onChanged: (_) {},
            semanticLabel: _group,
            valueLabel: '0 bedrooms',
            decrementLabel: 'Fewer bedrooms',
            incrementLabel: 'More bedrooms',
            valueLabelOf: (number) {
              asked.add(number);
              return '$number bedrooms';
            },
          ),
        ),
      );

      final group = tester.getSemantics(_groupFinder).getSemanticsData();
      expect(group.increasedValue, '1 bedrooms');
      expect(group.decreasedValue, isEmpty);
      expect(asked, [1]);
      handle.dispose();
    });

    testWidgets('the drawn number adds no node, so the value is read once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_counter()));

      expect(semanticsLabels(tester), [
        _group,
        'Fewer bedrooms',
        'More bedrooms',
      ]);
      handle.dispose();
    });

    testWidgets('increase and decrease actions call onChanged', (tester) async {
      final handle = tester.ensureSemantics();
      final calls = <int>[];
      await tester.pumpWidget(host(_counter(onChanged: calls.add)));

      tester.semantics
        ..performAction(
          find.semantics.byLabel(_group),
          SemanticsAction.increase,
        )
        ..performAction(
          find.semantics.byLabel(_group),
          SemanticsAction.decrease,
        );

      expect(calls, [3, 1]);
      handle.dispose();
    });

    testWidgets('the action at an end is absent', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_counter(value: 0)));
      var data = tester.getSemantics(_groupFinder).getSemanticsData();
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      expect(data.hasAction(SemanticsAction.increase), isTrue);
      expect(data.decreasedValue, isEmpty);

      await tester.pumpWidget(host(_counter(value: 6)));
      data = tester.getSemantics(_groupFinder).getSemanticsData();
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.hasAction(SemanticsAction.decrease), isTrue);
      handle.dispose();
    });

    testWidgets('meet the tap target and label guidelines at every end', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final value in [0, 2, 6]) {
        await tester.pumpWidget(host(_counter(value: value)));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });
  });

  group('size', () {
    testWidgets('each button is a 48 round target', (tester) async {
      await tester.pumpWidget(host(_counter()));

      for (final button in [_minus, _plus]) {
        final size = tester.getSize(button);
        expect(size.width, greaterThanOrEqualTo(AppSizes.minTarget));
        expect(size.height, greaterThanOrEqualTo(AppSizes.minTarget));
      }
    });

    testWidgets('both buttons are secondary round icon buttons', (
      tester,
    ) async {
      await tester.pumpWidget(host(_counter()));

      for (final button in [_minus, _plus]) {
        final widget = tester.widget<AppButton>(button);
        expect(widget.round, isTrue);
        expect(widget.variant, AppButtonVariant.secondary);
      }
      expect(tester.widget<AppButton>(_minus).icon, AppIcons.remove);
      expect(tester.widget<AppButton>(_plus).icon, AppIcons.add);
    });

    testWidgets('does not draw a surface of its own', (tester) async {
      await tester.pumpWidget(host(_counter()));

      expect(
        find.descendant(
          of: find.byType(AppCounter),
          matching: find.byType(AppClay),
        ),
        findsNothing,
      );
    });

    group('with large text', () {
      setUpAll(loadBundledFonts);

      for (final value in [0, 7, 100]) {
        testWidgets('at text scale 2.0 shows $value without overflow', (
          tester,
        ) async {
          await tester.pumpWidget(
            host(_counter(value: value, max: 100), textScale: 2),
          );

          expect(tester.takeException(), isNull);
          expect(tester.widget<Text>(_value).data, '$value');
          expect(
            tester.getSize(_minus).width,
            greaterThanOrEqualTo(AppSizes.minTarget),
          );
          expect(
            tester.getRect(find.byType(AppCounter)).right,
            lessThanOrEqualTo(
              tester.getRect(find.byKey(hostBoundaryKey)).right,
            ),
          );
        });
      }

      testWidgets('the number grows with the text scale', (tester) async {
        await tester.pumpWidget(host(_counter()));
        final plain = tester.getSize(_value).height;
        await tester.pumpWidget(host(_counter(), textScale: 2));

        expect(tester.getSize(_value).height, greaterThan(plain));
      });
    });
  });

  group('right to left', () {
    testWidgets('the minus button is on the start side', (tester) async {
      await tester.pumpWidget(host(_counter(), direction: TextDirection.rtl));

      expect(
        tester.getCenter(_minus).dx,
        greaterThan(tester.getCenter(_value).dx),
      );
      expect(
        tester.getCenter(_value).dx,
        greaterThan(tester.getCenter(_plus).dx),
      );
    });

    testWidgets('in left to right it is on the left', (tester) async {
      await tester.pumpWidget(host(_counter()));

      expect(tester.getCenter(_minus).dx, lessThan(tester.getCenter(_plus).dx));
    });

    testWidgets('taps still step the right way', (tester) async {
      final calls = <int>[];
      await tester.pumpWidget(
        host(_counter(onChanged: calls.add), direction: TextDirection.rtl),
      );

      await tester.tap(_minus);
      await tester.tap(_plus);

      expect(calls, [1, 3]);
    });
  });

  for (final (name, theme) in [
    ('light', CompappTheme.light),
    ('dark', CompappTheme.dark),
  ]) {
    testWidgets('the value is drawn in ink in the $name theme', (tester) async {
      await tester.pumpWidget(host(_counter(), theme: theme));

      final style = tester.widget<Text>(_value).style!;
      expect(style.color, theme.colorScheme.onSurface);
      expect(style.fontFamily, contains('Unbounded'));
    });
  }
}

Finder get _groupFinder => find.byType(AppCounter);
