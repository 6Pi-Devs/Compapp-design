import 'package:flutter/painting.dart';

/// Glasshouse shapes: everything tappable is a [pill] or a circle ([orb]),
/// containers step [row], [tile] and [sheet].
abstract final class AppRadius {
  /// Full (`radius.pill`): larger than any shape, so the corners meet in a
  /// stadium, half the shorter side. Buttons, chips, switches, the nav pill,
  /// ribbons and badges.
  static const double pill = 9999;

  /// A reading row or a field (`radius.row`).
  static const double row = 26;

  /// A tile or a card (`radius.tile`).
  static const double tile = 32;

  /// A sheet or a dialog (`radius.sheet`).
  static const double sheet = 36;

  /// A type tile of a tap-first picker (`radius.type-tile`), between the
  /// [row] and [tile] steps, as on the Items · empty artboard.
  static const double typeTile = 28;

  /// A selectable tile of a multi-choice picker (`radius.selectable-tile`),
  /// just under the [row] step.
  static const double selectableTile = 24;

  /// Fraction of the side used as the corner radius of an orb: a circle.
  static const double orbFraction = 0.5;

  /// Fraction of the pebble size used as its corner radius.
  static const double pebbleFraction = 0.3;

  /// Every token by its JSON name, checked by the parity test.
  static const Map<String, double> values = {
    'pill': pill,
    'row': row,
    'tile': tile,
    'sheet': sheet,
    'type-tile': typeTile,
    'selectable-tile': selectableTile,
    'orb': orbFraction,
    'pebble': pebbleFraction,
  };

  /// A circle of [size]: a member orb or a glyph tile.
  static BorderRadius orb(double size) =>
      BorderRadius.circular(size * orbFraction);

  static BorderRadius pebble(double size) =>
      BorderRadius.circular(size * pebbleFraction);
}
