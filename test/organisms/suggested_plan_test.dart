import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/host.dart';

PlanEntryView _entry(String id, {bool ticked = false}) => PlanEntryView(
  id: id,
  title: 'Clean $id',
  caption: 'Room $id',
  tickLabel: 'Add Clean $id',
  ticked: ticked,
);

SuggestedPlanView _view({
  List<PlanEntryView>? entries,
  bool busy = false,
  String title = 'Suggested plan',
}) => SuggestedPlanView(
  title: title,
  entries: entries ?? [_entry('kitchen', ticked: true), _entry('bath')],
  selectedCount: '1 of 2 selected',
  createLabel: 'Create tasks',
  busy: busy,
  busyLabel: busy ? 'Creating' : null,
);

Widget _plan({
  SuggestedPlanView? view,
  void Function(String id, bool ticked)? onToggle,
  VoidCallback? onCreate,
  bool togglesEnabled = true,
  bool createEnabled = true,
}) => SuggestedPlan(
  view: view ?? _view(),
  onToggle: togglesEnabled ? (onToggle ?? (_, _) {}) : null,
  onCreate: createEnabled ? (onCreate ?? () {}) : null,
);

const _create = Key('plan.create');
Finder _tick(String id) => find.byKey(Key('plan.tick.$id'));
Finder _row(String id) => find.byKey(Key('plan.row.$id'));

void main() {
  testWidgets('draws the heading, the rows in order, the count and the '
      'button', (tester) async {
    await tester.pumpWidget(host(_plan()));

    final heading = tester.getRect(find.text('Suggested plan'));
    final kitchen = tester.getRect(_row('kitchen'));
    final bath = tester.getRect(_row('bath'));
    final count = tester.getRect(find.text('1 of 2 selected'));
    final button = tester.getRect(find.byKey(_create));
    expect(heading.bottom, lessThanOrEqualTo(kitchen.top));
    expect(kitchen.bottom, lessThanOrEqualTo(bath.top));
    expect(bath.bottom, lessThanOrEqualTo(count.top));
    expect(count.bottom, lessThanOrEqualTo(button.top));
    expect(tester.widget<AppButton>(find.byKey(_create)).label, 'Create tasks');
    expect(tester.widget<AppTick>(_tick('kitchen')).checked, isTrue);
    expect(tester.widget<AppTick>(_tick('bath')).checked, isFalse);
  });

  testWidgets('a tick sends the id of its entry and its new value', (
    tester,
  ) async {
    final calls = <(String, bool)>[];
    await tester.pumpWidget(
      host(_plan(onToggle: (id, ticked) => calls.add((id, ticked)))),
    );

    await tester.tap(_tick('bath'));
    await tester.tap(_tick('kitchen'));

    expect(calls, [('bath', true), ('kitchen', false)]);
  });

  testWidgets('the button calls onCreate', (tester) async {
    var created = 0;
    await tester.pumpWidget(host(_plan(onCreate: () => created++)));

    await tester.tap(find.byKey(_create));
    await tester.pumpAndSettle();

    expect(created, 1);
  });

  testWidgets('a null onCreate disables the button', (tester) async {
    await tester.pumpWidget(host(_plan(createEnabled: false)));

    expect(tester.widget<AppButton>(find.byKey(_create)).onPressed, isNull);
  });

  testWidgets('a null onToggle disables every tick', (tester) async {
    await tester.pumpWidget(host(_plan(togglesEnabled: false)));

    for (final id in ['kitchen', 'bath']) {
      expect(tester.widget<AppTick>(_tick(id)).onChanged, isNull);
    }
  });

  testWidgets('busy shows the spinner, ignores taps and disables the rows', (
    tester,
  ) async {
    var created = 0;
    final calls = <(String, bool)>[];
    await tester.pumpWidget(
      host(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _plan(
            view: _view(busy: true),
            onToggle: (id, ticked) => calls.add((id, ticked)),
            onCreate: () => created++,
          ),
        ),
      ),
    );

    final button = tester.widget<AppButton>(find.byKey(_create));
    expect(button.loading, isTrue);
    expect(button.loadingSemanticLabel, 'Creating');
    await tester.tap(find.byKey(_create));
    await tester.tap(_tick('bath'), warnIfMissed: false);
    await tester.pump();

    expect(created, 0);
    expect(calls, isEmpty);
    for (final row in tester.widgetList<PlanRow>(find.byType(PlanRow))) {
      expect(row.onToggle, isNull);
    }
  });

  testWidgets('with no entries the card is left out', (tester) async {
    await tester.pumpWidget(host(_plan(view: _view(entries: []))));

    expect(find.byKey(const Key('plan.card')), findsNothing);
    expect(find.byKey(_create), findsOneWidget);
  });

  testWidgets('asserts unique entry ids', (tester) async {
    await tester.pumpWidget(
      host(_plan(view: _view(entries: [_entry('a'), _entry('a')]))),
    );

    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('semantics: a heading, a list of checkable rows, the count in '
      'a live region and the button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(_plan()));

    expect(
      tester.getSemantics(find.text('Suggested plan')),
      isSemantics(isHeader: true, label: 'Suggested plan'),
    );
    expect(
      tester.getSemantics(find.text('Clean bath')),
      isSemantics(hasCheckedState: true, isChecked: false, hasTapAction: true),
    );
    expect(
      tester
          .getSemantics(find.text('1 of 2 selected'))
          .getSemanticsData()
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    final items = semanticsNodes(tester)
        .where((node) => node.role == SemanticsRole.listItem);
    expect(items, hasLength(2));
    expect(
      tester.getSemantics(find.text('Create tasks')),
      isSemantics(isButton: true, label: 'Create tasks', hasTapAction: true),
    );
    handle.dispose();
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const title = 'Plan sugerido para empezar con la casa';
    const longId = 'la cocina, el horno y la nevera también';

    Widget longPlan() => SingleChildScrollView(
      child: _plan(
        view: _view(title: title, entries: [_entry(longId), _entry('bath')]),
      ),
    );

    void expectInside(WidgetTester tester, Finder finder) {
      final viewport = tester.view.physicalSize / tester.view.devicePixelRatio;
      final rect = tester.getRect(finder);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(viewport.width));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(viewport.height));
    }

    for (final (name, theme) in [
      ('light', CompappTheme.light),
      ('dark', CompappTheme.dark),
    ]) {
      for (final direction in TextDirection.values) {
        testWidgets('grows without overflow at 2.0 ($name, $direction)', (
          tester,
        ) async {
          tester.view
            ..physicalSize = const Size(800, 2000)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            host(longPlan(), theme: theme, textScale: 2, direction: direction),
          );

          expect(tester.takeException(), isNull);
          expect(find.text(title), findsOneWidget);
          expect(_row(longId), findsOneWidget);
          expect(_row('bath'), findsOneWidget);
          expectInside(tester, find.text('1 of 2 selected'));
          expectInside(tester, find.byKey(_create));
          expect(
            tester.getRect(find.text('1 of 2 selected')).bottom,
            lessThanOrEqualTo(tester.getRect(find.byKey(_create)).top),
          );
        });
      }
    }
  });
}
