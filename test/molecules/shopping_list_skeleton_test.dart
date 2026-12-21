import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/host.dart';

const _label = 'Loading the list';

/// A widget test on a surface tall enough for the whole skeleton.
void _widgets(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    tester.view
      ..physicalSize = const Size(800, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Finder get _root => find.byKey(const Key('shopping.skeleton'));

void main() {
  _widgets('draws the add field blocks over four rows by default', (
    tester,
  ) async {
    await tester.pumpWidget(host(const ShoppingListSkeleton(label: _label)));

    // Two fields and a button, then a tick and two lines for each row.
    expect(find.byType(AppSkeleton), findsNWidgets(3 + 4 * 3));
  });

  _widgets('draws as many rows as it is told, none included', (tester) async {
    for (final rows in [0, 1, 7]) {
      await tester.pumpWidget(
        host(ShoppingListSkeleton(label: _label, rows: rows)),
      );

      expect(
        find.byType(AppSkeleton),
        findsNWidgets(3 + rows * 3),
        reason: '$rows',
      );
    }
  });

  _widgets('a row is a round tick and two lines, as tall as a loaded row', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const ShoppingListSkeleton(label: _label, rows: 1)),
    );

    final skeletons = tester
        .widgetList<AppSkeleton>(find.byType(AppSkeleton))
        .toList();
    final tick = skeletons[3];
    expect(tick.width, AppSizes.minDrawn);
    expect(tick.height, AppSizes.minDrawn);
    expect(tick.shape, AppSkeletonShape.pill);
    final withRow = tester.getSize(_root).height;
    await tester.pumpWidget(
      host(const ShoppingListSkeleton(label: _label, rows: 0)),
    );
    expect(
      withRow - tester.getSize(_root).height,
      greaterThanOrEqualTo(AppSizes.row),
      reason: 'the row is at least as tall as the content of a loaded row',
    );
    expect(
      skeletons[4].height,
      greaterThan(skeletons[5].height),
      reason: 'the name line is taller than the caption line',
    );
  });

  _widgets('the add field blocks mirror the fields and the button', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const ShoppingListSkeleton(label: _label, rows: 0)),
    );

    final blocks = find.byType(AppSkeleton);
    final name = tester.getRect(blocks.at(0));
    final quantity = tester.getRect(blocks.at(1));
    final button = tester.getRect(blocks.at(2));
    expect(name.top, quantity.top);
    expect(name.width, greaterThan(quantity.width));
    expect(button.top, greaterThan(name.bottom));
    expect(button.right, name.left + hostWidth);
    expect(name.height, AppSizes.controlLg);
  });

  _widgets('has the width it is given and takes its height from its '
      'content', (tester) async {
    await tester.pumpWidget(host(const ShoppingListSkeleton(label: _label)));
    final four = tester.getSize(_root);
    await tester.pumpWidget(
      host(const ShoppingListSkeleton(label: _label, rows: 6)),
    );

    expect(tester.getSize(_root).width, hostWidth);
    expect(tester.getSize(_root).height, greaterThan(four.height));
  });

  _widgets('is one live node named by its label, with no node inside', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(const ShoppingListSkeleton(label: _label)));

    expect(semanticsLabels(tester), [_label]);
    final data = tester.getSemantics(_root).getSemanticsData();
    expect(data.label, _label);
    expect(data.flagsCollection.isLiveRegion, isTrue);
    var children = 0;
    tester.getSemantics(_root).visitChildren((_) {
      children++;
      return true;
    });
    expect(children, 0);
    handle.dispose();
  });

  _widgets('a blank label or a negative count is a mistake the debug '
      'build reports', (tester) async {
    expect(() => ShoppingListSkeleton(label: ''), throwsAssertionError);
    expect(
      () => ShoppingListSkeleton(label: _label, rows: -1),
      throwsAssertionError,
    );
  });

  _widgets('shimmers, and stands still when motion is reduced', (tester) async {
    await tester.pumpWidget(host(const ShoppingListSkeleton(label: _label)));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: host(const ShoppingListSkeleton(label: _label)),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  group('large text and narrow columns', () {
    setUpAll(loadBundledFonts);

    for (final width in [320.0, 360.0]) {
      for (final scale in [1.0, 2.0]) {
        for (final direction in TextDirection.values) {
          _widgets('width $width, ${scale}x, ${direction.name}: no '
              'overflow, blocks inside the column', (tester) async {
            await tester.pumpWidget(
              host(
                const ShoppingListSkeleton(label: _label),
                width: width,
                textScale: scale,
                direction: direction,
              ),
            );

            expect(tester.takeException(), isNull);
            final box = tester.getRect(_root);
            for (final block
                in tester.widgetList(find.byType(AppSkeleton)).indexed) {
              final rect = tester.getRect(
                find.byType(AppSkeleton).at(block.$1),
              );
              expect(rect.left, greaterThanOrEqualTo(box.left));
              expect(rect.right, lessThanOrEqualTo(box.right));
            }
          });
        }
      }
    }

    _widgets('mirrors in right-to-left: the tick at the right', (tester) async {
      await tester.pumpWidget(
        host(
          const ShoppingListSkeleton(label: _label, rows: 1),
          direction: TextDirection.rtl,
        ),
      );

      final tick = tester.getRect(find.byType(AppSkeleton).at(3));
      final line = tester.getRect(find.byType(AppSkeleton).at(4));
      expect(tick.left, greaterThan(line.left));
      expect(line.right, lessThan(tick.left));
    });
  });
}
