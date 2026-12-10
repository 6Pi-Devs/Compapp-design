import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';

/// A pill of glass in a fixed box, so the error widget of a failing surface
/// fits the column.
Widget _glass(int index) => SizedBox(
  height: 40,
  child: AppGlass(
    key: ValueKey('glass.$index'),
    shape: AppGlassShape.pill,
    child: Text('Glass $index'),
  ),
);

Future<void> _pump(WidgetTester tester, List<Widget> children) =>
    tester.pumpWidget(host(Column(children: children)));

List<BackdropKey?> _backdropKeys(WidgetTester tester) => [
  for (final element in find.byType(BackdropFilter).evaluate())
    (element.renderObject! as RenderBackdropFilter).backdropKey,
];

void main() {
  testWidgets('its surfaces share one backdrop', (tester) async {
    await _pump(tester, [
      AppGlassGroup(
        child: Column(children: [for (var i = 0; i < 3; i++) _glass(i)]),
      ),
    ]);

    final keys = _backdropKeys(tester);
    expect(keys, hasLength(3));
    expect(keys.first, isNotNull);
    expect(keys.toSet(), hasLength(1));
  });

  testWidgets('keeps its backdrop when it rebuilds', (tester) async {
    Widget screen() => AppGlassGroup(child: _glass(0));
    await _pump(tester, [screen()]);
    final before = _backdropKeys(tester).single;

    await _pump(tester, [screen()]);

    expect(_backdropKeys(tester).single, same(before));
  });

  testWidgets('two groups read two backdrops', (tester) async {
    await _pump(tester, [
      AppGlassGroup(child: _glass(0)),
      AppGlassGroup(child: _glass(1)),
    ]);

    final keys = _backdropKeys(tester);
    expect(keys.toSet(), hasLength(2));
  });

  testWidgets('fails in debug builds on a fourth surface', (tester) async {
    await _pump(tester, [
      AppGlassGroup(
        child: Column(children: [for (var i = 0; i < 4; i++) _glass(i)]),
      ),
    ]);

    final error = tester.takeException();
    expect(error, isA<FlutterError>());
    expect(
      (error as FlutterError).message,
      contains('More than 3 glass surfaces are mounted in one AppGlassGroup'),
    );
  });

  testWidgets('counts the Clay fallback too', (tester) async {
    await tester.pumpWidget(
      AppAccessibilityScope(
        reduceTransparency: true,
        child: host(
          AppGlassGroup(
            child: Column(children: [for (var i = 0; i < 4; i++) _glass(i)]),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isA<FlutterError>());
  });

  testWidgets('frees the place of a surface that leaves', (tester) async {
    await _pump(tester, [
      AppGlassGroup(
        child: Column(children: [for (var i = 0; i < 3; i++) _glass(i)]),
      ),
    ]);
    await _pump(tester, [
      AppGlassGroup(
        child: Column(children: [for (var i = 0; i < 2; i++) _glass(i)]),
      ),
    ]);
    await _pump(tester, [
      AppGlassGroup(child: Column(children: [_glass(0), _glass(1), _glass(5)])),
    ]);

    expect(tester.takeException(), isNull);
  });

  testWidgets('a rebuild that replaces its three surfaces does not count '
      'the old and the new ones together', (tester) async {
    Widget group({required bool wrapped}) => AppGlassGroup(
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            if (wrapped)
              Padding(padding: EdgeInsets.zero, child: _glass(i))
            else
              _glass(i),
        ],
      ),
    );
    await _pump(tester, [group(wrapped: false)]);
    await _pump(tester, [group(wrapped: true)]);

    expect(tester.takeException(), isNull);
    expect(find.byType(BackdropFilter), findsNWidgets(3));
  });

  testWidgets('three surfaces in each of two groups are fine', (tester) async {
    await _pump(tester, [
      for (var group = 0; group < 2; group++)
        AppGlassGroup(
          child: Column(
            children: [for (var i = 0; i < 3; i++) _glass(group * 3 + i)],
          ),
        ),
    ]);

    expect(tester.takeException(), isNull);
  });

  group('hidden tabs', () {
    Widget tab(int tabIndex, {required bool visible, int surfaces = 3}) =>
        Offstage(
          offstage: !visible,
          child: TickerMode(
            enabled: visible,
            child: Column(
              children: [
                for (var i = 0; i < surfaces; i++) _glass(tabIndex * 10 + i),
              ],
            ),
          ),
        );

    Widget tabs(int selected, {int surfaces = 3}) => AppGlassGroup(
      child: Stack(
        children: [
          for (var t = 0; t < 2; t++)
            tab(t, visible: t == selected, surfaces: surfaces),
        ],
      ),
    );

    testWidgets('do not count towards the budget', (tester) async {
      await _pump(tester, [tabs(0)]);

      expect(tester.takeException(), isNull);
      expect(find.byType(BackdropFilter), findsNWidgets(3));
    });

    testWidgets('swap with the visible tab without tripping it, whichever '
        'updates first', (tester) async {
      await _pump(tester, [tabs(0)]);
      await _pump(tester, [tabs(1)]);
      await _pump(tester, [tabs(0)]);
      await _pump(tester, [tabs(1)]);

      expect(tester.takeException(), isNull);
    });

    testWidgets('still trip it when a visible tab holds a fourth surface', (
      tester,
    ) async {
      await _pump(tester, [tabs(0, surfaces: 4)]);

      expect(tester.takeException(), isA<FlutterError>());
    });

    testWidgets('trip it when the tab that shows holds a fourth surface', (
      tester,
    ) async {
      await _pump(tester, [tabs(0, surfaces: 2)]);
      await _pump(tester, [tabs(1, surfaces: 2)]);
      expect(tester.takeException(), isNull);

      await _pump(tester, [
        AppGlassGroup(
          child: Stack(
            children: [
              tab(0, visible: true, surfaces: 2),
              tab(1, visible: true, surfaces: 2),
            ],
          ),
        ),
      ]);

      final error = tester.takeException();
      expect(error, isA<FlutterError>());
      expect(
        (error! as FlutterError).message,
        contains('More than 3 glass surfaces'),
      );
    });
  });

  testWidgets('draws nothing and adds no semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, [const AppGlassGroup(child: Text('Kitchen'))]);

    expect(semanticsLabels(tester), ['Kitchen']);
    expect(
      find.descendant(
        of: find.byType(AppGlassGroup),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
    handle.dispose();
  });
}
