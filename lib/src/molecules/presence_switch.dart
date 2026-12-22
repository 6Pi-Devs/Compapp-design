import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/equal_pair.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/foundation/render_equal_pair.dart';
import 'package:compapp_design/src/foundation/spring_motion.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/presence.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The "I'm home / I'm away" switch: two buttons on a Glass track and an iris
/// thumb under the selected one, like a light switch.
///
/// The track is Glass (`GlassSurface`), so it counts towards the three glass
/// surfaces of a screen; with reduce transparency or high contrast it is Clay.
/// It is a pill `AppSizes.presenceSwitch` (60) tall while the sides fit side by
/// side on one line, and keeps that corner when they grow or stack, so a pill
/// never cuts into the labels at large text.
///
/// The thumb is iris (primary) with its glow at either side and slides on
/// `AppMotion.toggleSpring`, with a small overshoot. With reduce motion it
/// fades from one side to the other over the spring's reduced fade (150 ms)
/// instead. Each side has its glyph (a house, a moon) and its label, and the
/// selected one is the only one under the thumb, so the state is never told by
/// color alone, and the group says which side is checked.
///
/// While the thumb slides, every label and glyph is drawn twice: in ink on the
/// track, where the thumb is not, and in the color that reads on the thumb,
/// where it is, clipped to the thumb's rectangle of that frame. Every pixel
/// therefore has the right color for what is under it on every frame, as in an
/// iOS segmented control, and no color is ever blended between the two. At
/// rest, and while it fades, each side is drawn once.
///
/// Without a [value], while the person has not said, neither side is selected:
/// both faces are drawn as the unselected one and there is no thumb. The first
/// choice brings the thumb in under its side, fading and growing in place from
/// `AppMotion.popFromScale` on the same spring, so it never slides from the
/// other side. A [value] that goes back to null plays that in reverse. With
/// reduce motion the thumb only fades.
///
/// Choosing a side that is not selected plays a light haptic
/// (`HapticFeedback.lightImpact`) before [onChanged] is called, so the app
/// does not have to.
///
/// For assistive technology it is a group named by [semanticLabel] ("Your
/// presence") with two toggle buttons, [homeLabel] and [awayLabel], the one of
/// [value] checked and neither without it. The glyphs and the second drawing
/// add nothing. Each side is focusable with the ink ring and activated by tap,
/// Enter and Space. Choosing the selected side does nothing, and [onChanged]
/// is never called with [value].
///
/// A null [onChanged] disables the switch, as in Flutter's `Switch`: taps do
/// nothing, neither side takes focus, and the semantics say it is not enabled
/// while keeping the labels and which side is checked. Material's 38% dimming
/// would wash the labels out, so it is drawn with the disabled conventions of
/// the other controls instead: the thumb is the muted ink (`onSurfaceVariant`)
/// with no glow, under the label and glyph of the selected side in
/// `surfaceContainerLowest`, and the other side is in the muted ink, so the
/// selected side stays the one that is filled. [value] can still change from
/// outside and the thumb slides to it, as the app does while it sends the new
/// side.
///
/// A side has no padding at its sides, only the 8 px gap after the glyph, so a
/// short phrase such as "Estoy en casa" keeps to one line beside `KnockButton`
/// on a 390 wide phone.
///
/// Both sides grow together with large text: the labels wrap by word and
/// nothing is clamped. The sides share the width equally while the longest
/// word of each fits its half, and when one does not they stack, each as wide
/// as the track, so no word is ever cut; the thumb then slides down or up. It
/// needs a bounded width and mirrors in right-to-left, with the home side at
/// the start.
class PresenceSwitch extends StatefulWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.homeLabel,
    required this.awayLabel,
    required this.semanticLabel,
    super.key,
  }) : assert(homeLabel != '', 'The home side needs a label'),
       assert(awayLabel != '', 'The away side needs a label'),
       assert(semanticLabel != '', 'The group needs a spoken label');

  /// The selected side, or null when none is.
  final Presence? value;
  final ValueChanged<Presence>? onChanged;
  final String homeLabel;
  final String awayLabel;
  final String semanticLabel;

  static const double _inset = AppSpacing.xs;
  static const double _sideHeight = AppSizes.presenceSwitch - 2 * _inset;
  static const double _trackRadius = AppSizes.presenceSwitch / 2;
  static const double _sideRadius = _trackRadius - _inset;

  @override
  State<PresenceSwitch> createState() => _PresenceSwitchState();
}

class _PresenceSwitchState extends State<PresenceSwitch>
    with TickerProviderStateMixin {
  /// 0 under the home side, 1 under the away side. Unbounded, so the spring
  /// overshoots the side it goes to. With reduce motion it is how far the fade
  /// from home to away has gone.
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: _targetOf(widget.value),
  );

  /// 0 with no thumb, 1 with a whole one. Unbounded, as [_position].
  late final AnimationController _shown = AnimationController.unbounded(
    vsync: this,
    value: widget.value == null ? 0 : 1,
  );

  static double _targetOf(Presence? value) => value == Presence.away ? 1 : 0;

  void _spring(AnimationController controller, double target) {
    unawaited(
      SpringMotion.animateTo(
        context,
        controller,
        target,
        spring: AppMotion.toggleSpring,
      ),
    );
  }

  @override
  void didUpdateWidget(PresenceSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    final from = oldWidget.value;
    final to = widget.value;
    if (from == to) return;
    if (to == null) {
      // It leaves from under the side it had, also in the middle of a slide.
      _position.value = _targetOf(from);
      _spring(_shown, 0);
    } else if (from == null) {
      // It arrives under its side: one still leaving the other side is
      // dropped rather than slid across.
      if (_position.value != _targetOf(to)) _shown.value = 0;
      _position.value = _targetOf(to);
      _spring(_shown, 1);
    } else {
      // A slide moves a whole thumb, also one that was still arriving.
      _shown.value = 1;
      _spring(_position, _targetOf(to));
    }
  }

  @override
  void dispose() {
    _position.dispose();
    _shown.dispose();
    super.dispose();
  }

  void _choose(Presence side) {
    unawaited(HapticFeedback.lightImpact());
    widget.onChanged!(side);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.onChanged != null;
    final crossFade = AccessibilityPreferences.reduceMotionOf(context);
    final labels = {
      Presence.home: widget.homeLabel,
      Presence.away: widget.awayLabel,
    };
    final onThumb = enabled ? scheme.onPrimary : scheme.surfaceContainerLowest;
    final offThumb = enabled ? scheme.onSurface : scheme.onSurfaceVariant;

    return Semantics(
      key: const Key('presence.switch'),
      container: true,
      role: SemanticsRole.radioGroup,
      label: widget.semanticLabel,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(PresenceSwitch._trackRadius),
        child: Padding(
          padding: const EdgeInsets.all(PresenceSwitch._inset),
          child: ListenableBuilder(
            listenable: Listenable.merge([_position, _shown]),
            builder: (context, _) {
              final position = _position.value;
              final sliding = _position.isAnimating && !crossFade;
              // How much of the thumb each side holds, for the fade.
              final away = position.clamp(0.0, 1.0);
              final shown = _shown.value.clamp(0.0, 1.0);
              final held = {
                Presence.home: (1 - away) * shown,
                Presence.away: away * shown,
              };
              return _ThumbPair(
                spacing: PresenceSwitch._inset,
                textDirection: Directionality.of(context),
                position: position,
                crossFade: crossFade,
                shown: _shown.value,
                fill: enabled ? scheme.primary : scheme.onSurfaceVariant,
                glow: enabled,
                radius: PresenceSwitch._sideRadius,
                children: [
                  for (final side in Presence.values)
                    _Shell(
                      side: side,
                      label: labels[side]!,
                      selected: widget.value == side,
                      hideFace: sliding,
                      color: Color.lerp(offThumb, onThumb, held[side]!)!,
                      onChosen: enabled ? () => _choose(side) : null,
                    ),
                  if (sliding) ...[
                    for (final side in Presence.values)
                      _Overlay(
                        face: _Face(
                          side: side,
                          label: labels[side]!,
                          color: offThumb,
                        ),
                      ),
                    for (final side in Presence.values)
                      _Overlay(
                        face: _Face(
                          side: side,
                          label: labels[side]!,
                          color: onThumb,
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The glyph and the label of one side in one [color].
class _Face extends StatelessWidget {
  const new({required this.side, required this.label, required this.color});

  final Presence side;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = switch (side) {
      Presence.home => AppIcons.home,
      Presence.away => AppIcons.away,
    };
    // Self-contained: the same style in the button and in the second drawing,
    // whatever text style is around the switch (a line limit, an italic, an
    // underline), so the label never changes while the thumb slides.
    return DefaultTextStyle(
      style: AppTypography.label,
      textAlign: TextAlign.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(icon, size: AppSizes.glyphAction, color: color),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                // A wrapped label takes its longest line, not the whole side,
                // so the glyph stays next to it and off the thumb's edge.
                textWidthBasis: TextWidthBasis.longestLine,
                style: AppTypography.label.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The button of one side. It draws its face in [color], the color that reads
/// on what is under it (the on-color of the thumb when selected, ink when not,
/// a blend of the two while the thumb fades), and none while the thumb slides,
/// when the overlays draw it. A null [onChosen] is the disabled switch: the
/// button takes no press and no focus.
class _Shell extends StatelessWidget {
  const new({
    required this.side,
    required this.label,
    required this.selected,
    required this.hideFace,
    required this.color,
    required this.onChosen,
  });

  final Presence side;
  final String label;
  final bool selected;
  final bool hideFace;
  final Color color;
  final VoidCallback? onChosen;

  static void _keep() {}

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onChosen != null;

    return TextButton(
      key: Key('presence.switch.${side.name}'),
      // Choosing the side that is already selected does nothing, but it stays
      // a focusable, enabled button that says it is checked.
      onPressed: enabled && selected ? _keep : onChosen,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size.fromHeight(PresenceSwitch._sideHeight),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(PresenceSwitch._sideRadius),
            ),
          ),
        ),
        foregroundColor: WidgetStatePropertyAll(scheme.onSurface),
      ),
      child: Semantics(
        label: label,
        checked: selected,
        inMutuallyExclusiveGroup: true,
        excludeSemantics: true,
        child: Visibility(
          visible: !hideFace,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: _Face(side: side, label: label, color: color),
        ),
      ),
    );
  }
}

/// A second drawing of a face, laid out like the button under it. It takes no
/// pointer, no focus and no semantics: the button is the only control.
class _Overlay extends StatelessWidget {
  const new({required this.face});

  final Widget face;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(child: Center(child: face)),
    );
  }
}

/// A pair of sides ([EqualPair]) that also paints the thumb under the selected
/// one, if any.
///
/// The children are the two buttons, and while the thumb slides four more, in
/// this order: the ink face of each side, then its face on the thumb. They get
/// the size and place of the button of their side. The ink ones are clipped to
/// what is outside the thumb and the others to the thumb.
class _ThumbPair extends EqualPair {
  const new({
    required super.spacing,
    required super.textDirection,
    required this.position,
    required this.crossFade,
    required this.shown,
    required this.fill,
    required this.glow,
    required this.radius,
    required super.children,
  });

  /// Where the thumb is, from 0 (under the first side) to 1 (under the
  /// second), past either end while the spring overshoots. With [crossFade],
  /// how far the fade from the first side to the second has gone.
  final double position;
  final bool crossFade;

  /// How much of the thumb there is, from 0 (none) to 1, past 1 while the
  /// spring overshoots. It fades the thumb and, without [crossFade], scales it.
  final double shown;
  final Color fill;

  /// Whether the thumb glows in its colour (`elevation.nav-active`).
  final bool glow;
  final double radius;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderThumbPair(
    spacing,
    textDirection,
    position: position,
    crossFade: crossFade,
    shown: shown,
    fill: fill,
    glow: glow,
    radius: radius,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderThumbPair renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject
      ..position = position
      ..crossFade = crossFade
      ..shown = shown
      ..fill = fill
      ..glow = glow
      ..radius = radius;
  }
}

class _RenderThumbPair extends RenderEqualPair {
  new(
    super.spacing,
    super.textDirection, {
    required this._position,
    required this._crossFade,
    required this._shown,
    required this._fill,
    required this._glow,
    required this._radius,
  });

  double _position;
  double get position => _position;
  set position(double value) {
    if (value == _position) return;
    _position = value;
    markNeedsPaint();
  }

  bool _crossFade;
  bool get crossFade => _crossFade;
  set crossFade(bool value) {
    if (value == _crossFade) return;
    _crossFade = value;
    markNeedsPaint();
  }

  double _shown;
  double get shown => _shown;
  set shown(double value) {
    if (value == _shown) return;
    _shown = value;
    markNeedsPaint();
  }

  Color _fill;
  Color get fill => _fill;
  set fill(Color value) {
    if (value == _fill) return;
    _fill = value;
    markNeedsPaint();
  }

  bool _glow;
  bool get glow => _glow;
  set glow(bool value) {
    if (value == _glow) return;
    _glow = value;
    markNeedsPaint();
  }

  double _radius;
  double get radius => _radius;
  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  Rect _sideRect(RenderBox side) =>
      (side.parentData! as BoxParentData).offset & side.size;

  /// The [thumb], with its glow and its inner top highlight, at
  /// [opacity].
  void _paintThumb(Canvas canvas, RRect thumb, double opacity) {
    if (opacity <= 0) return;
    Color faded(Color color) => color.withValues(alpha: color.a * opacity);
    if (_glow) {
      for (final shadow in AppShadows.navActive) {
        canvas.drawRRect(
          thumb.shift(shadow.offset).inflate(shadow.spreadRadius),
          shadow.toPaint()..color = faded(shadow.color),
        );
      }
    }
    canvas.drawRRect(thumb, Paint()..color = faded(_fill));
    if (!_glow) return;
    canvas
      ..save()
      ..clipRRect(thumb);
    for (final highlight in AppShadows.navActiveInset) {
      // An inset shadow lights the band of the thumb that its copy, moved by
      // the offset, leaves uncovered.
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(thumb.outerRect.inflate(highlight.offset.distance))
          ..addRRect(thumb.shift(highlight.offset)),
        highlight.toPaint()..color = faded(highlight.color),
      );
    }
    canvas.restore();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final children = getChildrenAsList();
    final bounds = Offset.zero & size;
    final scale = _crossFade
        ? 1.0
        : lerpDouble(AppMotion.popFromScale, 1, _shown)!;
    RRect thumbAt(double at) {
      final side = Rect.lerp(_sideRect(first), _sideRect(second), at)!;
      return RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: side.center,
          width: side.width * scale,
          height: side.height * scale,
        ),
        Radius.circular(_radius),
      ).shift(offset);
    }

    final opacity = _shown.clamp(0.0, 1.0);
    if (_crossFade) {
      final away = _position.clamp(0.0, 1.0);
      _paintThumb(context.canvas, thumbAt(0), (1 - away) * opacity);
      _paintThumb(context.canvas, thumbAt(1), away * opacity);
    } else {
      _paintThumb(context.canvas, thumbAt(_position), opacity);
    }

    void paintAll(
      PaintingContext inner,
      Offset origin,
      Iterable<RenderBox> of,
    ) {
      for (final child in of) {
        inner.paintChild(
          child,
          (child.parentData! as BoxParentData).offset + origin,
        );
      }
    }

    paintAll(context, offset, children.take(2));
    if (children.length <= 2) return;

    final thumb = thumbAt(_position).shift(-offset);
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(bounds),
      Path()..addRRect(thumb),
    );
    context
      ..pushClipPath(
        needsCompositing,
        offset,
        bounds,
        outside,
        (inner, origin) => paintAll(inner, origin, children.sublist(2, 4)),
      )
      ..pushClipRRect(
        needsCompositing,
        offset,
        bounds,
        thumb,
        (inner, origin) => paintAll(inner, origin, children.sublist(4)),
      );
  }
}
