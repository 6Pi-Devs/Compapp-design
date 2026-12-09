import 'dart:math';

import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';
import '../helpers/painted_color.dart';

const _logLabel = 'Log Clean the kitchen again';
const double _inset = AppSpacing.sm + AppSpacing.xs;

TaskRow _row({
  String id = 'kitchen',
  String title = 'Clean the kitchen',
  int ageDays = 3,
  AppIcons icon = AppIcons.tasks,
  String subtitle = 'Carlos · 3 days ago · Kitchen',
  String label = _logLabel,
  VoidCallback? onLogAgain,
}) => TaskRow(
  task: TaskView(id: id, title: title, ageDays: ageDays, icon: icon),
  subtitle: subtitle,
  logAgainSemanticLabel: label,
  onLogAgain: onLogAgain ?? () {},
);

Finder _key(String id) => find.byKey(Key('task.$id'));
Finder get _log => find.byKey(const Key('task.kitchen.logAgain'));

/// The tile: the 48 circle of the glyph and its freshness ring.
Finder get _tile => find
    .ancestor(
      of: find
          .descendant(of: _key('kitchen'), matching: find.byType(AppIcon))
          .first,
      matching: find.byType(CustomPaint),
    )
    .first;

/// The drawn circle of the log button, without the invisible hit padding.
Rect _drawn(WidgetTester tester) => tester.getRect(
  find.descendant(of: _log, matching: find.byType(Material)).first,
);

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('content', () {
    testWidgets('shows the tile with its glyph, the title and the subtitle', (
      tester,
    ) async {
      await tester.pumpWidget(host(_row(icon: AppIcons.dishwasher)));

      expect(find.text('Clean the kitchen'), findsOneWidget);
      expect(find.text('Carlos · 3 days ago · Kitchen'), findsOneWidget);
      final glyph = tester.widget<AppIcon>(
        find.descendant(of: _tile, matching: find.byType(AppIcon)),
      );
      expect(glyph.icon, AppIcons.dishwasher);
      expect(glyph.size, AppSizes.glyphAction);
      expect(tester.getSize(_tile), const Size.square(AppSizes.rowTile));
      expect(find.byType(AppFreshnessBar), findsNothing);
    });

    test('a task without a glyph of its own shows the checklist', () {
      expect(
        const TaskView(id: 'a', title: 'A', ageDays: 0).icon,
        AppIcons.tasks,
      );
    });

    testWidgets('the tile, the texts and the button sit in that order', (
      tester,
    ) async {
      await tester.pumpWidget(host(_row(title: 'Dishes', subtitle: 'Carlos')));
      final row = tester.getRect(_key('kitchen'));
      final tile = tester.getRect(_tile);
      final log = _drawn(tester);

      expect(tile.left - row.left, _inset);
      expect(tester.getRect(find.text('Dishes')).left - tile.right, _inset);
      expect(row.right - log.right, _inset);
      expect(tile.center.dy, closeTo(row.center.dy, 0.01));
      expect(log.center.dy, closeTo(row.center.dy, 0.01));
    });

    testWidgets('alone it is a Clay row at least 72 tall, as wide as given', (
      tester,
    ) async {
      await tester.pumpWidget(host(_row(title: 'Dishes', subtitle: 'Carlos')));

      expect(tester.getSize(_key('kitchen')).width, hostWidth);
      expect(tester.getSize(_key('kitchen')).height, AppSizes.rowTall);
      final clay = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: _key('kitchen'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = clay.decoration as BoxDecoration;
      expect(decoration.boxShadow, AppShadows.clay);
      expect(
        decoration.borderRadius,
        const BorderRadius.all(Radius.circular(AppRadius.row)),
      );
    });

    testWidgets('in a Clay group it paints no surface and is 64 tall', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          AppClay(
            child: _row(title: 'Dishes', subtitle: 'Carlos'),
          ),
        ),
      );

      expect(tester.getSize(_key('kitchen')).height, AppSizes.row);
      expect(tester.getRect(_tile).left, tester.getRect(_key('kitchen')).left);
    });

    testWidgets('the keys are built from the task id', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              _row(id: 'a'),
              _row(id: 'b'),
            ],
          ),
        ),
      );

      expect(_key('a'), findsOneWidget);
      expect(_key('b'), findsOneWidget);
      expect(find.byKey(const Key('task.a.logAgain')), findsOneWidget);
      expect(find.byKey(const Key('task.b.logAgain')), findsOneWidget);
    });

    testWidgets('can be measured by intrinsic sizing, as the goldens do', (
      tester,
    ) async {
      await tester.pumpWidget(host(IntrinsicHeight(child: _row())));

      expect(tester.takeException(), isNull);
    });
  });

  group('look', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;

      testWidgets('title is ink and subtitle muted ($name)', (tester) async {
        await tester.pumpWidget(
          host(
            _row(title: 'Kitchen', subtitle: 'Carlos'),
            theme: theme,
            background: scheme.surface,
          ),
        );

        expect(
          await paintedColorAtCenter(
            tester,
            hostBoundaryKey,
            find.text('Kitchen'),
          ),
          isSameColorAs(scheme.onSurface),
        );
        expect(
          await paintedColorAtCenter(
            tester,
            hostBoundaryKey,
            find.text('Carlos'),
          ),
          isSameColorAs(scheme.onSurfaceVariant),
        );
      });

      /// The painted color on the ring at [turn] of a clock face: 0 at the
      /// top, clockwise.
      Future<Color> ringAt(WidgetTester tester, double turn) {
        final tile = tester.getRect(_tile);
        final box = tester.getRect(find.byKey(hostBoundaryKey));
        const radius = AppSizes.rowTile / 2 - AppSizes.ringStroke / 2;
        final angle = 2 * pi * turn;
        final point =
            tile.center +
            Offset(sin(angle) * radius, -cos(angle) * radius) -
            box.topLeft;
        return paintedColorAt(tester, hostBoundaryKey, point);
      }

      testWidgets('the ring fills the share of its age ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(_row(), theme: theme, background: scheme.surface),
        );

        expect(
          await ringAt(tester, 0.5),
          isSameColorAs(colors.mintInk),
          reason: 'three days fill 60 percent: half way is mint',
        );
        expect(
          await ringAt(tester, 0.75),
          isSameColorAs(scheme.surfaceContainerHigh),
          reason: 'three quarters is the track',
        );
      });

      testWidgets('the ring is mint, ember once stale, never a danger color '
          '($name)', (tester) async {
        for (final age in [0, 1, 3, 9, 60]) {
          await tester.pumpWidget(
            host(
              _row(ageDays: age),
              theme: theme,
              background: scheme.surface,
            ),
          );
          final pixel = await ringAt(tester, 0.1);

          expect(pixel, isNot(isSameColorAs(scheme.error)), reason: '$age');
          expect(
            pixel,
            isSameColorAs(age > 6 ? colors.emberInk : colors.mintInk),
            reason: '$age',
          );
        }
      });

      testWidgets('the ring starts at the top in right to left too ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            _row(),
            theme: theme,
            background: scheme.surface,
            direction: TextDirection.rtl,
          ),
        );

        expect(await ringAt(tester, 0.5), isSameColorAs(colors.mintInk));
        expect(
          await ringAt(tester, 0.75),
          isSameColorAs(scheme.surfaceContainerHigh),
        );
      });
    }
  });

  group('log button', () {
    testWidgets('is a round secondary 48 button with a check', (tester) async {
      await tester.pumpWidget(host(_row()));
      final button = tester.widget<AppButton>(_log);

      expect(button.round, isTrue);
      expect(button.icon, AppIcons.check);
      expect(button.variant, AppButtonVariant.secondary);
      expect(_drawn(tester).size, const Size.square(AppSizes.floatButton));
    });

    testWidgets('a tap calls onLogAgain once, a tap on the row does not', (
      tester,
    ) async {
      var logged = 0;
      await tester.pumpWidget(host(_row(onLogAgain: () => logged++)));

      await tester.tap(find.text('Clean the kitchen'));
      await tester.tap(_tile);
      await tester.pumpAndSettle();
      expect(logged, 0);

      await tester.tap(_log);
      await tester.pumpAndSettle();
      expect(logged, 1);
    });

    testWidgets('takes focus and Enter and Space activate it', (tester) async {
      var logged = 0;
      await tester.pumpWidget(host(_row(onLogAgain: () => logged++)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(logged, 2);
    });
  });

  group('right to left', () {
    testWidgets('the button is at the left and the tile at the right', (
      tester,
    ) async {
      await tester.pumpWidget(host(_row(), direction: TextDirection.rtl));
      final row = tester.getRect(_key('kitchen'));
      final tile = tester.getRect(_tile);

      expect(_drawn(tester).left - row.left, _inset);
      expect(row.right - tile.right, _inset);
      expect(
        tester.getRect(find.text('Clean the kitchen')).right,
        tile.left - _inset,
      );
    });
  });

  group('semantics', () {
    testWidgets('the texts are one node and the log control one button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_row()));

      expect(
        tester
            .getSemantics(find.text('Carlos · 3 days ago · Kitchen'))
            .getSemanticsData()
            .label,
        'Clean the kitchen\nCarlos · 3 days ago · Kitchen',
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_logLabel)),
        isSemantics(
          label: _logLabel,
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(semanticsLabels(tester), [
        'Clean the kitchen\nCarlos · 3 days ago · Kitchen',
        _logLabel,
      ], reason: 'the tile, the ring and the check add nothing');
      handle.dispose();
    });

    testWidgets('the text node is not a button and has no tap action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_row()));

      final data = tester
          .getSemantics(find.text('Clean the kitchen'))
          .getSemanticsData();
      expect(data.flagsCollection.isButton, isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    testWidgets('needs a spoken label for the log button', (tester) async {
      expect(() => _row(label: ''), throwsAssertionError);
    });

    testWidgets('a semantic tap on the log button calls onLogAgain', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var logged = 0;
      await tester.pumpWidget(host(_row(onLogAgain: () => logged++)));

      tester.semantics.tap(find.semantics.byLabel(_logLabel));
      await tester.pumpAndSettle();

      expect(logged, 1);
      handle.dispose();
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;

      test('text reaches 4.5:1 on Clay ($name)', () {
        expectContrast(
          {
            'title': (scheme.onSurface, scheme.surfaceContainerLowest),
            'subtitle': (
              scheme.onSurfaceVariant,
              scheme.surfaceContainerLowest,
            ),
          },
          minimum: 4.5,
          reason: name,
        );
      });

      test('the ring and the glyph reach 3:1 ($name)', () {
        expectContrast(
          {
            'mint/track': (colors.mintInk, scheme.surfaceContainerHigh),
            'ember/track': (colors.emberInk, scheme.surfaceContainerHigh),
            'mint/clay': (colors.mintInk, scheme.surfaceContainerLowest),
            'ember/clay': (colors.emberInk, scheme.surfaceContainerLowest),
            'glyph/clay': (scheme.onSurface, scheme.surfaceContainerLowest),
          },
          minimum: 3,
          reason: name,
        );
      });
    }
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const longTitle = 'Limpiar la cocina y el fregadero después de cenar';
    const longSubtitle = 'María de los Ángeles · hace tres días · Cocina';

    Widget longRow() => _row(
      title: longTitle,
      subtitle: longSubtitle,
      label: 'Registrar de nuevo: Limpiar la cocina',
    );

    testWidgets('wraps and grows at 1.5 and 2.0, tile and button keep size', (
      tester,
    ) async {
      await tester.pumpWidget(host(longRow()));
      final baseTitle = tester.getSize(find.text(longTitle));

      for (final scale in [1.5, 2.0]) {
        await tester.pumpWidget(host(longRow(), textScale: scale));
        final reason = 'at ${scale}x';
        final row = tester.getRect(_key('kitchen'));
        final title = tester.getRect(find.text(longTitle));
        final subtitle = tester.getRect(find.text(longSubtitle));

        expect(tester.takeException(), isNull, reason: reason);
        expect(row.height, greaterThanOrEqualTo(AppSizes.rowTall));
        expect(
          title.height,
          greaterThanOrEqualTo(baseTitle.height * scale - 1),
          reason: '$reason: the text is scaled, never clamped',
        );
        expect(
          title.height,
          greaterThanOrEqualTo(2 * 22 * scale - 1),
          reason: '$reason: the long title wrapped over two lines or more',
        );
        expect(_drawn(tester).size, const Size.square(AppSizes.floatButton));
        expect(tester.getSize(_tile), const Size.square(AppSizes.rowTile));
        for (final (label, box) in [('title', title), ('subtitle', subtitle)]) {
          expect(
            box.right,
            lessThanOrEqualTo(tester.getRect(_log).left),
            reason: '$reason: $label stays clear of the button',
          );
          expect(
            box.left,
            greaterThanOrEqualTo(tester.getRect(_tile).right),
            reason: reason,
          );
        }
        expect(
          subtitle.bottom,
          lessThanOrEqualTo(row.bottom),
          reason: '$reason: nothing is cut below',
        );
      }
    });

    testWidgets('right to left wraps the same way', (tester) async {
      await tester.pumpWidget(
        host(longRow(), textScale: 2, direction: TextDirection.rtl),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.text(longTitle)).left,
        greaterThanOrEqualTo(tester.getRect(_log).right),
      );
    });
  });
}
