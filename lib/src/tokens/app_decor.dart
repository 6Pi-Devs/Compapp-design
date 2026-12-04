/// Opacities of decoration that carries no meaning (`decor.*`).
abstract final class AppDecor {
  /// Glow ring of a room whose owner is home and edge of an occupied room, as
  /// a share of the mint or ember-ink color (`decor.room-edge`).
  static const double roomEdge = 0.35;

  /// Back wave of a liquid fill, behind the front one, as a share of the
  /// liquid's colour (`decor.liquid-back`).
  static const double liquidBack = 0.45;

  /// Every token by its JSON name, checked by the parity test.
  static const Map<String, double> values = {
    'room-edge': roomEdge,
    'liquid-back': liquidBack,
  };
}
