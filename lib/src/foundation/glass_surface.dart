import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/glass_group_registry.dart';
import 'package:compapp_design/src/foundation/glass_tier.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_materials.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:material_ui/material_ui.dart';

/// Glass, the material of what floats (the nav bar, callouts, the presence
/// switch, sheets), tier 1: the backdrop under [borderRadius] blurred by
/// `material.glass-blur` and saturated by `material.glass-saturation`, a tint
/// of `AppColors.glass` (white at 52%, 10% at night), the inner highlights of
/// [AppShadows.glassInset], the bright edge of [AppShadows.glassBorder] and,
/// outside the shape only, the shadow of [AppShadows.glass]; each has its
/// night set, chosen by the brightness of the theme.
///
/// It is the only widget that builds a `BackdropFilter`. Under an
/// `AppGlassGroup` it shares the backdrop of the group on tier 1 and counts
/// towards its budget of three surfaces (see [GlassGroupRegistry]), while it
/// is visible (a surface under a disabled `TickerMode`, such as a hidden tab,
/// is not counted); without a group it reads the backdrop on its own.
///
/// Tier 2, where the engine can run a shader as an image filter (Impeller):
/// once the lens program has loaded and the surface has been measured, the
/// backdrop filter is the `GlassLens` over [filter] built from the rect of this
/// surface, which adds a refraction along its edges to the same blur and
/// saturation. It is not grouped: each tier 2 surface reads its own backdrop.
/// Until then, and everywhere else, it is [filter].
///
/// With reduce transparency or high contrast it is Clay ([ClayDecoration]):
/// opaque, with a hairline and no blur, whichever tier the engine allows.
///
/// It clips [child] to its corners and is a transparent `Material`, so the
/// ink of a button inside shows on it. It adds no semantics.
class GlassSurface extends StatefulWidget {
  const new({required this.borderRadius, required this.child, super.key});

  final BorderRadiusGeometry borderRadius;

  final Widget child;

  /// The backdrop filter of Glass, the CSS `blur(22px) saturate(1.7)`: the
  /// blur first, then the saturation. One instance, so on tier 1 the surfaces
  /// of a group carry equal filters and Impeller can filter their backdrop
  /// once.
  static final ui.ImageFilter filter = ui.ImageFilter.compose(
    outer: ColorFilter.matrix(saturation(AppMaterials.glassSaturation)),
    inner: ui.ImageFilter.blur(
      sigmaX: AppMaterials.glassBlur,
      sigmaY: AppMaterials.glassBlur,
    ),
  );

  /// The colour matrix of the CSS `saturate(amount)` filter function, as the
  /// Filter Effects spec defines it for `feColorMatrix type="saturate"`.
  static List<double> saturation(double amount) {
    const r = _lumaRed;
    const g = _lumaGreen;
    const b = _lumaBlue;
    final s = amount;
    return [
      r + (1 - r) * s, g - g * s, b - b * s, 0, 0, //
      r - r * s, g + (1 - g) * s, b - b * s, 0, 0, //
      r - r * s, g - g * s, b + (1 - b) * s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  /// The luma weights of `feColorMatrix type="saturate"`.
  static const double _lumaRed = 0.213;
  static const double _lumaGreen = 0.715;
  static const double _lumaBlue = 0.072;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface> {
  GlassGroupRegistry? _group;
  bool _visible = true;
  bool _counted = false;

  // A surface counts towards its group only while the person can see it: a
  // tab that an indexed stack keeps mounted turns its TickerMode off.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final group = GlassGroupScope.maybeOf(context);
    final visible = TickerMode.valuesOf(context).enabled;
    if (group != _group) {
      _leaveGroup();
      _group = group;
      _visible = visible;
      _joinGroup();
    } else if (visible != _visible) {
      _visible = visible;
      if (visible) {
        assert(
          _showInGroup(),
          'a group holds at most ${GlassGroupRegistry.maxSurfaces} glass '
          'surfaces',
        );
      } else {
        _leaveGroup();
      }
    }
  }

  // A surface leaves its group as soon as it leaves the tree, before the
  // build that replaces it mounts the new one, so a rebuild that swaps the
  // subtree (an accessibility setting, a moved key) never counts both.
  @override
  void deactivate() {
    _leaveGroup();
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _joinGroup();
  }

  void _joinGroup() {
    if (!_visible || _counted) return;
    assert(
      _addToGroup(),
      'a group holds at most ${GlassGroupRegistry.maxSurfaces} glass surfaces',
    );
  }

  void _leaveGroup() {
    assert(_removeFromGroup(), 'a glass surface leaves its group');
  }

  bool _addToGroup() {
    final group = _group;
    if (group == null) return true;
    _counted = true;
    return group.debugAdd(this);
  }

  bool _showInGroup() {
    final group = _group;
    if (group == null) return true;
    _counted = true;
    return group.debugShow(this);
  }

  bool _removeFromGroup() {
    _counted = false;
    return _group?.debugRemove(this) ?? true;
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = widget.borderRadius.resolve(
      Directionality.maybeOf(context),
    );
    final content = Material(
      type: MaterialType.transparency,
      child: widget.child,
    );

    if (AccessibilityPreferences.reduceTransparencyOf(context) ||
        AccessibilityPreferences.highContrastOf(context)) {
      return DecoratedBox(
        decoration: ClayDecoration.of(context, borderRadius: borderRadius),
        child: ClipRRect(borderRadius: borderRadius, child: content),
      );
    }

    // The shadow lies outside the shape, so painting it on top changes no
    // pixel of the glass and keeps it out of the backdrop the glass blurs.
    final brightness = Theme.of(context).brightness;
    return CustomPaint(
      foregroundPainter: _GlassShadowPainter(
        borderRadius: borderRadius,
        shadows: AppShadows.glassFor(brightness),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: GlassTierBuilder(
          tier1: GlassSurface.filter,
          builder: (context, filter, grouped, child) => grouped
              ? BackdropFilter.grouped(filter: filter, child: child)
              : BackdropFilter(filter: filter, child: child),
          child: CustomPaint(
            painter: _GlassFillPainter(
              borderRadius: borderRadius,
              tint: context.appColors.glass,
              highlights: AppShadows.glassInsetFor(brightness),
              edge: AppShadows.glassBorderFor(brightness),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// The shadow of Glass, painted outside the shape only, as a CSS
/// `box-shadow` is: under the translucent tint it would darken the glass.
class _GlassShadowPainter extends CustomPainter {
  const new({required this.borderRadius, required this.shadows});

  final BorderRadius borderRadius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = borderRadius.toRRect(Offset.zero & size);
    var reach = 0.0;
    for (final shadow in shadows) {
      reach = math.max(
        reach,
        shadow.offset.distance + shadow.spreadRadius + shadow.blurRadius * 2,
      );
    }
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(shape.outerRect.inflate(reach))
          ..addRRect(shape),
      );
    for (final shadow in shadows) {
      canvas.drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassShadowPainter oldDelegate) =>
      borderRadius != oldDelegate.borderRadius ||
      shadows != oldDelegate.shadows;
}

/// The tint of Glass, then its inner highlights inside the edge, then the
/// edge.
class _GlassFillPainter extends CustomPainter {
  const new({
    required this.borderRadius,
    required this.tint,
    required this.highlights,
    required this.edge,
  });

  final BorderRadius borderRadius;
  final Color tint;
  final List<BoxShadow> highlights;
  final BorderSide edge;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = borderRadius.toRRect(Offset.zero & size);
    canvas.drawRRect(shape, Paint()..color = tint);

    final inside = shape.deflate(edge.width);
    canvas
      ..save()
      ..clipRRect(inside);
    for (final highlight in highlights) {
      // An inset shadow lights the band of the shape that its copy, moved by
      // the offset, leaves uncovered.
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(inside.outerRect.inflate(highlight.offset.distance))
          ..addRRect(inside.shift(highlight.offset)),
        highlight.toPaint(),
      );
    }
    canvas
      ..restore()
      ..drawRRect(shape.deflate(edge.width / 2), edge.toPaint());
  }

  @override
  bool shouldRepaint(_GlassFillPainter oldDelegate) =>
      borderRadius != oldDelegate.borderRadius ||
      tint != oldDelegate.tint ||
      highlights != oldDelegate.highlights ||
      edge != oldDelegate.edge;
}
