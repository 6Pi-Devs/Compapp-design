import 'dart:math' as math;
import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';

/// Depth comes from coloured glow, not from a neutral drop shadow. Every list
/// is ordered bottom to top, as `BoxDecoration` paints it. Sheet, clay, glass
/// and the glass edge have a night set (`*Night`, chosen by `*For`): white and
/// violet ink would glare or vanish on the night ground. The glow of
/// [navActive] and of [light] reads on both grounds and is the same; the
/// white ring of [light] has a night value, [lightRingNight].
///
/// `BoxShadow` has no inset: the `*Inset` lists are the inner highlights a
/// material paints inside its shape, one logical pixel each, offset towards
/// the edge they light.
abstract final class AppShadows {
  /// `elevation.sheet`: ink at 18%. At night [sheetNight].
  static const List<BoxShadow> sheet = [
    BoxShadow(
      color: Color.fromRGBO(27, 18, 53, 0.18),
      offset: Offset(0, -8),
      blurRadius: 32,
    ),
  ];

  /// `elevation.sheet` at night: night-black violet (#05030F) at 55%, so it
  /// darkens a ground that ink would lighten.
  static const List<BoxShadow> sheetNight = [
    BoxShadow(
      color: Color.fromRGBO(5, 3, 15, 0.55),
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

  /// `elevation.clay` at night: night-black violet (#05030F) at 40%.
  static const List<BoxShadow> clayNight = [
    BoxShadow(
      color: Color.fromRGBO(5, 3, 15, 0.40),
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

  /// `elevation.glass` at night: night-black violet (#05030F) at 50%.
  static const List<BoxShadow> glassNight = [
    BoxShadow(
      color: Color.fromRGBO(5, 3, 15, 0.50),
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

  /// The inset layers of `elevation.glass` at night: a top highlight of white
  /// at 14% and a bottom edge of night-black violet (#05030F) at 35%.
  static const List<BoxShadow> glassInsetNight = [
    BoxShadow(color: Color.fromRGBO(255, 255, 255, 0.14), offset: Offset(0, 1)),
    BoxShadow(color: Color.fromRGBO(5, 3, 15, 0.35), offset: Offset(0, -1)),
  ];

  /// `elevation.glass-border`: the bright edge of Glass, white at 92%.
  static const BorderSide glassBorder = BorderSide(
    color: Color.fromRGBO(255, 255, 255, 0.92),
  );

  /// `elevation.glass-border` at night: white at 22%, over a glass of white at
  /// 10%.
  static const BorderSide glassBorderNight = BorderSide(
    color: Color.fromRGBO(255, 255, 255, 0.22),
  );

  /// [sheet] or [sheetNight] for [brightness].
  static List<BoxShadow> sheetFor(Brightness brightness) =>
      brightness == Brightness.dark ? sheetNight : sheet;

  /// [clay] or [clayNight] for [brightness].
  static List<BoxShadow> clayFor(Brightness brightness) =>
      brightness == Brightness.dark ? clayNight : clay;

  /// [glass] or [glassNight] for [brightness].
  static List<BoxShadow> glassFor(Brightness brightness) =>
      brightness == Brightness.dark ? glassNight : glass;

  /// [glassInset] or [glassInsetNight] for [brightness].
  static List<BoxShadow> glassInsetFor(Brightness brightness) =>
      brightness == Brightness.dark ? glassInsetNight : glassInset;

  /// [glassBorder] or [glassBorderNight] for [brightness].
  static BorderSide glassBorderFor(Brightness brightness) =>
      brightness == Brightness.dark ? glassBorderNight : glassBorder;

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
  /// [color] at 55%, under a 2 px white ring at 90%. At night [lightNight].
  static List<BoxShadow> light(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: lightGlowOpacity),
      offset: const Offset(0, 10),
      blurRadius: 30,
    ),
    const BoxShadow(color: Color.fromRGBO(255, 255, 255, 0.9), spreadRadius: 2),
  ];

  /// The ring of Light at night: white at 40%, so it does not glare on the
  /// night ground. By day the ring is [lightHighlight] (the 2 px layer of
  /// [light] at 90%).
  static const Color lightRingNight = Color.fromRGBO(255, 255, 255, 0.4);

  /// `elevation.light` at night: the same glow under a ring of
  /// [lightRingNight].
  static List<BoxShadow> lightNight(Color color) => [
    light(color).first,
    const BoxShadow(color: lightRingNight, spreadRadius: 2),
  ];

  /// [light] or [lightNight] for [brightness].
  static List<BoxShadow> lightFor(Color color, Brightness brightness) =>
      brightness == Brightness.dark ? lightNight(color) : light(color);

  /// The ring around a member orb or a count badge: [lightHighlight] by day,
  /// [lightRingNight] at night.
  static Color lightRingFor(Brightness brightness) =>
      brightness == Brightness.dark ? lightRingNight : lightHighlight;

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

  /// The night set of the shadow tokens that have one, by the same names as
  /// [values], checked by the parity test against `$extensions.mode.dark`.
  static const Map<String, List<BoxShadow>> nightValues = {
    'sheet': sheetNight,
    'clay': clayNight,
    'glass': glassNight,
    'glass.inset': glassInsetNight,
  };
}
