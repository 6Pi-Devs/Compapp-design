import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/transitions.dart';

void main() {
  Widget page(
    Widget? child, {
    ReduceMotion motion = ReduceMotion.off,
    bool ticking = true,
    bool animateFirstBuild = false,
  }) => transitionHost(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppReveal(animateFirstBuild: animateFirstBuild, child: child),
        const ProbeBox('below'),
      ],
    ),
    motion: motion,
    ticking: ticking,
  );

  final eased = AppMotion.revealCurve.transform(0.5);

  testWidgets('the first build shows the final state', (tester) async {
    await tester.pumpWidget(page(const ProbeBox('block')));

    expect(opacityOf(tester, 'block'), 1);
    expect(probeTop(tester, 'below'), 100);
    await expectAtRest(tester);
  });

  group('animateFirstBuild', () {
    Widget first(
      Widget? child, {
      ReduceMotion motion = ReduceMotion.off,
      bool ticking = true,
    }) =>
        page(child, motion: motion, ticking: ticking, animateFirstBuild: true);

    testWidgets('a child there from the start opens over motion.reveal', (
      tester,
    ) async {
      await tester.pumpWidget(first(const ProbeBox('block')));
      expect(probeTop(tester, 'below'), 0);
      expect(opacityOf(tester, 'block'), 0);
      final state = probeState(tester, 'block');

      await tester.pump(AppMotion.reveal ~/ 2);
      expect(probeTop(tester, 'below'), closeTo(100 * eased, 0.01));
      expect(opacityOf(tester, 'block'), closeTo(eased, 0.001));
      await tester.pump(AppMotion.reveal ~/ 2);
      await expectAtRest(tester);
      expect(probeTop(tester, 'below'), 100);
      expect(opacityOf(tester, 'block'), 1);

      await tester.pumpWidget(first(const ProbeBox('block')));
      expect(probeState(tester, 'block'), same(state));
      await expectAtRest(tester);
    });

    testWidgets('without a child stays at rest, and a later one opens', (
      tester,
    ) async {
      await tester.pumpWidget(first(null));
      expect(probeTop(tester, 'below'), 0);
      await expectAtRest(tester);

      await tester.pumpWidget(first(const ProbeBox('block')));
      await tester.pump(AppMotion.reveal ~/ 2);
      expect(probeTop(tester, 'below'), closeTo(100 * eased, 0.01));
    });

    for (final motion in [ReduceMotion.android, ReduceMotion.scope]) {
      testWidgets('reduce motion (${motion.name}): fades without resizing', (
        tester,
      ) async {
        await tester.pumpWidget(first(const ProbeBox('block'), motion: motion));
        expect(probeTop(tester, 'below'), 100);
        expect(opacityOf(tester, 'block'), 0);
        await tester.pump(AppMotion.reducedFade ~/ 2);
        expect(probeTop(tester, 'below'), 100);
        expect(opacityOf(tester, 'block'), closeTo(0.5, 0.001));
        await tester.pump(AppMotion.reducedFade ~/ 2);
        await expectAtRest(tester);
        expect(opacityOf(tester, 'block'), 1);
      });
    }

    testWidgets('nobody sees is done at once', (tester) async {
      await tester.pumpWidget(first(const ProbeBox('block'), ticking: false));
      await tester.pump();
      expect(opacityOf(tester, 'block'), 1);
      expect(probeTop(tester, 'below'), 100);
      await expectAtRest(tester);
    });

    testWidgets('a live region appears once, on one node', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        first(Semantics(liveRegion: true, child: const ProbeBox('error'))),
      );
      final node = find.semantics.byLabel('error');
      expect(node, findsNothing);

      await tester.pump(const Duration(milliseconds: 16));
      expect(node, findsOne);
      expect(
        node.evaluate().single,
        isSemantics(label: 'error', isLiveRegion: true),
      );
      final id = node.evaluate().single.id;

      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(node.evaluate().single.id, id);
      }
      await expectAtRest(tester);
      semantics.dispose();
    });
  });

  testWidgets('opens and closes over motion.reveal', (tester) async {
    await tester.pumpWidget(page(null));
    expect(probeTop(tester, 'below'), 0);
    await expectAtRest(tester);

    await tester.pumpWidget(page(const ProbeBox('block')));
    expect(probeTop(tester, 'below'), 0);
    await tester.pump(AppMotion.reveal ~/ 2);
    expect(probeTop(tester, 'below'), closeTo(100 * eased, 0.01));
    expect(opacityOf(tester, 'block'), closeTo(eased, 0.001));
    await tester.pump(AppMotion.reveal ~/ 2);
    await expectAtRest(tester);
    expect(probeTop(tester, 'below'), 100);
    await expectAtRest(tester);

    await tester.pumpWidget(page(null));
    expect(probeTop(tester, 'below'), 100);
    await tester.pump(AppMotion.reveal ~/ 2);
    expect(probeTop(tester, 'below'), closeTo(100 * (1 - eased), 0.01));
    await tester.pump(AppMotion.reveal ~/ 2);
    await expectAtRest(tester);
    expect(find.text('block'), findsNothing);
    expect(probeTop(tester, 'below'), 0);
    await expectAtRest(tester);
  });

  testWidgets('comes back from where it is, with its state', (tester) async {
    await tester.pumpWidget(page(const ProbeBox('block')));
    final state = probeState(tester, 'block');

    await tester.pumpWidget(page(null));
    await tester.pump(AppMotion.reveal ~/ 2);
    final top = probeTop(tester, 'below');
    await tester.pumpWidget(page(const ProbeBox('block')));
    expect(probeTop(tester, 'below'), closeTo(top, 0.01));
    expect(probeState(tester, 'block'), same(state));

    await tester.pump(AppMotion.reveal);
    expect(probeTop(tester, 'below'), 100);
    expect(probeState(tester, 'block'), same(state));
  });

  testWidgets('another child while it is shown does not animate', (
    tester,
  ) async {
    await tester.pumpWidget(page(const ProbeBox('one')));
    await tester.pumpWidget(page(const ProbeBox('two')));
    expect(opacityOf(tester, 'two'), 1);
    await expectAtRest(tester);
  });

  testWidgets('a leaving child takes no taps, focus or semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final node = FocusNode();
    addTearDown(node.dispose);
    var taps = 0;
    await tester.pumpWidget(
      page(ProbeBox('block', onTap: () => taps++, focusNode: node)),
    );
    await tester.tapAt(const Offset(10, 10));
    expect(taps, 1);
    node.requestFocus();
    await tester.pump();
    expect(node.hasFocus, isTrue);
    expect(find.semantics.byLabel('block'), findsOne);

    await tester.pumpWidget(page(null));
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('block'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    expect(taps, 1);
    expect(node.hasFocus, isFalse);
    expect(find.semantics.byLabel('block'), findsNothing);
    semantics.dispose();
  });

  for (final motion in [ReduceMotion.android, ReduceMotion.scope]) {
    testWidgets('reduce motion (${motion.name}): fades without resizing', (
      tester,
    ) async {
      await tester.pumpWidget(page(null, motion: motion));

      await tester.pumpWidget(page(const ProbeBox('block'), motion: motion));
      expect(probeTop(tester, 'below'), 100);
      expect(opacityOf(tester, 'block'), 0);
      await tester.pump(AppMotion.reducedFade ~/ 2);
      expect(opacityOf(tester, 'block'), closeTo(0.5, 0.001));
      expect(probeTop(tester, 'below'), 100);
      await tester.pump(AppMotion.reducedFade ~/ 2);
      expect(opacityOf(tester, 'block'), 1);

      await tester.pumpWidget(page(null, motion: motion));
      await tester.pump(AppMotion.reducedFade ~/ 2);
      expect(opacityOf(tester, 'block'), closeTo(0.5, 0.001));
      expect(probeTop(tester, 'below'), 100);
      await tester.pump(AppMotion.reducedFade ~/ 2);
      await expectAtRest(tester);
      expect(probeTop(tester, 'below'), 0);
      await expectAtRest(tester);
    });
  }

  testWidgets('reduce motion that turns off halfway keeps the height still', (
    tester,
  ) async {
    await tester.pumpWidget(page(null, motion: ReduceMotion.scope));
    await tester.pumpWidget(
      page(const ProbeBox('block'), motion: ReduceMotion.scope),
    );
    await tester.pump(AppMotion.reducedFade ~/ 2);
    await tester.pumpWidget(page(const ProbeBox('block')));
    expect(probeTop(tester, 'below'), 100);
  });

  testWidgets('settles when reduce motion turns on or tickers stop', (
    tester,
  ) async {
    for (final (motion, ticking) in [
      (ReduceMotion.scope, true),
      (ReduceMotion.off, false),
    ]) {
      await tester.pumpWidget(page(const ProbeBox('block')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(page(null));
      await tester.pump(AppMotion.reveal ~/ 2);

      await tester.pumpWidget(page(null, motion: motion, ticking: ticking));
      expect(find.text('block'), findsNothing);
      expect(probeTop(tester, 'below'), 0);
      await expectAtRest(tester);
    }
  });

  testWidgets('a change nobody sees is done at once', (tester) async {
    await tester.pumpWidget(page(null, ticking: false));
    await tester.pumpWidget(page(const ProbeBox('block'), ticking: false));
    expect(opacityOf(tester, 'block'), 1);
    expect(probeTop(tester, 'below'), 100);
    await expectAtRest(tester);
  });

  testWidgets('can go away halfway', (tester) async {
    await tester.pumpWidget(page(null));
    await tester.pumpWidget(page(const ProbeBox('block')));
    await tester.pump(AppMotion.reveal ~/ 2);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
    await expectAtRest(tester);
  });
}
