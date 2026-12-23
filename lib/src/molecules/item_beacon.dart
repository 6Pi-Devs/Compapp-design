import 'dart:async';
import 'dart:math' as math;

import 'package:compapp_design/src/atoms/app_badge.dart';
import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/atoms/app_liquid_fill.dart';
import 'package:compapp_design/src/atoms/app_pebble.dart';
import 'package:compapp_design/src/atoms/app_progress_ring.dart';
import 'package:compapp_design/src/atoms/app_status_dot.dart';
import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/spring_motion.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/item_status.dart';
import 'package:compapp_design/src/models/item_view.dart';
import 'package:compapp_design/src/models/member_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// How big an [ItemBeacon] is. [regular] is the chip pinned to a room of the
/// plan. [large] is the liquid timer tile of the Items and Dashboard grids.
enum ItemBeaconSize { regular, large }

/// A shared thing of the home: its glyph, its name and who has it, as one
/// button, or two on a tile whose pill acts (see [onAction]).
///
/// The [status] says who has it. It is calm on purpose: in use is ember or
/// iris, never a danger color, and the beacon never says who is late.
///
/// [ItemBeaconSize.regular] is the chip pinned to a room, on top of Material's
/// `OutlinedButton`. [ItemStatus.free]: the glyph sits on a sunken tile and
/// the [statusLabel] ("free") is muted. [ItemStatus.mine] and
/// [ItemStatus.others]: the glyph sits inside a breathing busy ring (an
/// `AppProgressRing` with no known end, which stands still when animations
/// are off) and the [statusLabel] ("34 min") is busy-colored. The two used
/// states differ by a small glyph before the status text, a check for mine
/// and a lock for others, so color is never the only cue.
///
/// [ItemBeaconSize.large] is the liquid timer tile of a two-column grid
/// (`radius.tile`, at least `size.item-tile` tall, as wide as it is given):
/// the glyph on a round tile, the name, and a pill at the bottom with the
/// [actionLabel] ("Start", "Finish", "Nudge"), when there is one.
///
/// - Free: Clay, the [statusLabel] in a mint chip with a mint dot, the
///   [caption] ("Usually 20 min") under the name, and an iris pill with a
///   play glyph.
/// - Mine: an iris tile with the [level] as a liquid in iris-deep, the
///   [numeral] ("12") large before the [statusLabel] ("min left") and a light
///   pill.
/// - Others: Clay with the liquid in a soft tint of the [holder]'s light, the
///   [holder]'s orb, the [statusLabel] ("Carlos · 24 min left") under the name
///   and an outlined pill with the nudge glyph.
/// - Overdue, when an [overdueLabel] is set on a running item: ember-soft
///   with an ember border and no liquid, the [overdueLabel] ("Should have
///   finished by now") in ember-ink under the status, and a wiggle of
///   `AppMotion.wiggleAngle` over `AppMotion.wiggle`, once every
///   `AppMotion.wiggleEvery`, that stops after `AppMotion.wiggleTimes`. Under
///   reduce motion it does not wiggle; the colour and the words stay.
///
/// An untracked item ([tracked] false) is a row under the grid: Glass when it
/// is [floating] outside a scroll view, Clay otherwise.
///
/// The words always say the state: the liquid adds nothing a screen reader
/// needs. [caption], [numeral], [level], [holder], [actionLabel] and
/// [overdueLabel], [tracked] and [floating] are drawn by the tile only; the
/// chip ignores them.
///
/// While [busy] (an action started from the beacon is running) the glyph
/// sits in a primary ring, whatever the status, and the beacon keeps its
/// size, its element tree and its keyboard focus. Taps, long presses, Enter
/// and Space, and the semantic actions are all ignored. It is still a button
/// named by [semanticLabel], with [busySemanticLabel] as its value in a live
/// region (Flutter has no busy flag).
///
/// [onTap] is the tap on the beacon. [onLongPress] is an optional secondary
/// action (it is also a semantic long press action), such as choosing for how
/// long to start a free item.
///
/// [onAction] makes the pill of a tile a button of its own, over the tile and
/// never inside its button: [onTap] is then the tap on the body, such as
/// opening the item, and never runs the action, and the pill, named by
/// [actionSemanticLabel], runs [onAction] and takes [onLongPress] with it.
/// Each has its own press feedback. A beacon with no pill (the chip, the
/// untracked row, a tile without [actionLabel]) ignores it.
///
/// [onWatch] adds a bell to a tile held by someone else, so a member can ask
/// to be told when the item is free. It is a round button of its own, beside
/// the holder's orb and never inside the tile's button: off is an outlined
/// bell, [watching] a filled iris button with a check, and [watchBusy] a
/// spinner while the bell's own action runs (the tile stays active).
/// [watchPlusLabel] hangs a "Plus" badge under it. Only the large tracked tile
/// of an item in use by someone else draws it; every other beacon ignores
/// these props.
///
/// The beacon is a button named by [semanticLabel] ("Washer, in use by
/// Carlos, 34 minutes"), which replaces the visible texts for assistive
/// technology, so the ring, the orb, the glyphs, the pill and the texts add
/// nothing of their own. It is at least `AppSizes.minDrawn` (44) drawn and 48
/// to hit, and grows with large text: the texts wrap, nothing is clamped. It
/// mirrors in right-to-left except the ring, which is a clock face.
class ItemBeacon extends StatelessWidget {
  const new({
    required this.item,
    required this.status,
    required this.statusLabel,
    required this.semanticLabel,
    required this.onTap,
    this.onLongPress,
    this.onAction,
    this.actionSemanticLabel,
    this.busy = false,
    this.busySemanticLabel,
    this.size = ItemBeaconSize.regular,
    this.caption,
    this.numeral,
    this.level,
    this.holder,
    this.actionLabel,
    this.overdueLabel,
    this.tracked = true,
    this.floating = false,
    this.onWatch,
    this.watching = false,
    this.watchBusy = false,
    this.watchSemanticLabel,
    this.watchBusySemanticLabel,
    this.watchPlusLabel,
    super.key,
  }) : assert(semanticLabel != '', 'The beacon needs a spoken label'),
       assert(
         !busy || (busySemanticLabel != null && busySemanticLabel != ''),
         'A busy beacon needs a spoken label for its busy state',
       ),
       assert(
         onAction == null ||
             (actionSemanticLabel != null && actionSemanticLabel != ''),
         'The pill button needs a spoken label',
       ),
       assert(
         onWatch == null ||
             (watchSemanticLabel != null && watchSemanticLabel != ''),
         'The bell needs a spoken label',
       ),
       assert(
         onWatch == null ||
             !watchBusy ||
             (watchBusySemanticLabel != null && watchBusySemanticLabel != ''),
         'A busy bell needs a spoken label for its busy state',
       ),
       assert(watchPlusLabel != '', 'The Plus badge needs a label');

  final ItemView item;

  /// Who has the item: nobody, the person, or someone else.
  final ItemStatus status;

  /// The status line under the name: the time in use, or that it is free.
  final String statusLabel;
  final String semanticLabel;
  final VoidCallback onTap;

  /// An optional secondary action. Null: a long press does nothing. With
  /// [onAction] on a tile with a pill it is the pill's long press, not the
  /// body's.
  final VoidCallback? onLongPress;

  /// Tile only: the action of the pill, apart from [onTap]. Null draws the
  /// pill inside the tile's one button.
  final VoidCallback? onAction;

  /// Names the pill button ("Start Washer. Hold to choose for how long.",
  /// "Finish Washer"). Required (and not empty) with [onAction].
  final String? actionSemanticLabel;

  /// An action started from the beacon is running: it shows a ring and
  /// ignores every activation.
  final bool busy;

  /// Announced as the value of the beacon while [busy], for example
  /// "Updating". Required (and not empty) while [busy].
  final String? busySemanticLabel;

  /// The chip of a room, or the liquid timer tile.
  final ItemBeaconSize size;

  /// Tile only: a line under the name of a free item, such as how long it
  /// usually runs ("Usually 20 min").
  final String? caption;

  /// Tile only: the large number of the person's own running item (the
  /// minutes left, "12"), drawn before the [statusLabel] ("min left").
  final String? numeral;

  /// Tile only: how full the liquid of a running item is, from 0 to 1 (the
  /// remaining time over the usual duration). Null draws no liquid.
  final double? level;

  /// Tile only: who has a running item, drawn as their orb. The liquid of
  /// someone else's item is tinted with their light.
  final MemberView? holder;

  /// Tile only: the word of the pill at the bottom ("Start", "Finish",
  /// "Nudge"). With [onAction] the pill is the button that does it; without,
  /// it shows what a tap on the tile does. Null draws no pill.
  final String? actionLabel;

  /// Tile only: set on a running item that should have finished, the words
  /// that say so ("Should have finished by now"). It turns the tile ember and
  /// wiggles it a few times. Ignored while the item is free.
  final String? overdueLabel;

  /// Tile only: false for an item whose usage is not tracked (the fridge). It
  /// is then a row, not a tile: its glyph, its name and the [statusLabel] ("No
  /// usage tracking"), with no status, liquid or pill.
  final bool tracked;

  /// Untracked row only: true when it sits outside a scroll view, under the
  /// grid, where it is Glass. False (the default) is Clay, for a row that
  /// scrolls: Glass never sits inside a scrolling list.
  final bool floating;

  /// Tile of an item in use by someone else only: the bell that asks to be
  /// told when it is free. Null draws no bell.
  final VoidCallback? onWatch;

  /// Whether the member already asked: false is an outlined bell, true a
  /// filled iris button with a check. It is also the toggled state of the
  /// bell's semantics.
  final bool watching;

  /// The bell's own action is running: a spinner replaces its glyph and its
  /// activation is ignored. The tile stays active, unlike [busy].
  final bool watchBusy;

  /// Names the bell ("Tell me when it is free", "Stop telling me"). Required
  /// (and not empty) with [onWatch]. If the bell carries a Plus badge, the app
  /// says so here: the badge adds nothing of its own.
  final String? watchSemanticLabel;

  /// Announced as the value of the bell while [watchBusy], for example
  /// "Updating". Required (and not empty) while [onWatch] is set and
  /// [watchBusy].
  final String? watchBusySemanticLabel;

  /// The word of the badge under the bell ("Plus"). Null draws no badge.
  final String? watchPlusLabel;

  bool get _showsWatch =>
      size == ItemBeaconSize.large &&
      tracked &&
      status == ItemStatus.others &&
      onWatch != null;

  bool get _pillActs =>
      size == ItemBeaconSize.large &&
      tracked &&
      actionLabel != null &&
      onAction != null;

  static void _ignore() {}

  @override
  Widget build(BuildContext context) {
    if (size == ItemBeaconSize.large) {
      return tracked ? _LiquidTile(this) : _UntrackedRow(this);
    }
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    const tile = AppSizes.beacon;
    const glyph = AppSizes.glyphMd;
    final used = status != ItemStatus.free;
    final glyphColor = used ? colors.emberInk : scheme.onSurface;
    final statusColor = used ? colors.emberInk : scheme.onSurfaceVariant;
    final marker = switch (status) {
      ItemStatus.free => null,
      ItemStatus.mine => AppIcons.check,
      ItemStatus.others => AppIcons.occupied,
    };
    final leading = SizedBox.square(
      dimension: tile,
      child: used || busy
          ? Stack(
              alignment: Alignment.center,
              children: [
                AppProgressRing(
                  semanticLabel: null,
                  tone: busy ? AppRingTone.primary : AppRingTone.busy,
                  size: tile,
                ),
                AppIcon(item.icon, size: glyph, color: glyphColor),
              ],
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: AppRadius.orb(tile),
              ),
              child: Center(
                child: AppIcon(item.icon, size: glyph, color: glyphColor),
              ),
            ),
    );

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.name,
          style: AppTypography.caption.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (marker != null) ...[
              AppIcon(marker, size: AppSizes.glyphMd, color: statusColor),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                statusLabel,
                style: AppTypography.caption.copyWith(color: statusColor),
              ),
            ),
          ],
        ),
      ],
    );
    final body = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        leading,
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: texts),
      ],
    );

    final button = OutlinedButton(
      key: Key('item.beacon.${item.id}'),
      onPressed: busy ? _ignore : onTap,
      onLongPress: busy && onLongPress != null ? _ignore : onLongPress,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.square(AppSizes.minDrawn)),
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.xs,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.row)),
          ),
        ),
      ).merge(_quietWhile(busy)),
      child: Semantics(
        label: semanticLabel,
        value: busy ? busySemanticLabel : null,
        liveRegion: busy,
        excludeSemantics: true,
        child: body,
      ),
    );
    return IgnorePointer(ignoring: busy, child: button);
  }
}

/// A busy beacon stays focusable but is inert: no ink and no click sound on
/// Enter, Space or a switch-access activation.
ButtonStyle _quietWhile(bool busy) => ButtonStyle(
  overlayColor: busy ? const WidgetStatePropertyAll(Colors.transparent) : null,
  splashFactory: busy ? NoSplash.splashFactory : null,
  enableFeedback: busy ? false : null,
);

/// The liquid timer tile, [ItemBeaconSize.large].
///
/// When the person's own item turns free (they finished it), the liquid
/// drains (`AppMotion.liquidDrain`), then the tile cools from iris to Clay
/// (`AppMotion.liquidCool`), while the free chip springs in
/// (`AppMotion.appearSpring`). Under reduce motion the liquid fades and the
/// tile cross-fades to Clay over `AppMotion.liquidCoolReduced`, and the chip
/// fades in.
class _LiquidTile extends StatefulWidget {
  const new(this.beacon);

  final ItemBeacon beacon;

  static const _radius = BorderRadius.all(Radius.circular(AppRadius.tile));
  static const _pillRadius = BorderRadius.all(Radius.circular(AppRadius.pill));

  /// 12 around the content, the 14 of the artboards on the spacing scale.
  static const double _padding = AppSpacing.sm + AppSpacing.xs;

  @override
  State<_LiquidTile> createState() => _LiquidTileState();
}

class _LiquidTileState extends State<_LiquidTile>
    with TickerProviderStateMixin {
  static const BorderRadius _radius = _LiquidTile._radius;
  static const double _padding = _LiquidTile._padding;

  /// How much of the iris of a finished item is left: 1 when it finishes,
  /// 0 once the tile is Clay.
  late final AnimationController _cool = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status.isDismissed && _drainColor != null) {
        setState(() => _drainColor = null);
      }
    });

  /// The free chip as it appears: 0 hidden, 1 in place. Unbounded, so the
  /// spring overshoots.
  late final AnimationController _chip = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  /// The colour and level of the liquid of a finished item while it drains.
  Color? _drainColor;
  double _drainLevel = 0;

  static bool _isMine(ItemBeacon beacon) =>
      beacon.status == ItemStatus.mine && beacon.overdueLabel == null;

  @override
  void didUpdateWidget(_LiquidTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isMine(oldWidget.beacon) && widget.beacon.status == ItemStatus.free) {
      _finish(oldWidget.beacon.level);
    }
  }

  void _finish(double? level) {
    final reduced = AccessibilityPreferences.reduceMotionOf(context);
    _drainColor = level == null ? null : context.appColors.irisDeep;
    _drainLevel = level ?? 0;
    _cool.value = 1;
    if (reduced) {
      _cool.animateBack(0, duration: AppMotion.liquidCoolReduced.duration);
    } else {
      final drain = AppMotion.liquidDrain.inMilliseconds;
      final total = drain + AppMotion.liquidCool.inMilliseconds;
      _cool.animateBack(
        0,
        duration: AppMotion.liquidDrain + AppMotion.liquidCool,
        curve: Interval(drain / total, 1, curve: AppMotion.liquidCoolCurve),
      );
    }
    _chip.value = 0;
    unawaited(
      SpringMotion.animateTo(context, _chip, 1, spring: AppMotion.appearSpring),
    );
  }

  @override
  void dispose() {
    _chip.dispose();
    _cool.dispose();
    super.dispose();
  }

  Widget _appearing(Widget chip) {
    final reduced = AccessibilityPreferences.reduceMotionOf(context);
    return AnimatedBuilder(
      animation: _chip,
      builder: (context, child) {
        final value = _chip.value;
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: reduced
                ? 1
                : AppMotion.popFromScale + (1 - AppMotion.popFromScale) * value,
            child: child,
          ),
        );
      },
      child: chip,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final beacon = widget.beacon;
    final overdueLabel = beacon.status == ItemStatus.free
        ? null
        : beacon.overdueLabel;
    final overdue = overdueLabel != null;
    final mine = beacon.status == ItemStatus.mine && !overdue;
    final ink = mine ? scheme.onPrimary : scheme.onSurface;
    final level = beacon.level;
    final holder = beacon.holder;

    final liquid = switch (beacon.status) {
      _ when overdue => null,
      ItemStatus.free => null,
      ItemStatus.mine => colors.irisDeep,
      ItemStatus.others => Color.lerp(
        scheme.surfaceContainerLowest,
        holder == null ? scheme.primary : colors.lightAt(holder.joinOrder),
        AppDecor.liquidTint,
      ),
    };

    final leading = _GlyphTile(beacon, onIris: mine);

    final trailing = switch (beacon.status) {
      ItemStatus.free => _appearing(_FreeChip(beacon.statusLabel)),
      ItemStatus.mine || ItemStatus.others =>
        holder == null
            ? null
            : AppPebble(
                initials: holder.initials,
                joinOrder: holder.joinOrder,
                semanticLabel: holder.semanticLabel,
                size: AppPebbleSize.s32,
              ),
    };

    final caption = beacon.caption;
    final numeral = beacon.numeral;
    final line = switch (beacon.status) {
      ItemStatus.free when caption != null => Text(
        caption,
        style: AppTypography.caption.copyWith(color: scheme.onSurfaceVariant),
      ),
      ItemStatus.free => null,
      ItemStatus.mine || ItemStatus.others => Text.rich(
        TextSpan(
          children: [
            if (mine && numeral != null) ...[
              TextSpan(
                text: numeral,
                style: AppTypography.display.copyWith(color: ink),
              ),
              const TextSpan(text: ' '),
            ],
            TextSpan(text: beacon.statusLabel),
          ],
        ),
        style: AppTypography.caption.copyWith(
          color: mine ? colors.onIrisMuted : ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    };

    final actionLabel = beacon.actionLabel;
    final pill = actionLabel == null
        ? null
        : _Pill(label: actionLabel, status: beacon.status, onIris: mine);
    final pillActs = beacon._pillActs;
    final watch = beacon._showsWatch;
    final plusLabel = watch ? beacon.watchPlusLabel : null;
    final orbInset = holder == null ? 0.0 : AppSizes.orbSm + AppSpacing.sm;
    final content = IntrinsicHeight(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              leading,
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: trailing,
                ),
              ),
            ],
          ),
          if (plusLabel != null) _WatchBadgeSlot(plusLabel, inset: orbInset),
          const SizedBox(height: AppSpacing.sm),
          Text(
            beacon.item.name,
            style: AppTypography.label.copyWith(color: ink),
          ),
          if (!mine && line != null) line,
          if (overdueLabel != null)
            Text(
              overdueLabel,
              style: AppTypography.caption.copyWith(
                color: colors.emberInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          const Spacer(),
          if (mine && line != null) line,
          if (pill != null) ...[
            const SizedBox(height: AppSpacing.sm),
            // With a pill button, only the room it takes over the tile's.
            Visibility(
              visible: !pillActs,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: pill,
            ),
          ],
        ],
      ),
    );

    // The pill button is a sibling of the tile's, for the reason the bell is
    // one. This stack is as big as the tile's button, so the pill stays on its
    // room when the tile is stretched.
    final button = Stack(
      children: [
        _TileButton(
          beacon,
          ink: ink,
          radius: _radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.itemTile - 2 * _padding,
            ),
            child: content,
          ),
        ),
        if (pill != null && pillActs)
          PositionedDirectional(
            start: _padding,
            end: _padding,
            bottom: _padding - _PillButton.margin,
            child: _PillButton(beacon, child: pill),
          ),
      ],
    );

    final tile = PressFeedback(
      enabled: !beacon.busy,
      child: AnimatedBuilder(
        animation: _cool,
        builder: (context, child) => DecoratedBox(
          decoration: switch ((mine, overdue)) {
            (_, true) => BoxDecoration(
              color: colors.emberSoft,
              borderRadius: _radius,
              border: Border.all(
                color: colors.ember,
                width: AppSizes.borderControl,
              ),
            ),
            (true, _) => const BoxDecoration(
              borderRadius: _radius,
              boxShadow: AppShadows.navActive,
            ).copyWith(color: scheme.primary),
            _ when _cool.value > 0 => BoxDecoration.lerp(
              ClayDecoration.of(context, borderRadius: _radius),
              BoxDecoration(
                color: scheme.primary,
                borderRadius: _radius,
                boxShadow: AppShadows.navActive,
              ),
              _cool.value,
            )!,
            _ => ClayDecoration.of(context, borderRadius: _radius),
          },
          child: Stack(
            children: [
              if (liquid ?? _drainColor case final color?
                  when level != null || liquid == null)
                Positioned.fill(
                  child: AppLiquidFill(
                    key: const ValueKey('liquid'),
                    level: liquid == null ? _drainLevel : level!,
                    color: color,
                    running: liquid != null,
                    staggerIndex: beacon.item.id.hashCode,
                  ),
                ),
              button,
            ],
          ),
        ),
      ),
    );

    // The bell is a button of its own beside the tile's, not inside it: the
    // tile button excludes the semantics of its child, and a press on the bell
    // must not scale the tile.
    return IgnorePointer(
      ignoring: beacon.busy,
      child: _Wiggle(
        active: overdue,
        child: watch
            ? Stack(
                fit: StackFit.passthrough,
                clipBehavior: Clip.none,
                children: [
                  tile,
                  PositionedDirectional(
                    top:
                        _padding +
                        (AppSizes.beaconLg - AppSizes.floatButton) / 2,
                    end: _padding + orbInset,
                    child: _WatchButton(beacon),
                  ),
                  if (plusLabel != null)
                    PositionedDirectional(
                      top: _padding + AppSizes.beaconLg,
                      end: _padding + orbInset,
                      child: _WatchBadge(plusLabel, beacon: beacon),
                    ),
                ],
              )
            : tile,
      ),
    );
  }
}

/// Wiggles an overdue tile by `AppMotion.wiggleAngle` over
/// `AppMotion.wiggle`, at once and then once every `AppMotion.wiggleEvery`,
/// and stops after `AppMotion.wiggleTimes`. It does not wiggle under reduce
/// motion, and its ticker follows `TickerMode`.
class _Wiggle extends StatefulWidget {
  const new({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<_Wiggle> with SingleTickerProviderStateMixin {
  /// One cycle of `wiggleEvery`; the wiggle is its first `wiggle`.
  late final AnimationController _cycle = AnimationController(
    vsync: this,
    duration: AppMotion.wiggleEvery,
  )..addStatusListener(_onCycle);

  /// Turns of the cycle in degrees: left, right, a smaller left, rest.
  static final Animatable<double> _turn =
      TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 0, end: -1), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -1, end: 1), weight: 2),
        TweenSequenceItem(tween: Tween(begin: 1, end: -0.6), weight: 2),
        TweenSequenceItem(tween: Tween(begin: -0.6, end: 0), weight: 1),
      ]).chain(
        CurveTween(
          curve: Interval(
            0,
            AppMotion.wiggle.inMilliseconds /
                AppMotion.wiggleEvery.inMilliseconds,
            curve: AppMotion.wiggleCurve,
          ),
        ),
      );

  int _wiggles = 0;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AccessibilityPreferences.reduceMotionOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(_Wiggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) _wiggles = 0;
    _sync();
  }

  void _sync() {
    if (!widget.active || _reduced) {
      _cycle
        ..stop()
        ..value = 0;
    } else if (!_cycle.isAnimating && _wiggles < AppMotion.wiggleTimes) {
      _cycle.forward(from: 0);
    }
  }

  void _onCycle(AnimationStatus status) {
    if (!status.isCompleted) return;
    _wiggles++;
    if (_wiggles < AppMotion.wiggleTimes && widget.active && !_reduced) {
      _cycle.forward(from: 0);
    } else {
      _cycle.value = 0;
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _cycle,
      builder: (context, child) => Transform.rotate(
        angle: _turn.evaluate(_cycle) * AppMotion.wiggleAngle * math.pi / 180,
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// The chip of a free tile: a mint dot and the word in mint-ink on
/// mint-soft.
class _FreeChip extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.mintSoft,
        borderRadius: _LiquidTile._pillRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            const AppStatusDot(status: AppDotStatus.home),
            Flexible(
              child: Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: colors.mintInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The look of the pill at the bottom of a tile. Free is iris with a play
/// glyph, mine a light pill on iris, others outlined in ink with the nudge
/// glyph.
class _Pill extends StatelessWidget {
  const new({required this.label, required this.status, required this.onIris});

  final String label;
  final ItemStatus status;

  /// The pill sits on the iris tile of the person's own running item. An
  /// overdue item of theirs is ember, so its pill is outlined.
  final bool onIris;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final outlined = status != ItemStatus.free && !onIris;
    final (fill, ink, glyph) = switch (status) {
      ItemStatus.free => (scheme.primary, scheme.onPrimary, AppIcons.play),
      ItemStatus.mine when onIris => (scheme.onPrimary, scheme.primary, null),
      ItemStatus.mine => (
        scheme.surfaceContainerLowest,
        scheme.onSurface,
        null,
      ),
      ItemStatus.others => (
        scheme.surfaceContainerLowest,
        scheme.onSurface,
        AppIcons.nudge,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: _LiquidTile._pillRadius,
        border: outlined
            ? Border.all(color: ink, width: AppSizes.borderControl)
            : null,
        boxShadow: status == ItemStatus.free ? AppShadows.navActive : null,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.controlMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              if (glyph != null)
                AppIcon(glyph, size: AppSizes.glyphLg, color: ink),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTypography.label.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pill of a tile with [ItemBeacon.onAction], as a button of its own:
/// [margin] taller above and below than the drawn pill, so it is 48 to hit.
class _PillButton extends StatelessWidget {
  const new(this.beacon, {required this.child});

  final ItemBeacon beacon;
  final Widget child;

  static const double margin = (AppSizes.minTarget - AppSizes.controlMd) / 2;

  @override
  Widget build(BuildContext context) {
    final busy = beacon.busy;
    final longPress = beacon.onLongPress;
    return PressFeedback(
      enabled: !busy,
      child: TextButton(
        key: Key('item.beacon.${beacon.item.id}.action'),
        onPressed: busy ? ItemBeacon._ignore : beacon.onAction,
        onLongPress: busy && longPress != null ? ItemBeacon._ignore : longPress,
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.square(AppSizes.minTarget)),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: margin),
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          // A compact density would shrink the hit area under 48.
          visualDensity: VisualDensity.standard,
        ).merge(_quietWhile(busy)),
        child: Semantics(
          label: beacon.actionSemanticLabel,
          excludeSemantics: true,
          child: child,
        ),
      ),
    );
  }
}

/// The bell of a tile held by someone else: a round 48 [AppButton.icon], an
/// outlined bell, or a filled iris check once the member watches the item. One
/// node, named by the spoken label and toggled by [ItemBeacon.watching], so it
/// is its own button and the tile's is untouched.
class _WatchButton extends StatelessWidget {
  const new(this.beacon);

  final ItemBeacon beacon;

  @override
  Widget build(BuildContext context) {
    final watching = beacon.watching;
    return MergeSemantics(
      child: Semantics(
        toggled: watching,
        // The button ignores the pointer while it loads, so without this a
        // tap on the busy bell would fall through to the tile under it.
        child: AbsorbPointer(
          absorbing: beacon.watchBusy,
          child: AppButton.icon(
            key: Key('item.beacon.${beacon.item.id}.watch'),
            icon: watching ? AppIcons.check : AppIcons.bell,
            semanticLabel: beacon.watchSemanticLabel!,
            // A busy beacon stays focusable but inert, like its tile.
            onPressed: beacon.busy ? ItemBeacon._ignore : beacon.onWatch,
            variant: watching
                ? AppButtonVariant.primary
                : AppButtonVariant.secondary,
            loading: beacon.watchBusy,
            loadingSemanticLabel: beacon.watchBusySemanticLabel,
          ),
        ),
      ),
    );
  }
}

/// The Plus badge that hangs under the bell. It is drawn over the tile, so a
/// tap on it is the bell's, and it adds nothing for assistive technology: the
/// bell's spoken label carries it.
class _WatchBadge extends StatelessWidget {
  const new(this.label, {required this.beacon});

  final String label;
  final ItemBeacon beacon;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: beacon.watchBusy || beacon.busy ? null : beacon.onWatch,
        child: AppBadge.label(
          label,
          key: Key('item.beacon.${beacon.item.id}.plus'),
        ),
      ),
    );
  }
}

/// The room the Plus badge takes in the tile, so the name below it is never
/// covered at any text size: the badge itself, invisible, under the top row
/// and above the orb's inset.
class _WatchBadgeSlot extends StatelessWidget {
  const new(this.label, {required this.inset});

  final String label;
  final double inset;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: inset),
        child: Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: AppBadge.label(label),
        ),
      ),
    );
  }
}

/// The round glyph tile of a large beacon: sunken, or iris-deep on the iris
/// tile. While busy, a primary ring on a clay circle, so it shows on iris too.
class _GlyphTile extends StatelessWidget {
  const new(this.beacon, {this.onIris = false});

  final ItemBeacon beacon;
  final bool onIris;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final busy = beacon.busy;
    final glyph = AppIcon(
      beacon.item.icon,
      size: AppSizes.beaconLgGlyph,
      color: onIris && !busy ? scheme.onPrimary : scheme.onSurface,
    );
    return SizedBox.square(
      dimension: AppSizes.beaconLg,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: busy
              ? scheme.surfaceContainerLowest
              : (onIris ? colors.irisDeep : scheme.surfaceContainerHigh),
          shape: BoxShape.circle,
        ),
        child: busy
            ? Stack(
                alignment: Alignment.center,
                children: [
                  const AppProgressRing(
                    semanticLabel: null,
                    size: AppSizes.beaconLg,
                  ),
                  glyph,
                ],
              )
            : Center(child: glyph),
      ),
    );
  }
}

/// The button of a large beacon, over its surface: transparent, named by the
/// spoken label, and inert while busy.
class _TileButton extends StatelessWidget {
  const new(
    this.beacon, {
    required this.ink,
    required this.radius,
    required this.child,
  });

  final ItemBeacon beacon;
  final Color ink;
  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final busy = beacon.busy;
    final longPress = beacon._pillActs ? null : beacon.onLongPress;
    return TextButton(
      key: Key('item.beacon.${beacon.item.id}'),
      onPressed: busy ? ItemBeacon._ignore : beacon.onTap,
      onLongPress: busy && longPress != null ? ItemBeacon._ignore : longPress,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(AppSizes.minTarget, AppSizes.minTarget),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.all(_LiquidTile._padding),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: radius),
        ),
        alignment: AlignmentDirectional.topStart,
        foregroundColor: WidgetStatePropertyAll(ink),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ).merge(_quietWhile(busy)),
      child: Semantics(
        label: beacon.semanticLabel,
        value: busy ? beacon.busySemanticLabel : null,
        liveRegion: busy,
        excludeSemantics: true,
        child: child,
      ),
    );
  }
}

/// The row of an untracked item, under the grid: the glyph tile, the name
/// and the [ItemBeacon.statusLabel], on Glass when it floats and on Clay
/// otherwise, with `radius.row`.
class _UntrackedRow extends StatelessWidget {
  const new(this.beacon);

  final ItemBeacon beacon;

  static const _radius = BorderRadius.all(Radius.circular(AppRadius.row));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = _TileButton(
      beacon,
      ink: scheme.onSurface,
      radius: _radius,
      child: Row(
        spacing: _LiquidTile._padding,
        children: [
          _GlyphTile(beacon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  beacon.item.name,
                  style: AppTypography.label.copyWith(color: scheme.onSurface),
                ),
                Text(
                  beacon.statusLabel,
                  style: AppTypography.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return IgnorePointer(
      ignoring: beacon.busy,
      child: PressFeedback(
        enabled: !beacon.busy,
        child: beacon.floating
            ? GlassSurface(borderRadius: _radius, child: button)
            : DecoratedBox(
                decoration: ClayDecoration.of(context, borderRadius: _radius),
                child: button,
              ),
      ),
    );
  }
}
