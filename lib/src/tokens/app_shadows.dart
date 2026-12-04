import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Depth comes from coloured glow, not from a neutral drop shadow. Every list
/// is ordered bottom to top, as `BoxDecoration` paints it. The shadows are the
/// same in both themes until the night review (#79).
///
/// `BoxShadow` has no inset: the `*Inset` lists are the inner highlights a
/// material paints inside its shape, one logical pixel each, offset towards
/// the edge they light.
abstract final class AppShadows {
  /// `elevation.sheet`: ink at 18%, in both themes.
  static const List<BoxShadow> sheet = [
    BoxShadow(
      color: Color.fromRGBO(27, 18, 53, 0.18),
      offset: Offset(0, -8),
      blurRadius: 32,
    ),
  ];

  /// `elevation.clay`: the soft violet shadow of Clay, iris-deep at 10%.
  static const List<BoxShadow> clay = [
    BoxShadow(
      color: Color.fromRGBO(58, 29, 180, 0.10),
      offset: Offset(0, 10),
      blurRadius: 28,
    ),
  ];

  /// `elevation.glass`: the shadow of Glass, iris-deep at 16%.
  static const List<BoxShadow> glass = [
    BoxShadow(
      color: Color.fromRGBO(58, 29, 180, 0.16),
      offset: Offset(0, 14),
      blurRadius: 34,
    ),
  ];

  /// The inset layers of `elevation.glass`: a top highlight of white at 95%
  /// and a bottom edge of ink at 6%.
  static const List<BoxShadow> glassInset = [
    BoxShadow(color: Color.fromRGBO(255, 255, 255, 0.95), offset: Offset(0, 1)),
    BoxShadow(color: Color.fromRGBO(27, 18, 53, 0.06), offset: Offset(0, -1)),
  ];

  /// `elevation.glass-border`: the bright edge of Glass, white at 92%.
  static const BorderSide glassBorder = BorderSide(
    color: Color.fromRGBO(255, 255, 255, 0.92),
  );

  /// `elevation.nav-active`: the glow of the active nav pill and of an iris
  /// action, iris at 45%.
  static const List<BoxShadow> navActive = [
    BoxShadow(
      color: Color.fromRGBO(91, 54, 240, 0.45),
      offset: Offset(0, 8),
      blurRadius: 20,
    ),
  ];

  /// The inset layer of `elevation.nav-active`: a top highlight of white at
  /// 35%.
  static const List<BoxShadow> navActiveInset = [
    BoxShadow(color: Color.fromRGBO(255, 255, 255, 0.35), offset: Offset(0, 1)),
  ];

  /// Opacity of the glow of [light] over its colour.
  static const double lightGlowOpacity = 0.55;

  /// `elevation.light`: the glow of a member light or a running thing in
  /// [color] at 55%, under a 2 px white ring at 90%.
  static List<BoxShadow> light(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: lightGlowOpacity),
      offset: const Offset(0, 10),
      blurRadius: 30,
    ),
    const BoxShadow(color: Color.fromRGBO(255, 255, 255, 0.9), spreadRadius: 2),
  ];

  /// The highlight at the heart of [lightFill]: white.
  static const Color lightHighlight = Color(0xFFFFFFFF);

  /// Where the highlight of [lightFill] sits, as a share of the width and of
  /// the height from the top left corner (`32% 26%`).
  static const Offset lightHighlightAt = Offset(0.32, 0.26);

  /// Where the colour of the light takes over from the highlight, as a share
  /// of the radius of [lightFill].
  static const double lightCore = 0.52;

  /// `elevation.light-fill`: the radial highlight of the Light material,
  /// white at [lightHighlightAt] and [color] from [lightCore] to the farthest
  /// corner, as CSS `radial-gradient(circle at 32% 26%, ...)` draws it on a
  /// square. On a box that is not square the radius follows its shortest side.
  static RadialGradient lightFill(Color color) {
    final dx = 1 - lightHighlightAt.dx;
    final dy = 1 - lightHighlightAt.dy;
    return RadialGradient(
      center: Alignment(
        lightHighlightAt.dx * 2 - 1,
        lightHighlightAt.dy * 2 - 1,
      ),
      radius: math.sqrt(dx * dx + dy * dy),
      colors: [lightHighlight, color, color],
      stops: const [0, lightCore, 1],
    );
  }

  /// Every shadow token with a fixed colour by its JSON name, the inset
  /// layers under `<name>.inset`, checked by the parity test. `light` and
  /// `light-fill` take their colour and are checked through [light] and
  /// [lightFill].
  static const Map<String, List<BoxShadow>> values = {
    'sheet': sheet,
    'clay': clay,
    'glass': glass,
    'glass.inset': glassInset,
    'nav-active': navActive,
    'nav-active.inset': navActiveInset,
  };
}
