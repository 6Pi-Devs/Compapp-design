import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/atoms/app_liquid_fill.dart';
import 'package:compapp_design/src/atoms/app_pebble.dart';
import 'package:compapp_design/src/atoms/app_progress_ring.dart';
import 'package:compapp_design/src/atoms/app_status_dot.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/item_status.dart';
import 'package:compapp_design/src/models/item_view.dart';
import 'package:compapp_design/src/models/member_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';

/// How big an [ItemBeacon] is. [regular] is the chip pinned to a room of the
/// plan. [large] is the liquid timer tile of the Items and Dashboard grids.
enum ItemBeaconSize { regular, large }

/// A shared thing of the home: its glyph, its name and who has it, as one
/// button.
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
///
/// The words always say the state: the liquid adds nothing a screen reader
/// needs. [caption], [numeral], [level], [holder] and [actionLabel] are drawn
/// by the tile only; the chip ignores them.
///
/// While [busy] (an action started from the beacon is running) the glyph
/// sits in a primary ring, whatever the status, and the beacon keeps its
/// size, its element tree and its keyboard focus. Taps, long presses, Enter
/// and Space, and the semantic actions are all ignored. It is still a button
/// named by [semanticLabel], with [busySemanticLabel] as its value in a live
/// region (Flutter has no busy flag).
///
/// [onTap] is the main action. [onLongPress] is an optional secondary one
/// (it is also a semantic long press action), such as choosing for how long
/// to start a free item.
///
/// The beacon is one button named by [semanticLabel] ("Washer, in use by
/// Carlos, 34 minutes"; "Start Washer. Hold to choose for how long."), which
/// replaces the visible texts for assistive technology, so the ring, the
/// orb, the glyphs, the pill and the texts add nothing of their own. It is
/// at least `AppSizes.minDrawn` (44) drawn and 48 to hit, and grows with
/// large text: the texts wrap, nothing is clamped. It mirrors in
/// right-to-left except the ring, which is a clock face.
class ItemBeacon extends StatelessWidget {
  const new({
    required this.item,
    required this.status,
    required this.statusLabel,
    required this.semanticLabel,
    required this.onTap,
    this.onLongPress,
    this.busy = false,
    this.busySemanticLabel,
    this.size = ItemBeaconSize.regular,
    this.caption,
    this.numeral,
    this.level,
    this.holder,
    this.actionLabel,
    super.key,
  }) : assert(semanticLabel != '', 'The beacon needs a spoken label'),
       assert(
         !busy || (busySemanticLabel != null && busySemanticLabel != ''),
         'A busy beacon needs a spoken label for its busy state',
       );

  final ItemView item;

  /// Who has the item: nobody, the person, or someone else.
  final ItemStatus status;

  /// The status line under the name: the time in use, or that it is free.
  final String statusLabel;
  final String semanticLabel;
  final VoidCallback onTap;

  /// An optional secondary action. Null: a long press does nothing.
  final VoidCallback? onLongPress;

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
  /// "Nudge"). It shows what a tap does; the whole tile is the button. Null
  /// draws no pill.
  final String? actionLabel;

  static void _ignore() {}

  @override
  Widget build(BuildContext context) {
    if (size == ItemBeaconSize.large) return _LiquidTile(this);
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
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size.square(AppSizes.minDrawn),
        ),
        // A busy beacon stays focusable but is inert: no ink and no click
        // sound on Enter, Space or a switch-access activation.
        overlayColor: busy
            ? const WidgetStatePropertyAll(Colors.transparent)
            : null,
        splashFactory: busy ? NoSplash.splashFactory : null,
        enableFeedback: busy ? false : null,
        padding: const WidgetStatePropertyAll(
          EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.xs,
          ),
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.row)),
          ),
        ),
      ),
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

/// The liquid timer tile, [ItemBeaconSize.large].
class _LiquidTile extends StatelessWidget {
  const new(this.beacon);

  final ItemBeacon beacon;

  static const _radius = BorderRadius.all(Radius.circular(AppRadius.tile));
  static const _pillRadius = BorderRadius.all(Radius.circular(AppRadius.pill));

  /// 12 around the content, the 14 of the artboards on the spacing scale.
  static const double _padding = AppSpacing.sm + AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final beacon = this.beacon;
    final mine = beacon.status == ItemStatus.mine;
    final ink = mine ? scheme.onPrimary : scheme.onSurface;
    final level = beacon.level;
    final holder = beacon.holder;

    final liquid = switch (beacon.status) {
      ItemStatus.free => null,
      ItemStatus.mine => colors.irisDeep,
      ItemStatus.others => Color.lerp(
        scheme.surfaceContainerLowest,
        holder == null ? scheme.primary : colors.lightAt(holder.joinOrder),
        AppDecor.liquidTint,
      ),
    };

    final glyph = AppIcon(
      beacon.item.icon,
      size: AppSizes.beaconLgGlyph,
      color: beacon.busy ? scheme.onSurface : ink,
    );
    final leading = SizedBox.square(
      dimension: AppSizes.beaconLg,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: beacon.busy
              ? scheme.surfaceContainerLowest
              : (mine ? colors.irisDeep : scheme.surfaceContainerHigh),
          shape: BoxShape.circle,
        ),
        child: beacon.busy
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

    final trailing = switch (beacon.status) {
      ItemStatus.free => _FreeChip(beacon.statusLabel),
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
          const SizedBox(height: AppSpacing.sm),
          Text(
            beacon.item.name,
            style: AppTypography.label.copyWith(color: ink),
          ),
          if (!mine && line != null) line,
          const Spacer(),
          if (mine && line != null) line,
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _Pill(label: actionLabel, status: beacon.status),
          ],
        ],
      ),
    );

    final button = TextButton(
      key: Key('item.beacon.${beacon.item.id}'),
      onPressed: beacon.busy ? ItemBeacon._ignore : beacon.onTap,
      onLongPress: beacon.busy && beacon.onLongPress != null
          ? ItemBeacon._ignore
          : beacon.onLongPress,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(AppSizes.minTarget, AppSizes.minTarget),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(_padding)),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: _radius),
        ),
        alignment: AlignmentDirectional.topStart,
        foregroundColor: WidgetStatePropertyAll(ink),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        // A busy tile stays focusable but is inert: no ink and no click sound
        // on Enter, Space or a switch-access activation.
        overlayColor: beacon.busy
            ? const WidgetStatePropertyAll(Colors.transparent)
            : null,
        splashFactory: beacon.busy ? NoSplash.splashFactory : null,
        enableFeedback: beacon.busy ? false : null,
      ),
      child: Semantics(
        label: beacon.semanticLabel,
        value: beacon.busy ? beacon.busySemanticLabel : null,
        liveRegion: beacon.busy,
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.itemTile - 2 * _padding,
          ),
          child: content,
        ),
      ),
    );

    return IgnorePointer(
      ignoring: beacon.busy,
      child: PressFeedback(
        enabled: !beacon.busy,
        child: DecoratedBox(
          decoration: mine
              ? BoxDecoration(
                  color: scheme.primary,
                  borderRadius: _radius,
                  boxShadow: AppShadows.navActive,
                )
              : ClayDecoration.of(context, borderRadius: _radius),
          child: Stack(
            children: [
              if (liquid != null && level != null)
                Positioned.fill(
                  child: AppLiquidFill(
                    level: level,
                    color: liquid,
                    staggerIndex: beacon.item.id.hashCode,
                  ),
                ),
              button,
            ],
          ),
        ),
      ),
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

/// The pill at the bottom of a tile. It is drawn, not a button: the whole
/// tile is the button. Free is iris with a play glyph, mine a light pill on
/// iris, others outlined in ink with the nudge glyph.
class _Pill extends StatelessWidget {
  const new({required this.label, required this.status});

  final String label;
  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (fill, ink, glyph) = switch (status) {
      ItemStatus.free => (scheme.primary, scheme.onPrimary, AppIcons.play),
      ItemStatus.mine => (scheme.onPrimary, scheme.primary, null),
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
        border: status == ItemStatus.others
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
