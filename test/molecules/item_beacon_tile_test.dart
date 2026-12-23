import 'dart:math' as math;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';

const _spoken = 'Washer, in use by Carlos, 24 minutes left';
const _watchSpoken = 'Tell me when it is free';
const _actionSpoken = 'Finish Washer. Hold to choose for how long.';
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
  VoidCallback? onAction,
  bool busy = false,
  ItemBeaconSize size = ItemBeaconSize.large,
  bool tracked = true,
  VoidCallback? onWatch,
  bool watching = false,
  bool watchBusy = false,
  String? plus,
}) => ItemBeacon(
  size: size,
  tracked: tracked,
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
  onAction: onAction,
  actionSemanticLabel: onAction == null ? null : _actionSpoken,
  busy: busy,
  busySemanticLabel: busy ? 'Updating' : null,
  caption: caption,
  numeral: numeral,
  level: level,
  holder: holder,
  actionLabel: actionLabel,
  overdueLabel: overdueLabel,
  onWatch: onWatch,
  watching: watching,
  watchBusy: watchBusy,
  watchSemanticLabel: _watchSpoken,
  watchBusySemanticLabel: watchBusy ? 'Saving' : null,
  watchPlusLabel: plus,
);

Finder get _bell => find.byKey(const Key('item.beacon.washer.watch'));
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

      await tester.pump(const Duration(seconds: 1));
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

  group('watch', () {
    setUpAll(loadBundledFonts);

    Finder plusBadge() => find.byKey(const Key('item.beacon.washer.plus'));

    Future<void> performTap(WidgetTester tester) async {
      tester.semantics.performAction(
        find.semantics.byLabel(_watchSpoken),
        SemanticsAction.tap,
        checkForAction: false,
      );
      await tester.pump();
    }

    testWidgets('is hidden without onWatch, and the tile is as it was', (
      tester,
    ) async {
      await tester.pumpWidget(hosted(_tile(plus: 'Plus')));

      expect(_bell, findsNothing);
      expect(find.byType(AppButton), findsNothing);
      expect(plusBadge(), findsNothing);
      expect(find.text('Plus'), findsNothing);
    });

    testWidgets('is drawn only on the large tracked tile held by someone '
        'else', (tester) async {
      final cases = <String, Widget>{
        'free': _tile(status: ItemStatus.free, onWatch: () {}),
        'mine': _tile(status: ItemStatus.mine, onWatch: () {}),
        'untracked': _tile(tracked: false, onWatch: () {}),
        'chip': _tile(size: ItemBeaconSize.regular, onWatch: () {}),
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        await tester.pumpWidget(hosted(value));
        expect(_bell, findsNothing, reason: key);
      }

      await tester.pumpWidget(hosted(_tile(onWatch: () {})));
      expect(_bell, findsOneWidget);
    });

    testWidgets('is also drawn on an overdue tile held by someone else', (
      tester,
    ) async {
      await tester.pumpWidget(
        hosted(_tile(overdueLabel: 'Late', onWatch: () {})),
      );

      expect(_bell, findsOneWidget);
    });

    testWidgets('a tap on the bell calls onWatch and not onTap, a tap on '
        'the tile the other way round', (tester) async {
      var taps = 0;
      var watches = 0;
      await tester.pumpWidget(
        hosted(_tile(onTap: () => taps++, onWatch: () => watches++)),
      );

      await tester.tap(_bell);
      await tester.pump();
      expect((taps, watches), (0, 1));

      await tester.tap(_button);
      await tester.pump();
      expect((taps, watches), (1, 1));
    });

    testWidgets('a tap on the Plus badge is a tap on the bell', (tester) async {
      var taps = 0;
      var watches = 0;
      await tester.pumpWidget(
        hosted(
          _tile(onTap: () => taps++, onWatch: () => watches++, plus: 'Plus'),
        ),
      );

      await tester.tap(plusBadge());
      await tester.pump();

      expect((taps, watches), (0, 1));
    });

    testWidgets('a press on the bell does not scale the tile, a press on '
        'the tile does', (tester) async {
      await tester.pumpWidget(hosted(_tile(onWatch: () {})));
      final rest = tester.getRect(_button).width;

      final onBell = await tester.startGesture(tester.getCenter(_bell));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(_button).width, rest);
      await onBell.up();
      await tester.pump(const Duration(seconds: 1));

      final onTile = await tester.startGesture(
        tester.getTopLeft(_button) + const Offset(12, 150),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(_button).width, lessThan(rest));
      await onTile.up();
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('off is an outlined bell, watching a filled check', (
      tester,
    ) async {
      await tester.pumpWidget(hosted(_tile(onWatch: () {})));
      final off = tester.widget<AppButton>(_bell);
      expect(off.icon, AppIcons.bell);
      expect(off.variant, AppButtonVariant.secondary);
      expect(find.byType(OutlinedButton), findsOneWidget);

      await tester.pumpWidget(hosted(_tile(onWatch: () {}, watching: true)));
      final on = tester.widget<AppButton>(_bell);
      expect(on.icon, AppIcons.check);
      expect(on.variant, AppButtonVariant.primary);
      expect(find.byType(OutlinedButton), findsNothing);
    });

    testWidgets('watchBusy shows a spinner for the glyph, ignores the bell '
        'and keeps the tile active', (tester) async {
      var taps = 0;
      var watches = 0;
      await tester.pumpWidget(
        hosted(_tile(onTap: () => taps++, onWatch: () => watches++)),
      );
      final idle = tester.getRect(_bell);

      await tester.pumpWidget(
        hosted(
          _tile(onTap: () => taps++, onWatch: () => watches++, watchBusy: true),
        ),
      );
      await tester.tap(_bell, warnIfMissed: false);
      await tester.pump();
      await tester.tap(_button);
      await tester.pump();

      expect((taps, watches), (1, 0));
      expect(tester.getRect(_bell), idle);
      expect(
        find.descendant(of: _bell, matching: find.byType(AppIcon)),
        findsNothing,
      );
      expect(tester.widget<AppButton>(_bell).loading, isTrue);
    });

    testWidgets('a busy beacon ignores the bell too, by pointer and by '
        'semantic action, and keeps it', (tester) async {
      final handle = tester.ensureSemantics();
      var watches = 0;
      await tester.pumpWidget(
        hosted(_tile(busy: true, onWatch: () => watches++)),
      );

      await tester.tap(_bell, warnIfMissed: false);
      await performTap(tester);

      expect(watches, 0);
      expect(_bell, findsOneWidget);
      handle.dispose();
    });

    testWidgets('the bell reaches onWatch by semantic action', (tester) async {
      final handle = tester.ensureSemantics();
      var watches = 0;
      await tester.pumpWidget(hosted(_tile(onWatch: () => watches++)));

      await performTap(tester);

      expect(watches, 1);
      handle.dispose();
    });

    testWidgets('has a drawn size of at least 48, with room beside the glyph '
        'and the orb', (tester) async {
      await tester.pumpWidget(hosted(_tile(onWatch: () {})));

      final bell = tester.getRect(_bell);
      final glyph = tester.getRect(find.byType(AppIcon).first);
      final orb = tester.getRect(find.byType(AppPebble));
      expect(bell.width, greaterThanOrEqualTo(AppSizes.minTarget));
      expect(bell.height, greaterThanOrEqualTo(AppSizes.minTarget));
      expect(bell.left, greaterThan(glyph.right));
      expect(bell.right, lessThanOrEqualTo(orb.left));
      expect(bell.top, lessThan(orb.top));
      expect(tester.getRect(_button).contains(bell.center), isTrue);
    });

    testWidgets('mirrors in right to left: the orb, the bell, the glyph', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _tile(onWatch: () {}, plus: 'Plus'),
          direction: TextDirection.rtl,
          width: _width,
        ),
      );

      final bell = tester.getRect(_bell);
      final glyph = tester.getRect(find.byType(AppIcon).first);
      final orb = tester.getRect(find.byType(AppPebble));
      expect(orb.right, lessThanOrEqualTo(bell.left));
      expect(bell.right, lessThan(glyph.left));
      expect(tester.getRect(plusBadge()).left, bell.left);
    });

    testWidgets('without a holder the bell sits at the end', (tester) async {
      await tester.pumpWidget(hosted(_tile(holder: null, onWatch: () {})));

      expect(tester.getRect(_bell).right, tester.getRect(_button).right - 12);
    });

    testWidgets('the Plus badge shows its label under the bell and above the '
        'name, and none without a label', (tester) async {
      await tester.pumpWidget(hosted(_tile(onWatch: () {}, plus: 'Plus')));

      expect(
        find.descendant(of: plusBadge(), matching: find.text('Plus')),
        findsOneWidget,
      );
      final bell = tester.getRect(_bell);
      final badge = tester.getRect(plusBadge());
      expect(badge.top, greaterThan(bell.center.dy));
      expect(badge.right, bell.right);
      expect(
        badge.bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Washer')).top),
      );

      await tester.pumpWidget(hosted(_tile(onWatch: () {})));
      expect(plusBadge(), findsNothing);
    });

    testWidgets('one node of its own: label, toggled, button, busy value; '
        'the tile node and the badge are unchanged', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        hosted(_tile(onWatch: () {}, watching: true, plus: 'Plus')),
      );

      expect(
        tester.getSemantics(_bell),
        isSemantics(
          label: _watchSpoken,
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasToggledState: true,
          isToggled: true,
        ),
      );
      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: _spoken,
          isButton: true,
          isEnabled: true,
          isFocusable: true,
        ),
      );
      expect(semanticsLabels(tester), unorderedEquals([_spoken, _watchSpoken]));

      await tester.pumpWidget(
        hosted(_tile(onWatch: () {}, watching: true, watchBusy: true)),
      );
      expect(
        tester.getSemantics(_bell),
        isSemantics(
          label: _watchSpoken,
          value: 'Saving',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          isLiveRegion: true,
          hasToggledState: true,
          isToggled: true,
        ),
      );

      await tester.pumpWidget(hosted(_tile(onWatch: () {})));
      expect(
        tester.getSemantics(_bell),
        isSemantics(
          label: _watchSpoken,
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasToggledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('grows with large text, nothing overflows or covers the '
        'name', (tester) async {
      const longName = 'Lavavajillas de la cocina grande';
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final scale in [1.0, 1.5, 2.0]) {
        await tester.pumpWidget(
          hosted(
            _tile(
              name: longName,
              onWatch: () {},
              watching: true,
              plus: 'Plus',
              overdueLabel: 'Should have finished by now',
            ),
            textScale: scale,
          ),
        );
        final reason = '${scale}x';
        final tile = tester.getRect(_button);
        final bell = tester.getRect(_bell);
        final badge = tester.getRect(plusBadge());

        expect(tester.takeException(), isNull, reason: reason);
        expect(tile.width, _width, reason: reason);
        expect(bell.size, const Size.square(AppSizes.floatButton));
        expect(badge.right, bell.right, reason: reason);
        expect(badge.left, greaterThan(tile.left), reason: reason);
        expect(
          badge.bottom,
          lessThanOrEqualTo(tester.getRect(find.text(longName)).top),
          reason: reason,
        );
      }
    });

    test('a bell without a spoken label, or a busy one without its value, '
        'or an empty badge, is a mistake', () {
      ItemBeacon beacon({
        String? label,
        bool busy = false,
        String? busyLabel,
        String? plus,
      }) => ItemBeacon(
        item: const ItemView(
          id: 'washer',
          name: 'Washer',
          icon: AppIcons.washer,
        ),
        status: ItemStatus.others,
        statusLabel: 'Carlos',
        semanticLabel: _spoken,
        onTap: () {},
        size: ItemBeaconSize.large,
        onWatch: () {},
        watchSemanticLabel: label,
        watchBusy: busy,
        watchBusySemanticLabel: busyLabel,
        watchPlusLabel: plus,
      );

      expect(beacon, throwsAssertionError);
      expect(() => beacon(label: ''), throwsAssertionError);
      expect(() => beacon(label: 'Tell me', busy: true), throwsAssertionError);
      expect(
        () => beacon(label: 'Tell me', busy: true, busyLabel: ''),
        throwsAssertionError,
      );
      expect(() => beacon(label: 'Tell me', plus: ''), throwsAssertionError);
      expect(beacon(label: 'Tell me'), isA<ItemBeacon>());
    });
  });

  group('action', () {
    setUpAll(loadBundledFonts);

    Finder body() => find.byKey(const Key('item.beacon.washer'));
    Finder action() => find.byKey(const Key('item.beacon.washer.action'));

    /// The drawn pill: inside the pill button, or the one of the tile.
    Rect pill(WidgetTester tester, {bool button = true}) => tester.getRect(
      find
          .ancestor(
            of: button
                ? find.descendant(of: action(), matching: find.text('Go'))
                : find.text('Go'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );

    testWidgets('a tap on the body calls only onTap, a tap on the pill only '
        'onAction, its 48 hit area included', (tester) async {
      var taps = 0;
      var actions = 0;
      await tester.pumpWidget(
        hosted(_tile(onTap: () => taps++, onAction: () => actions++)),
      );

      await tester.tapAt(tester.getTopLeft(body()) + const Offset(12, 100));
      await tester.pump();
      expect((taps, actions), (1, 0));

      await tester.tap(action());
      await tester.pump();
      expect((taps, actions), (1, 1));

      final drawn = pill(tester);
      for (final edge in [
        drawn.topCenter - const Offset(0, 1),
        drawn.bottomCenter + const Offset(0, 1),
      ]) {
        await tester.tapAt(edge);
        await tester.pump();
      }
      expect((taps, actions), (1, 3));
      final target = tester.getSize(action());
      expect(target.height, greaterThanOrEqualTo(AppSizes.minTarget));
      expect(target.width, greaterThanOrEqualTo(AppSizes.minTarget));
    });

    testWidgets("a long press is the pill's, never the body's", (tester) async {
      var longs = 0;
      var actions = 0;
      await tester.pumpWidget(
        hosted(_tile(onLongPress: () => longs++, onAction: () => actions++)),
      );

      await tester.longPressAt(
        tester.getTopLeft(body()) + const Offset(12, 100),
      );
      await tester.pump();
      expect(longs, 0);

      await tester.longPress(action());
      await tester.pump();
      expect((longs, actions), (1, 0));
    });

    testWidgets('a beacon with no pill ignores onAction and keeps its long '
        'press', (tester) async {
      final cases = <String, Widget Function(VoidCallback, VoidCallback)>{
        'chip': (long, act) => _tile(
          size: ItemBeaconSize.regular,
          onLongPress: long,
          onAction: act,
        ),
        'untracked': (long, act) =>
            _tile(tracked: false, onLongPress: long, onAction: act),
        'no label': (long, act) =>
            _tile(actionLabel: null, onLongPress: long, onAction: act),
      };
      for (final MapEntry(key: name, value: beacon) in cases.entries) {
        var longs = 0;
        var actions = 0;
        await tester.pumpWidget(hosted(beacon(() => longs++, () => actions++)));

        expect(action(), findsNothing, reason: name);
        await tester.longPress(body());
        await tester.pump();
        expect((longs, actions), (1, 0), reason: name);
      }
    });

    testWidgets('the pill is drawn where it is without onAction, in a '
        'stretched tile and at large text too', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final (height, scale) in [(null, 1.0), (400.0, 1.0), (null, 2.0)]) {
        final reason = 'height $height at ${scale}x';
        Widget sized(Widget tile) => hosted(
          SizedBox(height: height, child: tile),
          textScale: scale,
        );

        await tester.pumpWidget(sized(_tile()));
        final drawn = pill(tester, button: false);
        final tile = tester.getRect(body());

        await tester.pumpWidget(sized(_tile(onAction: () {})));
        expect(tester.takeException(), isNull, reason: reason);
        expect(pill(tester), drawn, reason: reason);
        expect(tester.getRect(body()), tile, reason: reason);
        expect(pill(tester).center, tester.getCenter(action()), reason: reason);
      }
    });

    testWidgets('each has its own press feedback: a press on the pill leaves '
        'the tile at rest, a press on the body leaves the pill', (
      tester,
    ) async {
      await tester.pumpWidget(hosted(_tile(onAction: () {})));
      final tile = tester.getRect(body()).width;
      final button = tester.getRect(action()).width;

      final onPill = await tester.startGesture(tester.getCenter(action()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(body()).width, tile);
      expect(tester.getRect(action()).width, lessThan(button));
      await onPill.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final onBody = await tester.startGesture(
        tester.getTopLeft(body()) + const Offset(12, 100),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final scale = tester.getRect(body()).width / tile;
      expect(scale, lessThan(1));
      expect(
        tester.getRect(action()).width / button,
        moreOrLessEquals(scale, epsilon: 0.001),
        reason: 'the pill only moves with its tile',
      );
      await onBody.up();
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a screen reader reaches both buttons, each with its own '
        'label and tap; the long press is on the pill', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      var actions = 0;
      var longs = 0;
      await tester.pumpWidget(
        hosted(
          _tile(
            onTap: () => taps++,
            onAction: () => actions++,
            onLongPress: () => longs++,
          ),
        ),
      );

      expect(semanticsLabels(tester), [_spoken, _actionSpoken]);
      expect(
        tester.getSemantics(body()),
        isSemantics(
          label: _spoken,
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasLongPressAction: false,
        ),
      );
      expect(
        tester.getSemantics(action()),
        isSemantics(
          label: _actionSpoken,
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasLongPressAction: true,
        ),
      );

      tester.semantics.tap(find.semantics.byLabel(_spoken));
      expect((taps, actions, longs), (1, 0, 0));
      tester.semantics.tap(find.semantics.byLabel(_actionSpoken));
      expect((taps, actions, longs), (1, 1, 0));
      tester.semantics.longPress(find.semantics.byLabel(_actionSpoken));
      expect((taps, actions, longs), (1, 1, 1));
      handle.dispose();
    });

    testWidgets('busy makes the pill inert by pointer and by semantic action, '
        'and keeps its focus', (tester) async {
      final handle = tester.ensureSemantics();
      var calls = 0;
      Widget tile({required bool busy}) => hosted(
        _tile(
          busy: busy,
          onTap: () => calls++,
          onAction: () => calls++,
          onLongPress: () => calls++,
        ),
      );
      FocusNode focused() => FocusManager.instance.primaryFocus!;

      await tester.pumpWidget(tile(busy: false));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final node = focused();
      final idle = tester.getRect(action());

      await tester.pumpWidget(tile(busy: true));
      await tester.tap(action(), warnIfMissed: false);
      await tester.longPress(action(), warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      for (final gesture in [SemanticsAction.tap, SemanticsAction.longPress]) {
        tester.semantics.performAction(
          find.semantics.byLabel(_actionSpoken),
          gesture,
          checkForAction: false,
        );
      }
      await tester.pump();

      expect(calls, 0);
      expect(focused(), node);
      expect(tester.getRect(action()), idle);
      handle.dispose();
    });

    testWidgets('the keyboard goes from the body to the bell to the pill, and '
        'each runs its own', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        hosted(
          _tile(
            onTap: () => calls.add('body'),
            onWatch: () => calls.add('bell'),
            onAction: () => calls.add('pill'),
          ),
        ),
      );

      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump(const Duration(seconds: 1));
      }

      expect(calls, ['body', 'bell', 'pill']);
    });

    test('a pill button without a spoken label is a mistake', () {
      for (final label in [null, '']) {
        expect(
          () => ItemBeacon(
            item: const ItemView(
              id: 'washer',
              name: 'Washer',
              icon: AppIcons.washer,
            ),
            status: ItemStatus.free,
            statusLabel: 'Free',
            semanticLabel: _spoken,
            onTap: () {},
            onAction: () {},
            actionSemanticLabel: label,
          ),
          throwsAssertionError,
        );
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
