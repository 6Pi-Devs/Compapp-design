import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/transitions.dart';

void main() {
  late Set<String> built;
  late ScrollController scroll;
  final onTap = <String, VoidCallback>{};
  final nodes = <String, FocusNode>{};

  setUp(() {
    built = {};
    scroll = ScrollController();
    onTap.clear();
    nodes.clear();
  });
  tearDown(() => scroll.dispose());

  Widget list(
    List<String> items, {
    ReduceMotion motion = ReduceMotion.off,
    bool ticking = true,
    String suffix = '',
  }) => transitionHost(
    SizedBox(
      width: 200,
      height: 500,
      child: CustomScrollView(
        controller: scroll,
        slivers: [
          AppListTransition<String>(
            items: items,
            idOf: (item) => item,
            itemBuilder: (context, item) {
              built.add(item);
              return ProbeBox(
                '$item$suffix',
                onTap: onTap[item],
                focusNode: nodes[item],
              );
            },
          ),
          const SliverToBoxAdapter(child: ProbeBox('after')),
        ],
      ),
    ),
    motion: motion,
    ticking: ticking,
  );

  final half = AppMotion.rowChange ~/ 2;
  final eased = AppMotion.rowChangeCurve.transform(0.5);

  Map<String, double> tops(WidgetTester tester, List<String> labels) => {
    for (final label in labels) label: probeTop(tester, label),
  };

  void expectTops(WidgetTester tester, Map<String, double> expected) {
    for (final MapEntry(key: label, value: top) in expected.entries) {
      expect(probeTop(tester, label), closeTo(top, 0.01), reason: label);
    }
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(AppMotion.rowChange);
    await tester.pump(const Duration(milliseconds: 1));
    await expectAtRest(tester);
  }

  List<String> many(int count, [String prefix = 'r']) => [
    for (var i = 0; i < count; i++) '$prefix$i',
  ];

  testWidgets('the first build shows the final state', (tester) async {
    await tester.pumpWidget(list(['a', 'b']));
    expectTops(tester, {'a': 0, 'b': 100, 'after': 200});
    expect(opacityOf(tester, 'a'), 1);
    await expectAtRest(tester);
  });

  testWidgets('a new row fades and grows in', (tester) async {
    await tester.pumpWidget(list(['a', 'b']));
    await tester.pumpWidget(list(['a', 'x', 'b']));
    expectTops(tester, {'a': 0, 'x': 100, 'b': 100, 'after': 200});
    expect(opacityOf(tester, 'x'), 0);

    await tester.pump(half);
    expect(opacityOf(tester, 'x'), closeTo(eased, 0.001));
    expectTops(tester, {'b': 100 + 100 * eased, 'after': 200 + 100 * eased});

    await settle(tester);
    expectTops(tester, {'a': 0, 'x': 100, 'b': 200, 'after': 300});
  });

  testWidgets('a removed row fades and shrinks out', (tester) async {
    await tester.pumpWidget(list(['a', 'b', 'c']));
    await tester.pumpWidget(list(['a', 'c']));
    expectTops(tester, {'b': 100, 'c': 200});

    await tester.pump(half);
    expect(opacityOf(tester, 'b'), closeTo(1 - eased, 0.001));
    expectTops(tester, {'b': 100, 'c': 200 - 100 * eased});

    await settle(tester);
    expect(find.text('b'), findsNothing);
    expectTops(tester, {'a': 0, 'c': 100, 'after': 200});
  });

  testWidgets('a reorder moves the rows and keeps their state', (tester) async {
    const rows = ['a', 'b', 'c', 'd'];
    await tester.pumpWidget(list(rows));
    final states = {for (final row in rows) row: probeState(tester, row)};

    await tester.pumpWidget(list(['d', 'b', 'a', 'c']));
    expectTops(tester, {'a': 0, 'b': 100, 'c': 200, 'd': 300});

    await tester.pump(half);
    expectTops(tester, {
      'a': 200 * eased,
      'b': 100,
      'c': 200 + 100 * eased,
      'd': 300 - 300 * eased,
    });

    await settle(tester);
    expectTops(tester, {'d': 0, 'b': 100, 'a': 200, 'c': 300});
    for (final row in rows) {
      expect(probeState(tester, row), same(states[row]), reason: row);
    }
  });

  testWidgets('a moving row is tapped where it is drawn', (tester) async {
    final taps = <String>[];
    onTap['a'] = () => taps.add('a');
    onTap['b'] = () => taps.add('b');
    await tester.pumpWidget(list(['a', 'b']));
    await tester.pumpWidget(list(['b', 'a']));
    await tester.tapAt(const Offset(10, 10));
    expect(taps, ['a']);
    await settle(tester);
    await tester.tapAt(const Offset(10, 10));
    expect(taps, ['a', 'b']);
  });

  testWidgets('a change during another does not jump', (tester) async {
    const all = ['a', 'b', 'c', 'x'];
    await tester.pumpWidget(list(['a', 'b', 'c']));
    await tester.pumpWidget(list(['c', 'x', 'a']));
    await tester.pump(half);
    final before = tops(tester, all);
    final opacities = {for (final row in all) row: opacityOf(tester, row)};

    await tester.pumpWidget(list(['a', 'b', 'c']));
    expectTops(tester, before);
    for (final row in all) {
      expect(opacityOf(tester, row), closeTo(opacities[row]!, 0.001));
    }

    await tester.pump(const Duration(milliseconds: 1));
    for (final MapEntry(key: row, value: top) in before.entries) {
      expect(probeTop(tester, row), closeTo(top, 5), reason: row);
    }
    await settle(tester);
    expect(find.text('x'), findsNothing);
    expectTops(tester, {'a': 0, 'b': 100, 'c': 200, 'after': 300});
  });

  testWidgets('a removed row that returns keeps its state', (tester) async {
    await tester.pumpWidget(list(['a', 'b', 'c']));
    final state = probeState(tester, 'b');
    await tester.pumpWidget(list(['a', 'c']));
    await tester.pump(half);
    await tester.pumpWidget(list(['a', 'b', 'c']));
    expect(probeState(tester, 'b'), same(state));
    await settle(tester);
    expect(probeState(tester, 'b'), same(state));
    expect(opacityOf(tester, 'b'), 1);
    expectTops(tester, {'a': 0, 'b': 100, 'c': 200});
  });

  testWidgets('new items with the same ids are only rebuilt', (tester) async {
    await tester.pumpWidget(list(['a', 'b']));
    await tester.pumpWidget(list(['a', 'b'], suffix: '!'));
    expect(find.text('a!'), findsOneWidget);
    await expectAtRest(tester);
  });

  testWidgets('a leaving row takes no taps, focus or semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    onTap['a'] = () => taps++;
    final node = nodes['a'] = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(list(['a', 'b']));
    node.requestFocus();
    await tester.pump();
    expect(node.hasFocus, isTrue);

    await tester.pumpWidget(list(['b']));
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('a'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    expect(taps, 0);
    expect(node.hasFocus, isFalse);
    expect(find.semantics.byLabel('a'), findsNothing);
    expect(find.semantics.byLabel('b'), findsOne);
    semantics.dispose();
  });

  testWidgets('the index a screen reader hears skips leaving rows', (
    tester,
  ) async {
    int indexOf(String row) => tester
        .widget<IndexedSemantics>(
          find.ancestor(
            of: find.text(row),
            matching: find.byType(IndexedSemantics),
          ),
        )
        .index;
    await tester.pumpWidget(list(['a', 'b', 'c']));
    await tester.pumpWidget(list(['a', 'c']));
    expect(indexOf('c'), 1);
  });

  testWidgets('goes from empty to filled and back', (tester) async {
    await tester.pumpWidget(list([]));
    expect(probeTop(tester, 'after'), 0);
    await tester.pumpWidget(list(['a', 'b']));
    expect(probeTop(tester, 'after'), 0);
    await settle(tester);
    expect(probeTop(tester, 'after'), 200);
    await tester.pumpWidget(list([]));
    expect(probeTop(tester, 'after'), 200);
    await settle(tester);
    expect(find.text('a'), findsNothing);
    expect(probeTop(tester, 'after'), 0);
  });

  group('scrolled', () {
    Future<void> scrollTo(WidgetTester tester, double offset) async {
      scroll.jumpTo(offset);
      await tester.pump();
    }

    for (final (name, offset, removed) in [
      ('far above', 1550.0, ['r0', 'r1']),
      ('one just above', 1550.0, ['r14']),
      ('the first visible one', 1550.0, ['r15']),
      ('many above', 1550.0, many(8)),
      ('every unbuilt one', 1550.0, many(12)),
      ('every unbuilt one and a built one', 1550.0, many(13)),
    ]) {
      testWidgets('removing rows ($name) does not jump or lose state', (
        tester,
      ) async {
        final rows = many(40);
        await tester.pumpWidget(list(rows));
        await scrollTo(tester, offset);
        const visible = ['r15', 'r16', 'r17', 'r18', 'r19'];
        final before = tops(tester, visible);
        final states = {
          for (final row in visible) row: probeState(tester, row),
        };

        await tester.pumpWidget(
          list([
            for (final row in rows)
              if (!removed.contains(row)) row,
          ]),
        );
        expectTops(tester, before);
        for (final row in visible) {
          expect(probeState(tester, row), same(states[row]), reason: row);
        }
        await settle(tester);
        // The cache extent also builds r12, which ends where it starts.
        final built = {'r12', 'r13', 'r14', ...visible}.any(removed.contains);
        if (!built) expectTops(tester, before);

        await scrollTo(tester, 200);
        scroll.position.moveTo(0);
        await tester.pumpAndSettle();
        expect(scroll.offset, 0);
        final left = rows.where((row) => !removed.contains(row)).toList();
        expectTops(tester, {left[0]: 0, left[1]: 100});
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('inserting rows above does not jump', (tester) async {
      await tester.pumpWidget(list(many(40)));
      await scrollTo(tester, 1550);
      const visible = ['r15', 'r16', 'r17', 'r18'];
      final before = tops(tester, visible);
      await tester.pumpWidget(list(['x', 'y', ...many(40)]));
      expectTops(tester, before);
      await settle(tester);
      expectTops(tester, before);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a visible row that moves to the start leaves the others', (
      tester,
    ) async {
      await tester.pumpWidget(list(many(40)));
      await scrollTo(tester, 3000);
      final rows = many(40).skip(5).toList();
      await tester.pumpWidget(list(rows));
      await settle(tester);
      const above = ['r30', 'r31'];
      final before = tops(tester, above);

      await tester.pumpWidget(
        list(['r32', ...rows.where((row) => row != 'r32')]),
      );
      expectTops(tester, before);
      await settle(tester);
      expect(probeTop(tester, 'r33') - probeTop(tester, 'r31'), 100);
      scroll.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.text('r32'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('removing most rows ends inside the list', (tester) async {
      await tester.pumpWidget(list(many(40)));
      await scrollTo(tester, 3000);
      await tester.pumpWidget(list(many(3)));
      await tester.pumpAndSettle();
      expect(scroll.offset, 0);
      expectTops(tester, {'r0': 0, 'r1': 100, 'r2': 200, 'after': 300});
      expect(tester.takeException(), isNull);
    });
  });

  group('lazy', () {
    testWidgets('builds few of a thousand new rows', (tester) async {
      await tester.pumpWidget(list(['a']));
      await tester.pumpWidget(list([...many(1000), 'a']));
      await settle(tester);
      expect(built.length, lessThan(40));
    });

    testWidgets('builds few when a thousand rows go', (tester) async {
      await tester.pumpWidget(list([...many(1000), 'a']));
      await tester.pumpWidget(list(['a']));
      await settle(tester);
      expect(built.length, lessThan(40));
      expect(probeTop(tester, 'a'), 0);
    });

    testWidgets('only the first rows of a change grow', (tester) async {
      const max = AppListTransition.maxGrowingRows;
      await tester.pumpWidget(list([]));
      await tester.pumpWidget(list(many(max + 1)));
      expect(find.text('r${max - 1}'), findsNothing);
      expect(find.text('r${max - 1}', skipOffstage: false), findsOneWidget);
      expect(probeTop(tester, 'r$max'), 0);
      expect(tester.getSize(probe('r$max')).height, 100);
      expect(probeTop(tester, 'after'), 100);
      expect(opacityOf(tester, 'r$max'), 0);
    });
  });

  group('reduce motion', () {
    for (final motion in [ReduceMotion.android, ReduceMotion.scope]) {
      testWidgets('(${motion.name}) rows only fade', (tester) async {
        await tester.pumpWidget(list(['a', 'b', 'c'], motion: motion));
        await tester.pumpWidget(list(['c', 'x', 'a'], motion: motion));
        final still = tops(tester, ['a', 'b', 'c', 'x']);
        expect(still['c'], 0);
        expect(opacityOf(tester, 'x'), 0);

        await tester.pump(AppMotion.reducedFade ~/ 2);
        expectTops(tester, still);
        expect(opacityOf(tester, 'x'), closeTo(0.5, 0.001));
        expect(opacityOf(tester, 'b'), closeTo(0.5, 0.001));

        await tester.pump(AppMotion.reducedFade ~/ 2);
        await expectAtRest(tester);
        expect(find.text('b'), findsNothing);
        expectTops(tester, {'c': 0, 'x': 100, 'a': 200, 'after': 300});
        await expectAtRest(tester);
      });
    }

    testWidgets('turned on halfway settles at once', (tester) async {
      await tester.pumpWidget(list(['a', 'b', 'c']));
      await tester.pumpWidget(list(['c', 'x', 'a']));
      await tester.pump(half);
      await tester.pumpWidget(
        list(['c', 'x', 'a'], motion: ReduceMotion.scope),
      );
      expect(find.text('b'), findsNothing);
      expectTops(tester, {'c': 0, 'x': 100, 'a': 200, 'after': 300});
      await expectAtRest(tester);
    });
  });

  testWidgets('settles when its tickers stop, and does not start then', (
    tester,
  ) async {
    await tester.pumpWidget(list(['a', 'b']));
    await tester.pumpWidget(list(['b', 'a']));
    await tester.pump(half);
    await tester.pumpWidget(list(['b', 'a'], ticking: false));
    expectTops(tester, {'b': 0, 'a': 100});
    await expectAtRest(tester);

    await tester.pumpWidget(list(['a', 'c'], ticking: false));
    expect(find.text('b'), findsNothing);
    expectTops(tester, {'a': 0, 'c': 100, 'after': 200});
    await expectAtRest(tester);
  });

  testWidgets('can go away halfway', (tester) async {
    await tester.pumpWidget(list(['a', 'b']));
    await tester.pumpWidget(list(['b', 'c']));
    await tester.pump(half);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
    await expectAtRest(tester);
  });

  testWidgets('two rows with the same id assert', (tester) async {
    await tester.pumpWidget(list(['a', 'a']));
    expect(tester.takeException(), isA<AssertionError>());
  });

  testWidgets('a row that moves does not paint outside the viewport', (
    tester,
  ) async {
    await tester.pumpWidget(list(many(7)));
    await tester.pumpWidget(list(['r6', 'r0']));
    final sliver = tester.renderObject<RenderSliver>(
      find.byType(AppListTransition<String>),
    );
    expect(sliver.geometry!.hasVisualOverflow, isTrue);
    await settle(tester);
    expect(sliver.geometry!.hasVisualOverflow, isFalse);
  });
}
