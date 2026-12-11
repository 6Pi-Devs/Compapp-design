/// Opacities of decoration that carries no meaning (`decor.*`).
abstract final class AppDecor {
  /// Glow ring of a room whose owner is home and edge of an occupied room, as
  /// a share of the mint or ember-ink color (`decor.room-edge`).
  static const double roomEdge = 0.35;

  /// Back wave of a liquid fill, behind the front one, as a share of the
  /// liquid's colour (`decor.liquid-back`).
  static const double liquidBack = 0.45;

  /// How far each mesh light of the Air ground leans towards the tint of the
  /// daypart, `AppColors.airTintMorning` and the others (`decor.air-tint`).
  static const double airTint = 0.3;

  /// Liquid of someone else's item on Clay, as a share of the holder's light
  /// (iris without a holder) over clay (`decor.liquid-tint`).
  static const double liquidTint = 0.24;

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

  /// Top of a box of an empty state illustration, as a share of clay
  /// (`decor.illustration-top`).
  static const double illustrationTop = 0.85;

  /// Front face of a box of an empty state illustration, as a share of clay
  /// (`decor.illustration-front`).
  static const double illustrationFront = 0.55;

  /// Side face of a box of an empty state illustration, as a share of
  /// iris-soft (`decor.illustration-side`).
  static const double illustrationSide = 0.7;

  /// Glow under an empty state illustration at its centre, as a share of
  /// iris-deep (`decor.illustration-shadow`). It is a radial gradient, never
  /// a blur.
  static const double illustrationShadow = 0.14;

  /// Fill of a skeleton block, as a share of clay (`decor.skeleton`). Under
  /// reduce motion the block stays at this fill.
  static const double skeleton = 0.5;

  /// The 1 px edge of a skeleton block, as a share of clay
  /// (`decor.skeleton-edge`).
  static const double skeletonEdge = 0.85;

  /// Glow under the Glasshouse at its centre, as a share of iris-deep
  /// (`decor.house-glow`). It is a radial gradient, never a blur.
  static const double houseGlow = 0.22;

  /// Top of the slab under the Glasshouse, as a share of clay
  /// (`decor.house-slab`).
  static const double houseSlab = 0.75;

  /// Floor of a room and of the hall of the Glasshouse, as a share of clay
  /// (`decor.house-floor`).
  static const double houseFloor = 0.86;

  /// Edge of every face and floor of the Glasshouse, as a share of the white
  /// of glass (`decor.house-edge`).
  static const double houseEdge = 0.95;

  /// Top of the gradient of a glass wall of the Glasshouse, as a share of
  /// clay (`decor.house-wall-top`).
  static const double houseWallTop = 0.95;

  /// Bottom of the gradient of a glass wall of the Glasshouse, as a share of
  /// air-lilac (`decor.house-wall-bottom`).
  static const double houseWallBottom = 0.55;

  /// Shade of the front face of a box of the Glasshouse: iris over the colour
  /// of its top, at this share (`decor.house-front`).
  static const double houseFront = 0.35;

  /// Shade of the side face of a box of the Glasshouse: iris over the colour
  /// of its top, at this share (`decor.house-side`).
  static const double houseSide = 0.18;

  /// Pane of an unlit window of a bedroom of the Glasshouse, as a share of
  /// ink (`decor.house-window`).
  static const double houseWindow = 0.16;

  /// Pane of a window of a common room of the Glasshouse, as a share of
  /// air-sky (`decor.house-sky`).
  static const double houseSky = 0.45;

  /// Pane of a window of a room of the Glasshouse that glows, as a share of
  /// the white of glass (`decor.house-window-lit`).
  static const double houseWindowLit = 0.7;

  /// Centre of the light pool of a member on the floor of the Glasshouse, as
  /// a share of their light (`decor.house-pool`). A radial gradient that
  /// fades out to its edge, never a blur.
  static const double housePool = 0.8;

  /// Lowest opacity of a light pool of the Glasshouse while it breathes
  /// (`decor.house-pool-breathe`). Under reduce motion it rests at full
  /// opacity.
  static const double housePoolBreathe = 0.55;

  /// Glow around an orb or a late beacon of the Glasshouse, as a share of its
  /// light (`decor.house-orb-glow`). A radial gradient, never a blur.
  static const double houseOrbGlow = 0.4;

  /// Fill of the floor of the selected room of the Glasshouse, inside its
  /// outline, as a share of iris (`decor.house-outline`).
  static const double houseOutline = 0.1;

  /// 1 px edge of a ribbon or a dot of the month grid: on-light over the
  /// light at this share, so the palest light (amber) keeps 3:1 against clay
  /// (`decor.ribbon-edge`).
  static const double ribbonEdge = 0.3;

  /// Every token by its JSON name, checked by the parity test.
  static const Map<String, double> values = {
    'room-edge': roomEdge,
    'liquid-back': liquidBack,
    'air-tint': airTint,
    'liquid-tint': liquidTint,
    'wire-face': wireFace,
    'wire-floor': wireFloor,
    'scan-band': scanBand,
    'house-shadow': houseShadow,
    'illustration-top': illustrationTop,
    'illustration-front': illustrationFront,
    'illustration-side': illustrationSide,
    'illustration-shadow': illustrationShadow,
    'skeleton': skeleton,
    'skeleton-edge': skeletonEdge,
    'house-glow': houseGlow,
    'house-slab': houseSlab,
    'house-floor': houseFloor,
    'house-edge': houseEdge,
    'house-wall-top': houseWallTop,
    'house-wall-bottom': houseWallBottom,
    'house-front': houseFront,
    'house-side': houseSide,
    'house-window': houseWindow,
    'house-sky': houseSky,
    'house-window-lit': houseWindowLit,
    'house-pool': housePool,
    'house-pool-breathe': housePoolBreathe,
    'house-orb-glow': houseOrbGlow,
    'house-outline': houseOutline,
    'ribbon-edge': ribbonEdge,
  };
}
