import 'dart:math' as math;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';

const _spoken = 'Washer, in use by Carlos, 24 minutes left';
const _width = 160.0;

const _carlos = MemberView(
  id: 'carlos',
  name: 'Carlos',
  initials: 'C',
  joinOrder: 1,
  semanticLabel: 'Carlos',
);

Widget _tile({
  ItemStatus status = ItemStatus.others,
  String name = 'Washer',
  String? statusLabel,
  String? caption = 'Usually 20 min',
  String? numeral = '12',
  double? level = 0.5,
  MemberView? holder = _carlos,
  String? actionLabel = 'Go',
  String? overdueLabel,
  VoidCallback? onTap,
  VoidCallback? onLongPress,
  bool busy = false,
}) => ItemBeacon(
  size: ItemBeaconSize.large,
  item: ItemView(id: 'washer', name: name, icon: AppIcons.washer),
  status: status,
  statusLabel:
      statusLabel ??
      switch (status) {
        ItemStatus.free => 'Free',
        ItemStatus.mine => 'min left',
        ItemStatus.others => 'Carlos · 24 min left',
      },
  semanticLabel: _spoken,
  onTap: onTap ?? () {},
  onLongPress: onLongPress,
  busy: busy,
  busySemanticLabel: busy ? 'Updating' : null,
  caption: caption,
  numeral: numeral,
  level: level,
  holder: holder,
  actionLabel: actionLabel,
  overdueLabel: overdueLabel,
);

Finder get _button => find.byType(TextButton);
Finder get _liquid => find.byType(AppLiquidFill);

/// The surface of the tile: the decoration under the liquid and the button.
BoxDecoration _surface(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .ancestor(of: _button, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

void main() {
  final theme = CompappTheme.light;
  final scheme = theme.colorScheme;
  final colors = theme.extension<AppColors>()!;

  Widget hosted(Widget tile, {double textScale = 1}) =>
      host(tile, textScale: textScale, width: _width);

  group('states', () {
    testWidgets('free: Clay, the word in a mint chip, the caption, a play '
        'pill, no liquid and no orb', (tester) async {
      await tester.pumpWidget(hosted(_tile(status: ItemStatus.free)));

      expect(_surface(tester).color, scheme.surfaceContainerLowest);
      expect(find.text('Free'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Free')).style!.color,
        colors.mintInk,
      );
      expect(find.byType(AppStatusDot), findsOneWidget);
      expect(find.text('Usually 20 min'), findsOneWidget);
      expect(find.text('Go'), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is AppIcon && w.icon == AppIcons.play),
        findsOneWidget,
      );
      expect(_liquid, findsNothing);
      expect(find.byType(AppPebble), findsNothing);
    });

    testWidgets('mine: an iris tile, iris-deep liquid at the level, the '
        'numeral before the words, a light pill', (tester) async {
      await tester.pumpWidget(hosted(_tile(status: ItemStatus.mine)));

      expect(_surface(tester).color, scheme.primary);
      final liquid = tester.widget<AppLiquidFill>(_liquid);
      expect((liquid.color, liquid.level), (colors.irisDeep, 0.5));
      expect(find.text('12 min left', findRichText: true), findsOneWidget);
      expect(find.text('Usually 20 min'), findsNothing);
      expect(find.byType(AppPebble), findsOneWidget);
      final pill = find
          .ancestor(of: find.text('Go'), matching: find.byType(DecoratedBox))
          .first;
      expect(
        (tester.widget<DecoratedBox>(pill).decoration as BoxDecoration).color,
        scheme.onPrimary,
      );
      expect(find.text('Go'), findsOneWidget);
    });

    testWidgets('others: Clay, liquid tinted with the holder light, the '
        'orb, the words and a nudge pill', (tester) async {
      await tester.pumpWidget(hosted(_tile()));

      expect(_surface(tester).color, scheme.surfaceContainerLowest);
      expect(
        tester.widget<AppLiquidFill>(_liquid).color,
        Color.lerp(
          scheme.surfaceContainerLowest,
          colors.lightAt(1),
          AppDecor.liquidTint,
        ),
      );
      expect(tester.widget<AppPebble>(find.byType(AppPebble)).joinOrder, 1);
      expect(find.text('Carlos · 24 min left'), findsOneWidget);
      expect(find.text('12', findRichText: true), findsNothing);
      expect(
        find.byWidgetPredicate((w) => w is AppIcon && w.icon == AppIcons.nudge),
        findsOneWidget,
      );
    });

    testWidgets('without a holder the liquid of others is tinted iris', (
      tester,
    ) async {
      await tester.pumpWidget(hosted(_tile(holder: null)));

      expect(
        tester.widget<AppLiquidFill>(_liquid).color,
        Color.lerp(
          scheme.surfaceContainerLowest,
          scheme.primary,
          AppDecor.liquidTint,
        ),
      );
      expect(find.byType(AppPebble), findsNothing);
    });

    testWidgets('without a level or a label there is no liquid or pill', (
      tester,
    ) async {
      await tester.pumpWidget(
        hosted(_tile(status: ItemStatus.mine, level: null, actionLabel: null)),
      );

      expect(_liquid, findsNothing);
      expect(find.text('Go'), findsNothing);
    });

    testWidgets('is a tile radius plate, at least size.item-tile tall, as '
        'wide as it is given, with the key of the item', (tester) async {
      await tester.pumpWidget(hosted(_tile()));

      expect(
        _surface(tester).borderRadius,
        BorderRadius.circular(AppRadius.tile),
      );
      final size = tester.getSize(find.byKey(const Key('item.beacon.washer')));
      expect(size.width, _width);
      expect(size.height, greaterThanOrEqualTo(AppSizes.itemTile));
    });

    testWidgets('the pill sits at the bottom of the tile', (tester) async {
      await tester.pumpWidget(hosted(_tile(status: ItemStatus.free)));

      final tile = tester.getRect(_button);
      final pill = tester.getRect(
        find
            .ancestor(of: find.text('Go'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect(pill.height, greaterThanOrEqualTo(AppSizes.controlMd));
      expect(tile.bottom - pill.bottom, moreOrLessEquals(12, epsilon: 0.01));
    });
  });

  group('overdue', () {
    const late = 'Should have finished by now';

    double turn(WidgetTester tester) {
      final rotations = tester.widgetList<Transform>(
        find.ancestor(of: _button, matching: find.byType(Transform)),
      );
      return rotations
          .map((t) => t.transform.getRotation().entry(1, 0).abs())
          .fold(0, (a, b) => a > b ? a : b);
    }

    for (final status in [ItemStatus.mine, ItemStatus.others]) {
      testWidgets('${status.name}: ember-soft with an ember border, the words '
          'in ember-ink, no liquid', (tester) async {
        await tester.pumpWidget(
          hosted(_tile(status: status, overdueLabel: late)),
        );

        final surface = _surface(tester);
        expect(surface.color, colors.emberSoft);
        expect(
          surface.border,
          Border.all(color: colors.ember, width: AppSizes.borderControl),
        );
        expect(
          tester.widget<Text>(find.text(late)).style!.color,
          colors.emberInk,
        );
        expect(_liquid, findsNothing);
      });
    }

    testWidgets('a free item ignores the words', (tester) async {
      await tester.pumpWidget(
        hosted(_tile(status: ItemStatus.free, overdueLabel: late)),
      );

      expect(find.text(late), findsNothing);
      expect(_surface(tester).color, scheme.surfaceContainerLowest);
    });

    testWidgets('wiggles at once and every 6 s, and stops after three times', (
      tester,
    ) async {
      await tester.pumpWidget(hosted(_tile(overdueLabel: late)));

      var wiggles = 0;
      var moving = false;
      for (var ms = 0; ms < 30000; ms += 50) {
        await tester.pump(const Duration(milliseconds: 50));
        final now = turn(tester) > 0.001;
        if (now && !moving) wiggles++;
        moving = now;
        expect(
          turn(tester),
          lessThanOrEqualTo(
            math.sin(AppMotion.wiggleAngle * math.pi / 180) + 1e-6,
          ),
        );
      }

      expect(wiggles, AppMotion.wiggleTimes);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('does not wiggle under reduce motion', (tester) async {
      await tester.pumpWidget(
        AppAccessibilityScope(
          reduceMotion: true,
          child: hosted(_tile(overdueLabel: late)),
        ),
      );

      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(turn(tester), 0);
      }
      expect(find.text(late), findsOneWidget);
    });
  });

  group('finish', () {
    Color surfaceColor(WidgetTester tester) => _surface(tester).color!;

    double chipOpacity(WidgetTester tester) => tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text('Free'), matching: find.byType(Opacity))
              .first,
        )
        .opacity;

    testWidgets('drains, then cools from iris to Clay while the chip springs '
        'in', (tester) async {
      await tester.pumpWidget(hosted(_tile(status: ItemStatus.mine)));
      await tester.pump(AppMotion.liquidRise);
      await tester.pumpWidget(hosted(_tile(status: ItemStatus.free)));

      expect(surfaceColor(tester), scheme.primary);
      final draining = tester.widget<AppLiquidFill>(_liquid);
      expect((draining.running, draining.color), (false, colors.irisDeep));
      expect(chipOpacity(tester), 0);

      await tester.pump(AppMotion.liquidDrain);
      expect(
        surfaceColor(tester),
        scheme.primary,
        reason: 'the tile cools only once the liquid is gone',
      );
      expect(chipOpacity(tester), greaterThan(0.9));

      await tester.pump(AppMotion.liquidCool ~/ 2);
      expect(surfaceColor(tester), isNot(scheme.primary));
      expect(surfaceColor(tester), isNot(scheme.surfaceContainerLowest));

      await tester.pumpAndSettle();
      expect(surfaceColor(tester), scheme.surfaceContainerLowest);
      expect(_liquid, findsNothing);
      expect(chipOpacity(tester), 1);
    });

    testWidgets('cross-fades in 150 ms under reduce motion', (tester) async {
      Widget reduced(ItemStatus status) => AppAccessibilityScope(
        reduceMotion: true,
        child: hosted(_tile(status: status)),
      );
      await tester.pumpWidget(reduced(ItemStatus.mine));
      await tester.pumpWidget(reduced(ItemStatus.free));

      expect(surfaceColor(tester), scheme.primary);
      await tester.pump(AppMotion.liquidCoolReduced.duration);
      await tester.pump();
      expect(surfaceColor(tester), scheme.surfaceContainerLowest);
      expect(chipOpacity(tester), 1);
      expect(
        tester
            .widget<Transform>(
              find
                  .ancestor(
                    of: find.text('Free'),
                    matching: find.byType(Transform),
                  )
                  .first,
            )
            .transform,
        Matrix4.identity(),
        reason: 'no scale under reduce motion',
      );
    });

    testWidgets('someone else finishing is not a finish of yours', (
      tester,
    ) async {
      await tester.pumpWidget(hosted(_tile()));
      await tester.pumpWidget(hosted(_tile(status: ItemStatus.free)));

      expect(surfaceColor(tester), scheme.surfaceContainerLowest);
      expect(_liquid, findsNothing);
    });
  });

  group('untracked', () {
    Widget row({
      bool floating = false,
      VoidCallback? onTap,
      bool busy = false,
    }) => ItemBeacon(
      size: ItemBeaconSize.large,
      item: const ItemView(
        id: 'fridge',
        name: 'Fridge',
        icon: AppIcons.dishwasher,
      ),
      status: ItemStatus.free,
      statusLabel: 'No usage tracking',
      semanticLabel: 'Fridge, no usage tracking',
      onTap: onTap ?? () {},
      busy: busy,
      busySemanticLabel: busy ? 'Updating' : null,
      caption: 'Usually 20 min',
      actionLabel: 'Go',
      tracked: false,
      floating: floating,
    );

    testWidgets('is a Clay row with the name and the words, no chip, liquid '
        'or pill', (tester) async {
      await tester.pumpWidget(host(row()));

      expect(find.text('Fridge'), findsOneWidget);
      expect(find.text('No usage tracking'), findsOneWidget);
      expect(find.text('Usually 20 min'), findsNothing);
      expect(find.text('Go'), findsNothing);
      expect(find.byType(AppStatusDot), findsNothing);
      expect(find.byType(GlassSurface), findsNothing);
      final surface = _surface(tester);
      expect(surface.color, scheme.surfaceContainerLowest);
      expect(surface.borderRadius, BorderRadius.circular(AppRadius.row));
      expect(
        tester.getSize(_button).height,
        greaterThanOrEqualTo(AppSizes.minTarget),
      );
      expect(
        tester.getSize(_button).height,
        lessThan(AppSizes.itemTile),
        reason: 'a row, not a tile',
      );
    });

    testWidgets('is Glass when it floats', (tester) async {
      await tester.pumpWidget(host(row(floating: true)));

      expect(find.byType(GlassSurface), findsOneWidget);
    });

    testWidgets('is one button with the key of the item, inert while busy', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(host(row(onTap: () => taps++)));
      await tester.tap(find.byKey(const Key('item.beacon.fridge')));
      expect(taps, 1);

      await tester.pumpWidget(host(row(onTap: () => taps++, busy: true)));
      await tester.tap(_button, warnIfMissed: false);
      expect(taps, 1);
    });
  });

  group('interaction', () {
    testWidgets('a tap and a long press reach their callbacks', (tester) async {
      var taps = 0;
      var longs = 0;
      await tester.pumpWidget(
        hosted(_tile(onTap: () => taps++, onLongPress: () => longs++)),
      );

      await tester.tap(_button);
      await tester.longPress(_button);
      await tester.pump();

      expect((taps, longs), (1, 1));
    });

    testWidgets('busy is inert, keeps its size and shows a primary ring', (
      tester,
    ) async {
      var taps = 0;
      var longs = 0;
      for (final status in ItemStatus.values) {
        await tester.pumpWidget(hosted(_tile(status: status)));
        final idle = tester.getSize(_button);

        await tester.pumpWidget(
          hosted(
            _tile(
              status: status,
              busy: true,
              onTap: () => taps++,
              onLongPress: () => longs++,
            ),
          ),
        );
        await tester.tap(_button, warnIfMissed: false);
        await tester.longPress(_button, warnIfMissed: false);
        await tester.pump();

        expect((taps, longs), (0, 0), reason: status.name);
        expect(tester.getSize(_button), idle, reason: status.name);
        final ring = tester.widget<AppProgressRing>(
          find.byType(AppProgressRing),
        );
        expect(ring.tone, AppRingTone.primary, reason: status.name);
      }
    });
  });

  group('semantics', () {
    testWidgets('is one button named by the label; busy says its value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(hosted(_tile(busy: true)));

      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: _spoken,
          value: 'Updating',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          isLiveRegion: true,
        ),
      );
      expect(semanticsLabels(tester), [_spoken]);
      handle.dispose();
    });
  });

  group('layout', () {
    setUpAll(loadBundledFonts);

    testWidgets('grows with large text and wraps, nothing overflows', (
      tester,
    ) async {
      const longName = 'Lavavajillas de la cocina grande';
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final status in ItemStatus.values) {
        await tester.pumpWidget(hosted(_tile(status: status, name: longName)));
        final base = tester.getSize(_button).height;
        for (final scale in [1.5, 2.0]) {
          await tester.pumpWidget(
            hosted(
              _tile(status: status, name: longName),
              textScale: scale,
            ),
          );
          final reason = '${status.name} at ${scale}x';
          final tile = tester.getRect(_button);

          expect(tester.takeException(), isNull, reason: reason);
          expect(tile.width, _width, reason: reason);
          expect(tile.height, greaterThan(base), reason: reason);
          final name = tester.getRect(find.text(longName));
          expect(name.right, lessThanOrEqualTo(tile.right), reason: reason);
          expect(name.bottom, lessThanOrEqualTo(tile.bottom), reason: reason);
        }
      }
    });

    testWidgets(
      'right to left: the glyph is at the start, the orb at the end',
      (tester) async {
        await tester.pumpWidget(
          host(_tile(), direction: TextDirection.rtl, width: _width),
        );

        final glyph = tester.getCenter(find.byType(AppIcon).first);
        final orb = tester.getCenter(find.byType(AppPebble));
        expect(glyph.dx, greaterThan(orb.dx));
      },
    );
  });

  group('contrast', () {
    for (final (name, theme) in [
      ('light', CompappTheme.light),
      ('dark', CompappTheme.dark),
    ]) {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;
      final clay = scheme.surfaceContainerLowest;

      test('text reaches 4.5:1 on every tile and pill ($name)', () {
        expectContrast(
          {
            'ink on clay': (scheme.onSurface, clay),
            'caption on clay': (scheme.onSurfaceVariant, clay),
            'free chip': (colors.mintInk, colors.mintSoft),
            'on-iris on iris': (scheme.onPrimary, scheme.primary),
            'on-iris on the liquid': (scheme.onPrimary, colors.irisDeep),
            'muted on iris': (colors.onIrisMuted, scheme.primary),
            'muted on the liquid': (colors.onIrisMuted, colors.irisDeep),
            'finish pill': (scheme.primary, scheme.onPrimary),
            'overdue words': (colors.emberInk, colors.emberSoft),
            'ink on overdue': (scheme.onSurface, colors.emberSoft),
            for (final light in colors.lights)
              'ink on the tint of $light': (
                scheme.onSurface,
                Color.lerp(clay, light, AppDecor.liquidTint)!,
              ),
          },
          minimum: 4.5,
          reason: name,
        );
      });

      test('the outlined pill keeps 3:1 against the tile ($name)', () {
        expectContrast(
          {'pill border': (scheme.onSurface, clay)},
          minimum: 3,
          reason: name,
        );
      });
    }
  });
}
