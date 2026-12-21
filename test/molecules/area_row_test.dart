import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';

AreaEntryView _area({
  String id = 'kitchen',
  String title = 'Kitchen',
  String lastCleaned = 'Cleaned 3 days ago',
  int? ageDays = 3,
}) => AreaEntryView(
  id: id,
  title: title,
  lastCleaned: lastCleaned,
  ageDays: ageDays,
);

Finder _rowKey(String id) => find.byKey(Key('area.row.$id'));

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('content', () {
    testWidgets('shows the title, the caption and the freshness bar', (
      tester,
    ) async {
      await tester.pumpWidget(host(AreaRow(area: _area())));

      expect(find.text('Kitchen'), findsOneWidget);
      expect(find.text('Cleaned 3 days ago'), findsOneWidget);
      final bar = tester.widget<AppFreshnessBar>(find.byType(AppFreshnessBar));
      expect(bar.ageDays, 3);
      expect(bar.semanticLabel, isNull);
    });

    testWidgets('a null age draws no bar', (tester) async {
      await tester.pumpWidget(
        host(AreaRow(area: _area(lastCleaned: 'Never cleaned', ageDays: null))),
      );

      expect(find.byType(AppFreshnessBar), findsNothing);
      expect(find.text('Never cleaned'), findsOneWidget);
    });

    for (final age in [0, 400]) {
      testWidgets('an age of $age draws the bar', (tester) async {
        await tester.pumpWidget(host(AreaRow(area: _area(ageDays: age))));

        expect(
          tester.widget<AppFreshnessBar>(find.byType(AppFreshnessBar)).ageDays,
          age,
        );
      });
    }

    testWidgets('the key is built from the area id', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              AreaRow(area: _area(id: 'a')),
              AreaRow(area: _area(id: 'b')),
            ],
          ),
        ),
      );

      expect(_rowKey('a'), findsOneWidget);
      expect(_rowKey('b'), findsOneWidget);
    });

    testWidgets('alone it is a Clay row at least 72 tall', (tester) async {
      await tester.pumpWidget(host(AreaRow(area: _area())));

      expect(
        tester.getSize(_rowKey('kitchen')).height,
        greaterThanOrEqualTo(AppSizes.rowTall),
      );
      final clay = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: _rowKey('kitchen'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((clay.decoration as BoxDecoration).boxShadow, AppShadows.clay);
    });

    testWidgets('in a Clay group it paints no surface of its own', (
      tester,
    ) async {
      await tester.pumpWidget(host(AppClay(child: AreaRow(area: _area()))));

      expect(tester.getSize(_rowKey('kitchen')).height, AppSizes.row);
    });

    testWidgets('can be measured by intrinsic sizing, as the goldens do', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(IntrinsicHeight(child: AreaRow(area: _area()))),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('semantics', () {
    testWidgets('the row is one node with no action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(AreaRow(area: _area())));

      final node = tester.getSemantics(find.text('Kitchen'));
      expect(node.label, 'Kitchen\nCleaned 3 days ago');
      expect(node, isSemantics(hasTapAction: false, hasLongPressAction: false));
      expect(semanticsLabels(tester), ['Kitchen\nCleaned 3 days ago']);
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

      testWidgets('the texts use ink and ink-muted ($name)', (tester) async {
        await tester.pumpWidget(host(AreaRow(area: _area()), theme: theme));

        expect(
          tester.widget<Text>(find.text('Kitchen')).style!.color,
          scheme.onSurface,
        );
        expect(
          tester.widget<Text>(find.text('Cleaned 3 days ago')).style!.color,
          scheme.onSurfaceVariant,
        );
      });
    }
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const longTitle = 'Salón con el ventanal grande y el sofá de siempre';
    const longCaption = 'Limpiado hace 9 días por María de los Ángeles';

    Widget longRow() => AreaRow(
      area: _area(title: longTitle, lastCleaned: longCaption, ageDays: 9),
    );

    for (final direction in TextDirection.values) {
      testWidgets('wraps without overflow at 2.0 and the bar follows the '
          'reading direction ($direction)', (tester) async {
        await tester.pumpWidget(host(longRow(), direction: direction));
        final base = tester.getSize(find.text(longTitle));

        await tester.pumpWidget(
          host(longRow(), textScale: 2, direction: direction),
        );

        expect(tester.takeException(), isNull);
        final title = tester.getRect(find.text(longTitle));
        final row = tester.getRect(_rowKey('kitchen'));
        expect(title.height, greaterThanOrEqualTo(base.height * 2 - 1));
        final bar = tester.getRect(find.byType(AppFreshnessBar));
        expect(bar.height, AppSizes.freshnessBar);
        expect(bar.top, greaterThanOrEqualTo(title.bottom));
        expect(bar.bottom, lessThanOrEqualTo(row.bottom));
        if (direction == TextDirection.ltr) {
          expect(bar.left, title.left);
        } else {
          expect(bar.right, title.right);
        }
      });
    }
  });
}
