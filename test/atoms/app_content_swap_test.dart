import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/transitions.dart';

void main() {
  Widget page(
    Widget child, {
    ReduceMotion motion = ReduceMotion.off,
    bool ticking = true,
    TextDirection direction = TextDirection.ltr,
  }) => transitionHost(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppContentSwap(child: child),
        const ProbeBox('below'),
      ],
    ),
    motion: motion,
    ticking: ticking,
    direction: direction,
  );

  ProbeBox box(
    String key, {
    double height = 100,
    double width = 200,
    VoidCallback? onTap,
    FocusNode? focusNode,
  }) => ProbeBox(
    key,
    key: ValueKey(key),
    height: height,
    width: width,
    onTap: onTap,
    focusNode: focusNode,
  );

  final eased = AppMotion.contentSwapCurve.transform(0.5);

  testWidgets('the first build shows the content', (tester) async {
    await tester.pumpWidget(page(box('a')));
    expect(opacityOf(tester, 'a'), 1);
    await expectAtRest(tester);
  });

  testWidgets('a new key fades the old one out and the new one in', (
    tester,
  ) async {
    await tester.pumpWidget(page(box('a')));
    await tester.pumpWidget(page(box('b')));
    expect(opacityOf(tester, 'a'), 1);
    expect(opacityOf(tester, 'b'), 0);

    await tester.pump(AppMotion.contentSwap ~/ 2);
    expect(opacityOf(tester, 'a'), closeTo(1 - eased, 0.001));
    expect(opacityOf(tester, 'b'), closeTo(eased, 0.001));

    await tester.pump(AppMotion.contentSwap ~/ 2);
    await expectAtRest(tester);
    expect(find.text('a'), findsNothing);
    expect(opacityOf(tester, 'b'), 1);
    await expectAtRest(tester);
  });

  testWidgets('the same key is updated in place', (tester) async {
    await tester.pumpWidget(page(box('a')));
    final state = probeState(tester, 'a');
    await tester.pumpWidget(page(const ProbeBox('again', key: ValueKey('a'))));
    expect(probeState(tester, 'again'), same(state));
    expect(opacityOf(tester, 'again'), 1);
    await expectAtRest(tester);
  });

  testWidgets('takes the size of the new content at once', (tester) async {
    await tester.pumpWidget(page(box('tall', height: 300)));
    await tester.pumpWidget(page(box('short', height: 50, width: 80)));

    expect(tester.getSize(find.byType(AppContentSwap)), const Size(80, 50));
    expect(tester.getSize(probe('tall')), const Size(200, 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('hangs the old content from the top start corner', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(page(box('a'), direction: direction));
      await tester.pumpAndSettle();
      await tester.pumpWidget(page(box('b', width: 80), direction: direction));

      final old = tester.getRect(probe('a'));
      final current = tester.getRect(probe('b'));
      expect(old.top, current.top);
      if (direction == TextDirection.ltr) {
        expect(old.left, current.left);
      } else {
        expect(old.right, current.right);
      }
      await tester.pumpAndSettle();
    }
  });

  testWidgets('answers intrinsic sizes with the current content', (
    tester,
  ) async {
    await tester.pumpWidget(page(box('tall', height: 300)));
    await tester.pumpWidget(page(box('short', height: 50, width: 80)));
    final swap = tester.renderObject<RenderBox>(find.byType(AppContentSwap));
    expect(swap.getMaxIntrinsicHeight(200), 50);
    expect(swap.getMinIntrinsicWidth(300), 80);
    expect(swap.getDryLayout(const BoxConstraints()), const Size(80, 50));
  });

  testWidgets('quick changes continue from where each content is', (
    tester,
  ) async {
    await tester.pumpWidget(page(box('a')));
    final state = probeState(tester, 'a');
    await tester.pumpWidget(page(box('b')));
    await tester.pump(AppMotion.contentSwap ~/ 2);
    await tester.pumpWidget(page(box('c')));
    expect(opacityOf(tester, 'a'), closeTo(1 - eased, 0.001));
    expect(opacityOf(tester, 'b'), closeTo(eased, 0.001));
    expect(opacityOf(tester, 'c'), 0);

    await tester.pump(AppMotion.contentSwap ~/ 4);
    final a = opacityOf(tester, 'a');
    await tester.pumpWidget(page(box('a')));
    expect(opacityOf(tester, 'a'), closeTo(a, 0.001));
    expect(probeState(tester, 'a'), same(state));

    await tester.pump(AppMotion.contentSwap);
    await expectAtRest(tester);
    expect(opacityOf(tester, 'a'), 1);
    expect(probeState(tester, 'a'), same(state));
    expect(find.text('b'), findsNothing);
    expect(find.text('c'), findsNothing);
    await expectAtRest(tester);
  });

  testWidgets('the old content takes no taps, focus or semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final node = FocusNode();
    addTearDown(node.dispose);
    var taps = 0;
    await tester.pumpWidget(
      page(box('a', onTap: () => taps++, focusNode: node)),
    );
    node.requestFocus();
    await tester.pump();
    expect(node.hasFocus, isTrue);

    await tester.pumpWidget(page(box('b', width: 50)));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tapAt(const Offset(20, 20));
    await tester.tapAt(const Offset(150, 20));
    expect(taps, 0);
    expect(node.hasFocus, isFalse);
    expect(find.semantics.byLabel('a'), findsNothing);
    expect(find.semantics.byLabel('b'), findsOne);
    semantics.dispose();
  });

  for (final motion in [ReduceMotion.android, ReduceMotion.scope]) {
    testWidgets('reduce motion (${motion.name}): a shorter linear fade', (
      tester,
    ) async {
      await tester.pumpWidget(page(box('a'), motion: motion));
      await tester.pumpWidget(page(box('b'), motion: motion));
      await tester.pump(AppMotion.reducedFade ~/ 2);
      expect(opacityOf(tester, 'a'), closeTo(0.5, 0.001));
      expect(opacityOf(tester, 'b'), closeTo(0.5, 0.001));
      await tester.pump(AppMotion.reducedFade ~/ 2);
      await expectAtRest(tester);
      expect(find.text('a'), findsNothing);
      await expectAtRest(tester);
    });
  }

  testWidgets('settles when reduce motion turns on or tickers stop', (
    tester,
  ) async {
    for (final (motion, ticking) in [
      (ReduceMotion.scope, true),
      (ReduceMotion.off, false),
    ]) {
      await tester.pumpWidget(page(box('a')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(page(box('b')));
      await tester.pump(AppMotion.contentSwap ~/ 2);
      await tester.pumpWidget(page(box('b'), motion: motion, ticking: ticking));
      expect(find.text('a'), findsNothing);
      expect(opacityOf(tester, 'b'), 1);
      await expectAtRest(tester);
    }
  });
}
