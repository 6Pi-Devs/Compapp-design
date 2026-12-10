import 'dart:math' as math;

import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/light_decoration.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Side of a pebble. The number is the side in logical pixels. [s32], [s48]
/// and [s88] are the orbs of the Glasshouse artboards (Items and Calendar,
/// and the Account header).
enum AppPebbleSize {
  s28(AppSizes.pebbleXs, AppTypography.pebbleXs, AppTypography.pebbleXsPair),
  s32(AppSizes.orbSm, AppTypography.pebbleXs, AppTypography.pebbleXs),
  s36(AppSizes.pebbleSm, AppTypography.pebbleSm, AppTypography.pebbleSm),
  s44(AppSizes.pebbleMd, AppTypography.pebbleMd, AppTypography.pebbleMd),
  s48(AppSizes.orbMd, AppTypography.orbMd, AppTypography.orbMd),
  s56(AppSizes.pebbleLg, AppTypography.pebbleLg, AppTypography.pebbleLg),
  s72(AppSizes.pebbleXl, AppTypography.pebbleXl, AppTypography.pebbleXl),
  s88(AppSizes.orbLg, AppTypography.orbLg, AppTypography.orbLg);

  new(this.side, this.initialsStyle, this.pairStyle);

  final double side;

  /// The font token of one initial at this size (the board size).
  final TextStyle initialsStyle;

  /// The font token of two initials. Only s28 reduces it, so "MW" fits.
  final TextStyle pairStyle;

  /// The font token for [initials]: one letter keeps the board size, two use
  /// [pairStyle].
  TextStyle styleFor(String initials) =>
      initials.characters.length > 1 ? pairStyle : initialsStyle;

  /// Whether the pebble draws the away and admin badges: from s44 up. Below
  /// that the badges would cover the initials, so s28, s32 and s36 draw the
  /// plain orb and leave away and admin to the semantic label and the text
  /// nearby.
  bool get hasBadges => side >= AppSizes.pebbleMd;
}

/// Where a member is. [home] adds nothing to the pebble: [away] (a moon
/// badge), [invited] (a dashed outline, no fill) and [unknown] (a neutral
/// body with a solid ring, no member light) are drawn.
enum AppPebbleStatus { home, away, invited, unknown }

/// A person, drawn as a member light: their initials in ink on an orb that
/// emits their colour (the Light material, `LightDecoration`).
///
/// The color comes from [joinOrder] through `AppColors.lightAt`. Pass a
/// stable join sequence (the order in which members joined the home), never a
/// list index: an index shifts every color after a member who leaves. The
/// orb never identifies a person by colour alone: the initials are always
/// drawn and [semanticLabel] carries the name.
///
/// The orb is a circle with a radial highlight from white to the light, a
/// 2 px white ring and a glow in that light instead of a neutral shadow, the
/// same in both themes. The initials are always ink (`AppColors.onLight`),
/// which keeps 4.5:1 on every member light.
///
/// Status and role are drawn as shapes: [AppPebbleStatus.away] is a moon
/// badge, [AppPebbleStatus.invited] a dashed outline without fill or light,
/// [AppPebbleStatus.unknown] a neutral body with a solid ring and no member
/// light, [isAdmin] a key badge and [isYou] a solid 2 px ring. When [isYou]
/// meets [AppPebbleStatus.invited] or [AppPebbleStatus.unknown], the solid
/// ring wins over the dashed one and over the status ring.
///
/// A member who has not said where they are is drawn as
/// [AppPebbleStatus.unknown] and named generically by the caller (for example
/// "Roommate 1") in [initials] and [semanticLabel]: the package holds no user
/// text. [joinOrder] is accepted and not used for it. The unknown cue lives in
/// the body and its ring, never in a badge, so it shows at every size.
///
/// The ring of a lit orb is inset by its own width and drawn in ink
/// (`AppColors.onLight`): the member lights stay bright in both themes while
/// the theme ink turns light in dark mode, so it would vanish against the
/// light. An invited orb has no fill, and an unknown one a neutral fill, so
/// their rings sit at the edge in the theme inks.
///
/// [floating] opts into the idle float of the orbs: the orb rises and falls
/// by `AppMotion.floatDistance` (3 px) in a loop of `AppMotion.float` to
/// `AppMotion.floatMax` (4 to 5 s, picked by [joinOrder] so a row of orbs does
/// not move in step). It is off by default, so lists stay still, and off
/// under reduce motion. It moves the paint only, never the layout.
///
/// The orb takes a square box. At text scale 1 it is exactly [size], for
/// every state and for one or two initials up to "MW": the font tokens are
/// sized so the font's whole ascent and descent, accents and descenders
/// included, stay inside the ring band with a gap. Wider pairs ("WW", "ÆW") do
/// not fit the smallest sizes at a readable font size, so there the orb grows
/// by a pixel or two instead of shrinking the text. With larger text it
/// grows, from the scaled text alone and without a jump, never shrinking the
/// initials: the side is the larger of [size] and what the text needs.
///
/// From s44 up the side also reserves room for the two badge circles, in every
/// state, so orbs of one size stay equal in a row. The clearance is the text
/// line box, whose height is the capital height: capitals are never covered
/// by a badge, at any text scale. On s44 and up a badge may cover the tip of
/// an accent or a descender on two-letter initials ("MÁ" under the key, "Wg"
/// under the moon): that is accepted, so the orbs keep their exact sizes. The
/// ring is different: the whole ascent and descent of the font stay inside
/// its band.
///
/// The away and admin badges render only from s44 up (see
/// [AppPebbleSize.hasBadges]). On s28, s32 and s36 away and admin are not
/// drawn: say them in [semanticLabel] and in the text next to the orb.
///
/// The status badge hangs at the bottom trailing corner of the orb's box. The
/// admin key hangs at the top trailing corner, so it never covers the status
/// badge. Both hang `AppSizes.pebbleBadgeOffset` (4) outside the box and
/// mirror in right-to-left. A row of orbs needs at least `AppSpacing.xs`
/// between them and no clipping parent, or the badges and the glow are cut
/// off or touch the neighbor.
///
/// [semanticLabel] is the whole spoken description ("Ana, you, admin", or
/// "Roommate 1" for an unknown member) and must not be empty: the orb is one
/// image node and everything drawn in it is excluded. It has
/// `container: true`, so it is a node of its own under a parent that does not
/// merge. Under a parent that merges its children (a `MergeSemantics` row, as a
/// member row will be) it merges into that node, as every semantic child does,
/// and its label joins the row's.
class AppPebble extends StatelessWidget {
  const new({
    required this.initials,
    required this.joinOrder,
    required this.semanticLabel,
    this.size = AppPebbleSize.s44,
    this.status = AppPebbleStatus.home,
    this.isYou = false,
    this.isAdmin = false,
    this.floating = false,
    super.key,
  }) : assert(semanticLabel != '', 'The pebble needs a spoken label');

  final String initials;

  /// Position of the member in the home, which picks the pebble color.
  final int joinOrder;
  final String semanticLabel;
  final AppPebbleSize size;
  final AppPebbleStatus status;
  final bool isYou;
  final bool isAdmin;

  /// Whether the orb floats idly. Off by default and under reduce motion.
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final invited = status == AppPebbleStatus.invited;
    final unknown = status == AppPebbleStatus.unknown;
    final away = status == AppPebbleStatus.away;
    final unlit = invited || unknown;

    final outline = switch ((status, isYou)) {
      (AppPebbleStatus.invited, false) => _Outline(
        color: scheme.onSurfaceVariant,
        width: AppSizes.borderDashed,
        dashed: true,
      ),
      (AppPebbleStatus.unknown, false) => _Outline(
        color: scheme.onSurfaceVariant,
        width: AppSizes.borderDashed,
      ),
      (AppPebbleStatus.invited || AppPebbleStatus.unknown, true) => _Outline(
        color: scheme.onSurface,
        width: AppSizes.borderEmphasis,
      ),
      (AppPebbleStatus.home || AppPebbleStatus.away, true) => _Outline(
        color: colors.onLight,
        width: AppSizes.borderEmphasis,
        inset: AppSizes.borderEmphasis,
      ),
      (AppPebbleStatus.home || AppPebbleStatus.away, false) => null,
    };

    // The side: the nominal one, or what the scaled initials need. The text
    // line box must clear the badge squares of both trailing corners (reserved
    // from s44 up in every state, so equal pebbles stay equal), and the font's
    // whole ascent and descent must stay inside the ring band and a gap: the
    // line box can be shorter than the font's envelope, and accents and
    // descenders live in the difference. The width is rounded up to a whole
    // pixel: the ink of an accented capital can pass its advance by a sliver.
    final textStyle = size.styleFor(initials);
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    TextPainter layout(TextStyle style) => TextPainter(
      text: TextSpan(text: initials, style: style),
      textDirection: direction,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final boxed = layout(textStyle);
    final natural = layout(
      TextStyle(
        fontFamily: textStyle.fontFamily,
        fontSize: textStyle.fontSize,
        fontWeight: textStyle.fontWeight,
        fontVariations: textStyle.fontVariations,
        fontFeatures: textStyle.fontFeatures,
        letterSpacing: textStyle.letterSpacing,
      ),
    );
    final boxedLine = boxed.computeLineMetrics();
    final naturalLine = natural.computeLineMetrics();
    final reach = boxedLine.isEmpty || naturalLine.isEmpty
        ? 0.0
        : math.max(
            naturalLine.first.ascent - boxedLine.first.ascent,
            naturalLine.first.descent - boxedLine.first.descent,
          );
    final textWidth = boxed.width;
    final textHeight = boxed.height;
    boxed.dispose();
    natural.dispose();
    final showAway = away && size.hasBadges;
    final showAdmin = isAdmin && size.hasBadges;
    final badgeRoom = size.hasBadges
        ? textHeight + 2 * (AppSizes.pebbleBadge - AppSizes.pebbleBadgeOffset)
        : 0.0;
    final side = math.max(
      math.max(size.side, badgeRoom),
      math.max(
        (textWidth + 2 * AppSpacing.xs).ceilToDouble(),
        textHeight + 2 * (AppSpacing.xs + math.max(0, reach)),
      ),
    );

    final face = SizedBox.square(
      dimension: side,
      child: CustomPaint(
        foregroundPainter: outline == null
            ? null
            : _OutlinePainter(outline, AppRadius.orb(side)),
        child: DecoratedBox(
          decoration: switch (status) {
            AppPebbleStatus.invited => const BoxDecoration(
              shape: BoxShape.circle,
            ),
            AppPebbleStatus.unknown => BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surfaceContainerHigh,
            ),
            AppPebbleStatus.home || AppPebbleStatus.away => LightDecoration.of(
              colors.lightAt(joinOrder),
              brightness: scheme.brightness,
            ),
          },
          child: Center(
            child: Text(
              initials,
              style: textStyle.copyWith(
                color: unlit ? scheme.onSurfaceVariant : colors.onLight,
              ),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
            ),
          ),
        ),
      ),
    );

    final orb = Stack(
      clipBehavior: Clip.none,
      children: [
        face,
        if (showAway)
          PositionedDirectional(
            end: -AppSizes.pebbleBadgeOffset,
            bottom: -AppSizes.pebbleBadgeOffset,
            child: _Badge(
              key: const Key('pebble.badge.away'),
              icon: AppIcons.away,
              fill: scheme.onSurfaceVariant,
              glyph: scheme.surfaceContainerLowest,
            ),
          ),
        if (showAdmin)
          PositionedDirectional(
            end: -AppSizes.pebbleBadgeOffset,
            top: -AppSizes.pebbleBadgeOffset,
            child: _Badge(
              key: const Key('pebble.badge.admin'),
              icon: AppIcons.adminKey,
              fill: scheme.inverseSurface,
              glyph: scheme.onInverseSurface,
            ),
          ),
      ],
    );

    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: floating ? _Float(joinOrder: joinOrder, child: orb) : orb,
    );
  }
}

/// The idle float of an orb: up by `AppMotion.floatDistance` and back, eased,
/// once per loop. Off under reduce motion.
class _Float extends StatefulWidget {
  const new({required this.joinOrder, required this.child});

  final int joinOrder;
  final Widget child;

  @override
  State<_Float> createState() => _FloatState();
}

class _FloatState extends State<_Float> with TickerProviderStateMixin {
  AnimationController? _controller;

  /// One loop, from `AppMotion.float` to `AppMotion.floatMax` by the member
  /// light, so neighbours do not move in step.
  Duration get _period {
    final lights = AppColors.lightNames.length;
    final step = widget.joinOrder % lights / (lights - 1);
    return AppMotion.float + (AppMotion.floatMax - AppMotion.float) * step;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Float oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (AccessibilityPreferences.reduceMotionOf(context)) {
      _controller?.dispose();
      _controller = null;
      return;
    }
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: _period,
    );
    if (controller.duration != _period) controller.duration = _period;
    if (!controller.isAnimating) controller.repeat();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;
    return AnimatedBuilder(
      animation: controller,
      // The orb is painted once and only moved: the float repaints no glow.
      child: RepaintBoundary(child: widget.child),
      builder: (context, child) {
        final t = controller.value;
        final half = t < 0.5 ? t * 2 : (1 - t) * 2;
        return Transform.translate(
          offset: Offset(
            0,
            -AppMotion.floatDistance * AppMotion.floatCurve.transform(half),
          ),
          child: child,
        );
      },
    );
  }
}

/// A small circle with a glyph, cut out of the orb by a ring in the card
/// color.
class _Badge extends StatelessWidget {
  const new({
    required this.icon,
    required this.fill,
    required this.glyph,
    super.key,
  });

  final AppIcons icon;
  final Color fill;
  final Color glyph;

  @override
  Widget build(BuildContext context) {
    const side = AppSizes.pebbleBadge;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          width: AppSizes.borderEmphasis,
        ),
      ),
      child: SizedBox.square(
        dimension: side,
        child: Center(
          child: AppIcon(icon, size: AppSizes.pebbleBadgeGlyph, color: glyph),
        ),
      ),
    );
  }
}

/// The ring of a pebble: its [color] and [width], solid or [dashed], drawn
/// [inset] from the edge.
class _Outline {
  const new({
    required this.color,
    required this.width,
    this.inset = 0,
    this.dashed = false,
  });

  final Color color;
  final double width;
  final double inset;
  final bool dashed;
}

class _OutlinePainter extends CustomPainter {
  const new(this.outline, this.radius);

  final _Outline outline;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final width = outline.width;
    final ring = radius
        .toRRect(Offset.zero & size)
        .deflate(outline.inset + width / 2);
    final paint = Paint()
      ..color = outline.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    if (!outline.dashed) {
      canvas.drawRRect(ring, paint);
      return;
    }
    final dash = width * AppSizes.dash;
    final period = dash + width * AppSizes.dashGap;
    for (final metric in (Path()..addRRect(ring)).computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += period) {
        canvas.drawPath(
          metric.extractPath(start, math.min(start + dash, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_OutlinePainter oldDelegate) =>
      oldDelegate.outline.color != outline.color ||
      oldDelegate.outline.width != outline.width ||
      oldDelegate.outline.inset != outline.inset ||
      oldDelegate.outline.dashed != outline.dashed ||
      oldDelegate.radius != radius;
}
