/// Opacities of decoration that carries no meaning (`decor.*`).
abstract final class AppDecor {
  /// Glow ring of a room whose owner is home and edge of an occupied room, as
  /// a share of the mint or ember-ink color (`decor.room-edge`).
  static const double roomEdge = 0.35;

  /// Back wave of a liquid fill, behind the front one, as a share of the
  /// liquid's colour (`decor.liquid-back`).
  static const double liquidBack = 0.45;

  /// Fill of a face of the house loader, as a share of clay
  /// (`decor.wire-face`).
  static const double wireFace = 0.28;

  /// Fill of a floor of the house loader, as a share of clay
  /// (`decor.wire-floor`).
  static const double wireFloor = 0.4;

  /// Scan band of the house loader, as a share of iris (`decor.scan-band`).
  static const double scanBand = 0.16;

  /// Glow under the house loader, as a share of iris-deep
  /// (`decor.house-shadow`).
  static const double houseShadow = 0.1;

  /// Fill of a skeleton block, as a share of clay (`decor.skeleton`). Under
  /// reduce motion the block stays at this fill.
  static const double skeleton = 0.5;

  /// The 1 px edge of a skeleton block, as a share of clay
  /// (`decor.skeleton-edge`).
  static const double skeletonEdge = 0.85;

  /// Every token by its JSON name, checked by the parity test.
  static const Map<String, double> values = {
    'room-edge': roomEdge,
    'liquid-back': liquidBack,
    'wire-face': wireFace,
    'wire-floor': wireFloor,
    'scan-band': scanBand,
    'house-shadow': houseShadow,
    'skeleton': skeleton,
    'skeleton-edge': skeletonEdge,
  };
}
