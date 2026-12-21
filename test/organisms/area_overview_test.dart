import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/host.dart';

AreaEntryView _area(String id, {int? ageDays = 2}) => AreaEntryView(
  id: id,
  title: 'Title $id',
  lastCleaned: 'Cleaned $id',
  ageDays: ageDays,
);

AreaOverviewView _view({
  List<AreaEntryView>? areas,
  AreaEntryView? unassigned,
  String title = 'Areas',
}) => AreaOverviewView(
  title: title,
  areas: areas ?? [_area('kitchen'), _area('bath', ageDays: 9)],
  unassigned: unassigned,
);

Finder _row(String id) => find.byKey(Key('area.row.$id'));

void main() {
  testWidgets('draws one row per area in order, under the heading', (
    tester,
  ) async {
    await tester.pumpWidget(host(AreaOverview(view: _view())));

    final heading = tester.getRect(find.text('Areas'));
    final kitchen = tester.getRect(_row('kitchen'));
    final bath = tester.getRect(_row('bath'));
    expect(heading.bottom, lessThanOrEqualTo(kitchen.top));
    expect(kitchen.bottom, lessThanOrEqualTo(bath.top));
    expect(find.byType(AppFreshnessBar), findsNWidgets(2));
    expect(find.byKey(const Key('area.overview')), findsOneWidget);
    expect(find.byKey(const Key('area.card')), findsOneWidget);
  });

  testWidgets('the row of the tasks without an area is last, keyed '
      'unassigned and has no bar', (tester) async {
    await tester.pumpWidget(
      host(AreaOverview(view: _view(unassigned: _area('none', ageDays: 4)))),
    );

    final unassigned = _row(AreaOverview.unassignedId);
    expect(unassigned, findsOneWidget);
    expect(_row('none'), findsNothing);
    expect(
      tester.getRect(unassigned).top,
      greaterThanOrEqualTo(tester.getRect(_row('bath')).bottom),
    );
    expect(
      find.descendant(of: unassigned, matching: find.byType(AppFreshnessBar)),
      findsNothing,
    );
    expect(find.text('Title none'), findsOneWidget);
    expect(find.text('Cleaned none'), findsOneWidget);
    expect(find.byType(AppFreshnessBar), findsNWidgets(2));
  });

  testWidgets('the rows are inside a Clay group, so they paint no surface', (
    tester,
  ) async {
    await tester.pumpWidget(host(AreaOverview(view: _view())));

    expect(tester.getSize(_row('kitchen')).height, AppSizes.row);
  });

  testWidgets('only the unassigned row is enough', (tester) async {
    await tester.pumpWidget(
      host(
        AreaOverview(
          view: _view(areas: [], unassigned: _area('none')),
        ),
      ),
    );

    expect(_row(AreaOverview.unassignedId), findsOneWidget);
  });

  testWidgets('asserts at least one row, unique ids and no area keyed '
      'unassigned', (tester) async {
    for (final view in [
      _view(areas: []),
      _view(areas: [_area('a'), _area('a')]),
      _view(areas: [_area(AreaOverview.unassignedId)]),
    ]) {
      await tester.pumpWidget(host(AreaOverview(view: view)));
      expect(tester.takeException(), isAssertionError);
    }
  });

  testWidgets('semantics: a heading node, then a list of one node per row', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(AreaOverview(view: _view(unassigned: _area('none')))),
    );

    expect(
      tester.getSemantics(find.text('Areas')),
      isSemantics(isHeader: true, label: 'Areas'),
    );
    expect(semanticsLabels(tester), [
      'Areas',
      'Title kitchen\nCleaned kitchen',
      'Title bath\nCleaned bath',
      'Title none\nCleaned none',
    ]);
    final list = semanticsNodes(tester)
        .where((node) => node.role == SemanticsRole.list);
    expect(list, hasLength(1));
    final items = semanticsNodes(tester)
        .where((node) => node.role == SemanticsRole.listItem);
    expect(items, hasLength(3));
    handle.dispose();
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    for (final direction in TextDirection.values) {
      testWidgets('grows without overflow at 2.0 ($direction)', (tester) async {
        await tester.pumpWidget(
          host(
            AreaOverview(
              view: _view(
                title: 'Zonas de la casa y cuándo se limpiaron',
                unassigned: _area('none'),
              ),
            ),
            textScale: 2,
            direction: direction,
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(_row(AreaOverview.unassignedId)).bottom,
          lessThanOrEqualTo(
            tester.getRect(find.byKey(const Key('area.card'))).bottom,
          ),
        );
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('dark theme grows without overflow at 2.0 ($direction)', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            AreaOverview(
              view: _view(
                title: 'Zonas de la casa y cuándo se limpiaron',
                unassigned: _area('none'),
              ),
            ),
            theme: CompappTheme.dark,
            textScale: 2,
            direction: direction,
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          find.text('Zonas de la casa y cuándo se limpiaron'),
          findsOneWidget,
        );
        for (final id in ['kitchen', 'bath', AreaOverview.unassignedId]) {
          expect(_row(id), findsOneWidget);
        }
        expect(find.text('Title kitchen'), findsOneWidget);
        expect(find.text('Cleaned none'), findsOneWidget);
        expect(
          tester.getRect(_row(AreaOverview.unassignedId)).bottom,
          lessThanOrEqualTo(
            tester.getRect(find.byKey(const Key('area.card'))).bottom,
          ),
        );
      });
    }
  });
}
