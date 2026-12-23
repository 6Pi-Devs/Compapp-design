import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';
import '../helpers/painted_color.dart';

const _tickLabel = 'Mark as bought';
const _deleteLabel = 'Remove Milk';
const _busyLabel = 'Saving';
const _rowLabel = 'Milk\n2 litres\nAdded by Ana';

ShoppingEntryView _entry({
  String id = 'milk',
  String name = 'Milk',
  String? quantity = '2 litres',
  String addedBy = 'Added by Ana',
  bool ticked = false,
  bool busy = false,
}) => ShoppingEntryView(
  id: id,
  name: name,
  quantity: quantity,
  addedBy: addedBy,
  ticked: ticked,
  busy: busy,
);

ShoppingRow _row({
  ShoppingEntryView? entry,
  ValueChanged<bool>? onToggle,
  bool enabled = true,
  VoidCallback? onDelete,
}) {
  final shown = entry ?? _entry();
  return ShoppingRow(
    entry: shown,
    onToggle: enabled ? (onToggle ?? (_) {}) : null,
    onDelete: onDelete ?? () {},
    tickLabel: _tickLabel,
    deleteLabel: _deleteLabel,
    busyLabel: shown.busy ? _busyLabel : null,
  );
}

/// A list that drops the row once it is deleted, as the app must do in the
/// same frame for a `Dismissible`.
class _Removable extends StatefulWidget {
  const new({required this.entry, required this.onDelete, this.enabled = true});

  final ShoppingEntryView entry;
  final VoidCallback onDelete;
  final bool enabled;

  @override
  State<_Removable> createState() => _RemovableState();
}

class _RemovableState extends State<_Removable> {
  bool _shown = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_shown)
          _row(
            entry: widget.entry,
            enabled: widget.enabled,
            onDelete: () {
              widget.onDelete();
              setState(() => _shown = false);
            },
          ),
      ],
    );
  }
}

/// A shopping list as the app builds it: rows with their gap inside an
/// [AppListTransition], and an entry dropped in the same frame as `onDelete`.
class _ShoppingList extends StatefulWidget {
  const new({required this.entries, this.onDelete, super.key});

  /// The ids of the entries at first, each a list of the ids of its rows.
  final List<List<String>> entries;

  /// Called instead of dropping the row.
  final void Function(String id)? onDelete;

  @override
  State<_ShoppingList> createState() => _ShoppingListState();
}

class _ShoppingListState extends State<_ShoppingList> {
  late List<List<String>> _entries = widget.entries;

  bool has(String id) => _entries.any((rows) => rows.contains(id));

  void remove(String id) => setState(
    () => _entries = [
      for (final rows in _entries)
        if (rows.any((row) => row != id))
          [
            for (final row in rows)
              if (row != id) row,
          ],
    ],
  );

  void restore(int index, String id) =>
      setState(() => _entries = [..._entries]..insert(index, [id]));

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 500,
      child: CustomScrollView(
        slivers: [
          AppListTransition<List<String>>(
            items: _entries,
            idOf: (rows) => rows.last,
            itemBuilder: (context, rows) => Column(
              children: [
                for (final id in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _row(
                      entry: _entry(id: id, name: id),
                      onDelete: () => (widget.onDelete ?? remove)(id),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Finder _rowKey(String id) => find.byKey(Key('shopping.row.$id'));
Finder _tickKey(String id) => find.byKey(Key('shopping.tick.$id'));
Finder _deleteKey(String id) => find.byKey(Key('shopping.delete.$id'));

SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.text('Milk'));

final int _deleteId = CustomSemanticsAction.getIdentifier(
  const CustomSemanticsAction(label: _deleteLabel),
);

List<int> _customActions(WidgetTester tester) =>
    _node(tester).getSemanticsData().customSemanticsActionIds ?? const [];

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('content', () {
    testWidgets('shows the tick, the name, the quantity, the caption and the '
        'delete button', (tester) async {
      await tester.pumpWidget(host(_row()));

      expect(_tickKey('milk'), findsOneWidget);
      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('2 litres'), findsOneWidget);
      expect(find.text('Added by Ana'), findsOneWidget);
      final button = tester.widget<AppButton>(_deleteKey('milk'));
      expect(button.round, isTrue);
      expect(button.icon, AppIcons.trash);
      expect(button.variant, AppButtonVariant.secondary);
    });

    testWidgets('has no quantity text when the entry has none', (tester) async {
      await tester.pumpWidget(host(_row(entry: _entry(quantity: null))));

      expect(find.text('2 litres'), findsNothing);
      expect(
        find.descendant(of: _rowKey('milk'), matching: find.byType(Text)),
        findsNWidgets(2),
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
        expect(_deleteKey(id), findsOneWidget);
        expect(find.byKey(ValueKey('shopping.dismiss.$id')), findsOneWidget);
      }
    });

    testWidgets('alone it is a Clay row at least 72 tall', (tester) async {
      await tester.pumpWidget(host(_row()));

      expect(
        tester.getSize(_rowKey('milk')).height,
        greaterThanOrEqualTo(AppSizes.rowTall),
      );
      final clay = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: _rowKey('milk'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((clay.decoration as BoxDecoration).boxShadow, AppShadows.clay);
    });

    testWidgets('in a Clay group it paints no surface of its own', (
      tester,
    ) async {
      await tester.pumpWidget(host(AppClay(child: _row())));

      expect(tester.getSize(_rowKey('milk')).height, AppSizes.row);
      expect(
        tester.getRect(_tickKey('milk')).left,
        tester.getRect(_rowKey('milk')).left,
      );
    });

    testWidgets('can be measured by intrinsic sizing, as the goldens do', (
      tester,
    ) async {
      await tester.pumpWidget(host(IntrinsicHeight(child: _row())));

      expect(tester.takeException(), isNull);
    });
  });

  group('ticked', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      testWidgets('strikes the name through in ink-muted ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            _row(entry: _entry(ticked: true)),
            theme: theme,
            background: scheme.surface,
          ),
        );

        final style = tester.widget<Text>(find.text('Milk')).style!;
        expect(style.decoration, TextDecoration.lineThrough);
        expect(
          await paintedColorAtCenter(
            tester,
            hostBoundaryKey,
            find.text('Milk'),
          ),
          isSameColorAs(scheme.onSurfaceVariant),
        );
        expect(
          tester.widget<AppTick>(find.byType(AppTick)).checked,
          isTrue,
          reason: 'the check of the tick is the cue that is not colour',
        );
      });

      testWidgets('an entry to buy has its name in ink ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(_row(), theme: theme, background: scheme.surface),
        );

        expect(
          tester.widget<Text>(find.text('Milk')).style!.decoration,
          isNot(TextDecoration.lineThrough),
        );
        expect(
          await paintedColorAtCenter(
            tester,
            hostBoundaryKey,
            find.text('Milk'),
          ),
          isSameColorAs(scheme.onSurface),
        );
      });

      test('every text keeps 4.5:1 on Clay ($name)', () {
        expectContrast(
          {
            'name': (scheme.onSurface, scheme.surfaceContainerLowest),
            'ticked, quantity, caption': (
              scheme.onSurfaceVariant,
              scheme.surfaceContainerLowest,
            ),
          },
          minimum: 4.5,
          reason: name,
        );
      });
    }
  });

  group('tick', () {
    testWidgets('a tap on the tick calls onToggle with the other value', (
      tester,
    ) async {
      final calls = <bool>[];
      await tester.pumpWidget(host(_row(onToggle: calls.add)));
      await tester.tap(_tickKey('milk'));
      await tester.pumpWidget(
        host(_row(entry: _entry(ticked: true), onToggle: calls.add)),
      );
      await tester.tap(_tickKey('milk'));

      expect(calls, [true, false]);
    });

    testWidgets('a busy row ignores the tick', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(
        host(_row(entry: _entry(busy: true), onToggle: calls.add)),
      );
      await tester.tap(_tickKey('milk'), warnIfMissed: false);

      expect(calls, isEmpty);
      expect(tester.widget<AppTick>(find.byType(AppTick)).busy, isTrue);
    });
  });

  group('row tap', () {
    // The row, not one of its controls: its texts, its padding and the space
    // between the texts and the delete button.
    List<Offset> body(WidgetTester tester) {
      final row = tester.getRect(_rowKey('milk'));
      return [
        tester.getCenter(find.text('Milk')),
        tester.getCenter(find.text('Added by Ana')),
        row.centerLeft + const Offset(4, 0),
        row.topCenter + const Offset(0, 2),
        Offset(
          tester.getRect(_deleteKey('milk')).left - 4,
          tester.getCenter(_deleteKey('milk')).dy,
        ),
      ];
    }

    for (final (name, wrap) in <(String, Widget Function(Widget))>[
      ('alone', (row) => row),
      ('in a Clay group', (row) => AppClay(child: row)),
    ]) {
      testWidgets('calls onToggle with the other value $name', (tester) async {
        final calls = <bool>[];
        await tester.pumpWidget(host(wrap(_row(onToggle: calls.add))));
        final points = body(tester);
        for (final point in points) {
          await tester.tapAt(point);
        }

        expect(calls, List.filled(points.length, true));
      });
    }

    testWidgets('unticks a ticked entry', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(
        host(_row(entry: _entry(ticked: true), onToggle: calls.add)),
      );
      await tester.tap(find.text('Milk'));

      expect(calls, [false]);
    });

    testWidgets('a tap on the delete button does not toggle', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(host(_row(onToggle: calls.add)));
      await tester.tap(_deleteKey('milk'));
      await tester.pumpAndSettle();

      expect(calls, isEmpty);
    });

    testWidgets('a swipe does not toggle', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(host(_row(onToggle: calls.add)));
      await tester.drag(find.text('Milk'), const Offset(-100, 0));
      await tester.pumpAndSettle();

      expect(calls, isEmpty);
    });

    testWidgets('a busy row ignores it', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(
        host(_row(entry: _entry(busy: true), onToggle: calls.add)),
      );
      for (final point in body(tester)) {
        await tester.tapAt(point);
      }

      expect(calls, isEmpty);
    });

    testWidgets('a disabled row ignores it', (tester) async {
      await tester.pumpWidget(host(_row(enabled: false)));
      for (final point in body(tester)) {
        await tester.tapAt(point);
      }

      expect(tester.takeException(), isNull);
    });
  });

  group('press', () {
    Offset corner(WidgetTester tester) => tester.getTopLeft(_rowKey('milk'));

    /// Whether the row moves while a pointer is down at [point]. It waits a
    /// fixed time, since the spinner of a busy row never settles.
    Future<bool> scales(WidgetTester tester, Offset point) async {
      const long = Duration(seconds: 1);
      final rest = corner(tester);
      final gesture = await tester.startGesture(point);
      await tester.pump();
      await tester.pump(long);
      final pressed = corner(tester);
      await gesture.cancel();
      await tester.pump();
      await tester.pump(long);
      return pressed != rest;
    }

    testWidgets('a press on the body scales the row', (tester) async {
      await tester.pumpWidget(host(_row()));

      expect(await scales(tester, tester.getCenter(find.text('Milk'))), isTrue);
    });

    testWidgets('a press on the tick or the delete button does not scale the '
        'row', (tester) async {
      await tester.pumpWidget(host(_row()));

      for (final control in [_tickKey('milk'), _deleteKey('milk')]) {
        expect(await scales(tester, tester.getCenter(control)), isFalse);
      }
    });

    for (final (state, entry, enabled) in [
      ('busy', _entry(busy: true), true),
      ('disabled', _entry(), false),
    ]) {
      testWidgets('a $state row does not scale', (tester) async {
        await tester.pumpWidget(host(_row(entry: entry, enabled: enabled)));

        for (final target in [find.text('Milk'), _tickKey('milk')]) {
          expect(await scales(tester, tester.getCenter(target)), isFalse);
        }
      });
    }
  });

  group('delete', () {
    testWidgets('the visible button calls onDelete', (tester) async {
      var deleted = 0;
      await tester.pumpWidget(host(_row(onDelete: () => deleted++)));

      await tester.tap(_deleteKey('milk'));
      await tester.pumpAndSettle();

      expect(deleted, 1);
    });

    testWidgets('keyboard focus reaches the tick and then the delete button', (
      tester,
    ) async {
      var deleted = 0;
      final toggles = <bool>[];
      await tester.pumpWidget(
        host(_row(onToggle: toggles.add, onDelete: () => deleted++)),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(toggles, [true]);
      expect(deleted, 1);
    });

    for (final direction in TextDirection.values) {
      testWidgets('a fling from the end removes the entry ($direction)', (
        tester,
      ) async {
        var deleted = 0;
        await tester.pumpWidget(
          host(
            _Removable(entry: _entry(), onDelete: () => deleted++),
            direction: direction,
          ),
        );

        final towardsStart = direction == TextDirection.ltr
            ? const Offset(-300, 0)
            : const Offset(300, 0);
        await tester.fling(find.text('Milk'), towardsStart, 1000);
        await tester.pumpAndSettle();

        expect(deleted, 1);
        expect(_rowKey('milk'), findsNothing);
      });

      testWidgets('a fling towards the end does nothing ($direction)', (
        tester,
      ) async {
        var deleted = 0;
        await tester.pumpWidget(
          host(
            _Removable(entry: _entry(), onDelete: () => deleted++),
            direction: direction,
          ),
        );

        final towardsEnd = direction == TextDirection.ltr
            ? const Offset(300, 0)
            : const Offset(-300, 0);
        await tester.fling(find.text('Milk'), towardsEnd, 1000);
        await tester.pumpAndSettle();

        expect(deleted, 0);
        expect(_rowKey('milk'), findsOneWidget);
      });
    }

    for (final (state, entry, enabled) in [
      ('busy', _entry(busy: true), true),
      ('disabled', _entry(), false),
    ]) {
      testWidgets('there is no swipe while $state', (tester) async {
        var deleted = 0;
        await tester.pumpWidget(
          host(
            _Removable(
              entry: entry,
              enabled: enabled,
              onDelete: () => deleted++,
            ),
          ),
        );

        await tester.fling(find.text('Milk'), const Offset(-300, 0), 1000);
        await tester.pump(const Duration(seconds: 1));

        expect(deleted, 0);
        expect(_rowKey('milk'), findsOneWidget);
      });
    }

    testWidgets('the swipe uncovers a calm surface, not a danger colour', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(_Removable(entry: _entry(), onDelete: () {})),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Milk')),
      );
      // The first move only wins the drag over the tap of the row.
      await gesture.moveBy(const Offset(-kDragSlopDefault, 0));
      await gesture.moveBy(const Offset(-120, 0));
      await tester.pump();

      final background = find.descendant(
        of: find.byType(Dismissible),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AppIcon &&
              widget.icon == AppIcons.trash &&
              widget.semanticLabel == null &&
              find
                  .descendant(
                    of: _deleteKey('milk'),
                    matching: find.byWidget(widget),
                  )
                  .evaluate()
                  .isEmpty,
        ),
      );
      expect(background, findsOneWidget);
      final fill = tester.widget<DecoratedBox>(
        find
            .ancestor(of: background, matching: find.byType(DecoratedBox))
            .first,
      );
      final scheme = CompappTheme.light.colorScheme;
      expect(
        (fill.decoration as BoxDecoration).color,
        isSameColorAs(scheme.surfaceContainerHigh),
      );
      expect(
        (fill.decoration as BoxDecoration).color,
        isNot(isSameColorAs(scheme.error)),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('inside a list transition', () {
    final list = GlobalKey<_ShoppingListState>();
    const step = Duration(milliseconds: 16);
    final half = AppMotion.rowChange ~/ 2;
    final eased = AppMotion.rowChangeCurve.transform(0.5);

    Widget shoppingList({
      List<List<String>> entries = const [
        ['a'],
        ['b'],
        ['c'],
      ],
      void Function(String id)? onDelete,
      bool reduceMotion = false,
    }) => host(
      AppAccessibilityScope(
        reduceMotion: reduceMotion ? true : null,
        child: _ShoppingList(key: list, entries: entries, onDelete: onDelete),
      ),
    );

    double top(WidgetTester tester, String id) =>
        tester.getTopLeft(_rowKey(id)).dy;

    Future<void> settle(WidgetTester tester) async {
      await tester.pump(AppMotion.rowChange);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    }

    /// Swipes [id] away and pumps up to the frame that drops it. Returns where
    /// [below] was in the frame before.
    Future<double> swipe(
      WidgetTester tester,
      String id, {
      required String below,
    }) async {
      await tester.drag(find.text(id), const Offset(-300, 0));
      var before = top(tester, below);
      while (list.currentState!.has(id)) {
        before = top(tester, below);
        await tester.pump(step);
      }
      return before;
    }

    testWidgets('a swipe throws nothing and only the gap is left to close', (
      tester,
    ) async {
      await tester.pumpWidget(shoppingList());
      final place = top(tester, 'b');

      final before = await swipe(tester, 'b', below: 'c');

      expect(tester.takeException(), isNull);
      expect(find.text('b'), findsNothing);
      expect(top(tester, 'c'), closeTo(before, 0.01));
      final gap = before - place;
      expect(gap, closeTo(AppSpacing.sm, 1));

      await tester.pump(half);
      expect(top(tester, 'c'), closeTo(before - gap * eased, 0.01));

      await settle(tester);
      expect(top(tester, 'c'), place);
    });

    for (final semantic in [false, true]) {
      final name = semantic ? 'the delete action' : 'the delete button';
      testWidgets('$name fades and shrinks the row out', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(shoppingList());
        final place = top(tester, 'b');
        final start = top(tester, 'c');

        if (semantic) {
          tester.semantics.performAction(
            find.semantics.byLabel('b\n2 litres\nAdded by Ana'),
            SemanticsAction.customAction,
            args: _deleteId,
          );
        } else {
          await tester.tap(_deleteKey('b'));
        }
        await tester.pump();
        expect(find.text('b'), findsOneWidget);
        expect(top(tester, 'c'), start);

        await tester.pump(half);
        expect(find.text('b'), findsOneWidget);
        expect(
          top(tester, 'c'),
          closeTo(start - (start - place) * eased, 0.01),
        );

        await settle(tester);
        expect(find.text('b'), findsNothing);
        expect(top(tester, 'c'), place);
        handle.dispose();
      });
    }

    for (final (moment, wait) in [
      ('while it leaves', half),
      ('after it left', AppMotion.rowChange * 2),
    ]) {
      testWidgets('a swiped entry restored $moment shows in full and can be '
          'swiped again', (tester) async {
        await tester.pumpWidget(shoppingList());
        final size = tester.getSize(_rowKey('b'));
        final place = top(tester, 'b');
        final start = top(tester, 'c');
        await swipe(tester, 'b', below: 'c');
        await tester.pump(wait);
        final before = top(tester, 'c');

        list.currentState!.restore(1, 'b');
        await tester.pump();
        expect(top(tester, 'c'), closeTo(before, 0.01));
        await settle(tester);

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_rowKey('b')), size);
        expect(top(tester, 'b'), place);
        expect(top(tester, 'c'), start);

        await swipe(tester, 'b', below: 'c');
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.text('b'), findsNothing);
        expect(top(tester, 'c'), place);
      });
    }

    testWidgets('an entry dropped by the app during the swipe leaves too', (
      tester,
    ) async {
      var swiped = 0;
      await tester.pumpWidget(shoppingList(onDelete: (_) => swiped++));
      final place = top(tester, 'b');

      await tester.drag(find.text('b'), const Offset(-300, 0));
      for (var i = 0; i < 20; i++) {
        await tester.pump(step);
      }
      expect(swiped, 0);
      list.currentState!.remove('b');
      await tester.pump();
      while (swiped == 0) {
        await tester.pump(step);
      }
      // Any rebuild of the list would build the leaving rows again.
      await tester.pumpWidget(shoppingList(onDelete: (_) => swiped++));

      expect(tester.takeException(), isNull);
      await settle(tester);
      expect(find.text('b'), findsNothing);
      expect(top(tester, 'c'), place);
    });

    testWidgets('an entry that stays after one of its rows is swiped still '
        'animates when it goes', (tester) async {
      await tester.pumpWidget(
        shoppingList(
          entries: const [
            ['a', 'b'],
            ['c'],
          ],
        ),
      );
      await swipe(tester, 'a', below: 'c');
      await settle(tester);

      await tester.tap(_deleteKey('b'));
      await tester.pump();
      await tester.pump(half);

      expect(find.text('b'), findsOneWidget);
      await settle(tester);
      expect(find.text('b'), findsNothing);
    });

    for (final motion in [false, true]) {
      testWidgets('under reduce motion (scope: $motion) a swipe leaves no gap '
          'to close', (tester) async {
        if (!motion) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(shoppingList(reduceMotion: motion));
        final place = top(tester, 'b');

        await swipe(tester, 'b', below: 'c');

        expect(tester.takeException(), isNull);
        expect(top(tester, 'c'), place);
        await tester.pump(AppMotion.reducedFade);
        await settle(tester);
        expect(top(tester, 'c'), place);
      });
    }
  });

  group('semantics', () {
    testWidgets('the row is one checkable node with its texts and actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_row()));

      final data = _node(tester).getSemanticsData();
      expect(data.label, 'Milk\n2 litres\nAdded by Ana');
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
      expect(_customActions(tester), contains(_deleteId));
      expect(semanticsLabels(tester), [
        'Milk\n2 litres\nAdded by Ana',
      ], reason: 'the tick, the delete button and the swipe add no node');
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

    testWidgets('a semantic tap toggles and the custom action deletes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final toggles = <bool>[];
      var deleted = 0;
      await tester.pumpWidget(
        host(_row(onToggle: toggles.add, onDelete: () => deleted++)),
      );

      final row = find.semantics.byLabel(_rowLabel);
      tester.semantics
        ..performAction(row, SemanticsAction.tap)
        ..performAction(row, SemanticsAction.customAction, args: _deleteId);

      expect(toggles, [true]);
      expect(deleted, 1);
      handle.dispose();
    });

    testWidgets('disabled has no tap but keeps the delete action', (
      tester,
    ) async {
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
      expect(_customActions(tester), contains(_deleteId));
      handle.dispose();
    });

    testWidgets('busy says so as its value in a live region and ignores a '
        'semantic tap', (tester) async {
      final handle = tester.ensureSemantics();
      final toggles = <bool>[];
      await tester.pumpWidget(
        host(_row(entry: _entry(busy: true), onToggle: toggles.add)),
      );

      final node = _node(tester);
      final data = node.getSemanticsData();
      expect(data.value, _busyLabel);
      expect(data.flagsCollection.isLiveRegion, isTrue);
      tester.semantics.performAction(
        find.semantics.byLabel(_rowLabel),
        SemanticsAction.tap,
        checkForAction: false,
      );
      expect(toggles, isEmpty);
      handle.dispose();
    });

    test('needs spoken labels for the tick and the delete action', () {
      expect(
        () => ShoppingRow(
          entry: _entry(),
          onToggle: null,
          onDelete: () {},
          tickLabel: '',
          deleteLabel: _deleteLabel,
        ),
        throwsAssertionError,
      );
      expect(
        () => ShoppingRow(
          entry: _entry(),
          onToggle: null,
          onDelete: () {},
          tickLabel: _tickLabel,
          deleteLabel: '',
        ),
        throwsAssertionError,
      );
    });
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const longName =
        'Leche semidesnatada sin lactosa de la marca de siempre, la azul';
    const longCaption = 'Añadido por María de los Ángeles hace un momento';

    Widget longRow() => _row(
      entry: _entry(
        name: longName,
        quantity: '6 bricks de un litro',
        addedBy: longCaption,
      ),
    );

    for (final direction in TextDirection.values) {
      testWidgets('wraps without overflow at 2.0, tick and button keep size '
          '($direction)', (tester) async {
        await tester.pumpWidget(host(longRow(), direction: direction));
        final base = tester.getSize(find.text(longName));

        await tester.pumpWidget(
          host(longRow(), textScale: 2, direction: direction),
        );

        expect(tester.takeException(), isNull);
        final name = tester.getRect(find.text(longName));
        final row = tester.getRect(_rowKey('milk'));
        expect(name.height, greaterThanOrEqualTo(base.height * 2 - 1));
        expect(
          tester.getSize(_tickKey('milk')),
          const Size.square(AppSizes.minTarget),
        );
        expect(
          tester.getRect(find.text(longCaption)).bottom,
          lessThanOrEqualTo(row.bottom),
        );
        final button = tester.getRect(_deleteKey('milk'));
        if (direction == TextDirection.ltr) {
          expect(name.right, lessThanOrEqualTo(button.left));
        } else {
          expect(name.left, greaterThanOrEqualTo(button.right));
        }
      });
    }
  });
}
