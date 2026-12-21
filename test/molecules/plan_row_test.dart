import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';

const _tickLabel = 'Add Clean the kitchen to the plan';
const _rowLabel = 'Clean the kitchen\nKitchen · every week';

PlanEntryView _entry({
  String id = 'kitchen',
  String title = 'Clean the kitchen',
  String? caption = 'Kitchen · every week',
  bool ticked = false,
}) => PlanEntryView(
  id: id,
  title: title,
  caption: caption,
  tickLabel: _tickLabel,
  ticked: ticked,
);

PlanRow _row({
  PlanEntryView? entry,
  ValueChanged<bool>? onToggle,
  bool enabled = true,
}) => PlanRow(
  entry: entry ?? _entry(),
  onToggle: enabled ? (onToggle ?? (_) {}) : null,
);

Finder _rowKey(String id) => find.byKey(Key('plan.row.$id'));
Finder _tickKey(String id) => find.byKey(Key('plan.tick.$id'));

SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.text('Clean the kitchen'));

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('content', () {
    testWidgets('shows the tick, the title and the caption', (tester) async {
      await tester.pumpWidget(host(_row()));

      expect(_tickKey('kitchen'), findsOneWidget);
      expect(find.text('Clean the kitchen'), findsOneWidget);
      expect(find.text('Kitchen · every week'), findsOneWidget);
      expect(
        tester.widget<AppTick>(_tickKey('kitchen')).semanticLabel,
        _tickLabel,
      );
    });

    testWidgets('has no caption text when the entry has none', (tester) async {
      await tester.pumpWidget(host(_row(entry: _entry(caption: null))));

      expect(
        find.descendant(of: _rowKey('kitchen'), matching: find.byType(Text)),
        findsOneWidget,
      );
    });

    testWidgets('the keys are built from the entry id', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              _row(entry: _entry(id: 'a')),
              _row(entry: _entry(id: 'b')),
            ],
          ),
        ),
      );

      for (final id in ['a', 'b']) {
        expect(_rowKey(id), findsOneWidget);
        expect(_tickKey(id), findsOneWidget);
      }
    });

    testWidgets('in a Clay group it paints no surface of its own', (
      tester,
    ) async {
      await tester.pumpWidget(host(AppClay(child: _row())));

      expect(tester.getSize(_rowKey('kitchen')).height, AppSizes.row);
    });

    for (final (name, theme) in themes) {
      testWidgets('a ticked entry keeps its text in ink, not struck through '
          '($name)', (tester) async {
        await tester.pumpWidget(
          host(_row(entry: _entry(ticked: true)), theme: theme),
        );

        final style = tester
            .widget<Text>(find.text('Clean the kitchen'))
            .style!;
        expect(style.decoration, isNot(TextDecoration.lineThrough));
        expect(style.color, theme.colorScheme.onSurface);
        expect(tester.widget<AppTick>(_tickKey('kitchen')).checked, isTrue);
      });
    }
  });

  group('tick', () {
    testWidgets('a tap on the tick calls onToggle with the other value', (
      tester,
    ) async {
      final calls = <bool>[];
      await tester.pumpWidget(host(_row(onToggle: calls.add)));
      await tester.tap(_tickKey('kitchen'));
      await tester.pumpWidget(
        host(_row(entry: _entry(ticked: true), onToggle: calls.add)),
      );
      await tester.tap(_tickKey('kitchen'));

      expect(calls, [true, false]);
    });

    testWidgets('a null onToggle disables the tick', (tester) async {
      await tester.pumpWidget(host(_row(enabled: false)));

      expect(tester.widget<AppTick>(_tickKey('kitchen')).onChanged, isNull);
    });

    testWidgets('the keyboard reaches the tick and Enter ticks it', (
      tester,
    ) async {
      final calls = <bool>[];
      await tester.pumpWidget(host(_row(onToggle: calls.add)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(calls, [true]);
    });
  });

  group('semantics', () {
    testWidgets('the row is one checkable node with its texts', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_row()));

      expect(_node(tester).label, _rowLabel);
      expect(
        _node(tester),
        isSemantics(
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(_node(tester).hintOverrides?.onTapHint, _tickLabel);
      expect(semanticsLabels(tester), [
        _rowLabel,
      ], reason: 'the tick adds no node');
      handle.dispose();
    });

    testWidgets('a ticked row reports checked', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_row(entry: _entry(ticked: true))));

      expect(
        _node(tester),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      handle.dispose();
    });

    testWidgets('a semantic tap toggles', (tester) async {
      final handle = tester.ensureSemantics();
      final calls = <bool>[];
      await tester.pumpWidget(host(_row(onToggle: calls.add)));

      tester.semantics.performAction(
        find.semantics.byLabel(_rowLabel),
        SemanticsAction.tap,
      );

      expect(calls, [true]);
      handle.dispose();
    });

    testWidgets('disabled reports it and has no tap', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_row(enabled: false)));

      expect(
        _node(tester),
        isSemantics(
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      test('every text keeps 4.5:1 on Clay ($name)', () {
        expectContrast(
          {
            'title': (scheme.onSurface, scheme.surfaceContainerLowest),
            'caption': (scheme.onSurfaceVariant, scheme.surfaceContainerLowest),
          },
          minimum: 4.5,
          reason: name,
        );
      });
    }
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const longTitle =
        'Aspirar el salón, también debajo del sofá y la alfombra grande';
    const longCaption = 'Salón con el ventanal grande · cada semana';

    Widget longRow() => _row(
      entry: _entry(title: longTitle, caption: longCaption),
    );

    for (final direction in TextDirection.values) {
      testWidgets('wraps without overflow at 2.0 and the tick keeps its size '
          '($direction)', (tester) async {
        await tester.pumpWidget(host(longRow(), direction: direction));
        final base = tester.getSize(find.text(longTitle));

        await tester.pumpWidget(
          host(longRow(), textScale: 2, direction: direction),
        );

        expect(tester.takeException(), isNull);
        final title = tester.getRect(find.text(longTitle));
        final tick = tester.getRect(_tickKey('kitchen'));
        expect(title.height, greaterThanOrEqualTo(base.height * 2 - 1));
        expect(tick.size, const Size.square(AppSizes.minTarget));
        expect(
          tester.getRect(find.text(longCaption)).bottom,
          lessThanOrEqualTo(tester.getRect(_rowKey('kitchen')).bottom),
        );
        if (direction == TextDirection.ltr) {
          expect(tick.right, lessThanOrEqualTo(title.left));
        } else {
          expect(tick.left, greaterThanOrEqualTo(title.right));
        }
      });
    }
  });
}
