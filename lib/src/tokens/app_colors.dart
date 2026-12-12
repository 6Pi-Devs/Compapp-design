import 'package:material_ui/material_ui.dart';

/// Colour tokens without a Material `ColorScheme` slot.
///
/// Read it with `context.appColors`. [dark] is the final night set: every text
/// pair on it reaches 4.5:1, held by `glasshouse_contrast_test.dart`.
class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.air,
    required this.airPeach,
    required this.airLilac,
    required this.airSky,
    required this.airButter,
    required this.airTintMorning,
    required this.airTintDay,
    required this.airTintEvening,
    required this.airTintNight,
    required this.glass,
    required this.irisDeep,
    required this.onIrisMuted,
    required this.ember,
    required this.emberInk,
    required this.emberSoft,
    required this.emberEdge,
    required this.mint,
    required this.mintInk,
    required this.mintSoft,
    required this.foilSky,
    required this.foilButter,
    required this.foilPlate,
    required this.foilSheen,
    required this.lights,
    required this.onLight,
  });

  static const light = AppColors(
    air: Color(0xFFF5F0FF),
    airPeach: Color(0xFFFFCFB0),
    airLilac: Color(0xFFCFC0FF),
    airSky: Color(0xFFB5DCFF),
    airButter: Color(0xFFFFE9A6),
    airTintMorning: Color(0xFFFFD9B8),
    airTintDay: Color(0xFFDCEBFF),
    airTintEvening: Color(0xFFFFC8D8),
    airTintNight: Color(0xFFD6CCFF),
    glass: Color(0x85FFFFFF),
    irisDeep: Color(0xFF3A1DB4),
    onIrisMuted: Color(0xFFE9E3FF),
    ember: Color(0xFFFF7A45),
    emberInk: Color(0xFF9C2F0A),
    emberSoft: Color(0xFFFFE1D2),
    emberEdge: Color(0xFFFFCDB3),
    mint: Color(0xFF2FD6A3),
    mintInk: Color(0xFF0A6149),
    mintSoft: Color(0xFFD2F7EA),
    foilSky: Color(0xFFCFE9FF),
    foilButter: Color(0xFFFFF3C4),
    foilPlate: Color(0xB3FFFFFF),
    foilSheen: Color(0xD9FFFFFF),
    lights: _lights,
    onLight: Color(0xFF1B1235),
  );

  static const dark = AppColors(
    air: Color(0xFF0E0920),
    airPeach: Color(0xFF3A1C2A),
    airLilac: Color(0xFF2A1D5E),
    airSky: Color(0xFF13284A),
    airButter: Color(0xFF332810),
    airTintMorning: Color(0xFF3D2418),
    airTintDay: Color(0xFF1A2C4A),
    airTintEvening: Color(0xFF3E1A36),
    airTintNight: Color(0xFF120C2E),
    glass: Color(0x1AFFFFFF),
    irisDeep: Color(0xFFC9BDFF),
    onIrisMuted: Color(0xFF2E1F70),
    ember: Color(0xFFFF7A45),
    emberInk: Color(0xFFFFAB87),
    emberSoft: Color(0xFF4A1E10),
    emberEdge: Color(0xFF77351D),
    mint: Color(0xFF2FD6A3),
    mintInk: Color(0xFF7BE8C6),
    mintSoft: Color(0xFF0E3B2F),
    foilSky: Color(0xFF163552),
    foilButter: Color(0xFF3B2F0C),
    foilPlate: Color(0xB31A1236),
    foilSheen: Color(0x1FFFFFFF),
    lights: _lights,
    onLight: Color(0xFF1B1235),
  );

  /// rose, azure, amber, teal. The same in both themes.
  static const List<Color> _lights = [
    Color(0xFFFF6B96),
    Color(0xFF5AA2FF),
    Color(0xFFFFB534),
    Color(0xFF2CCFBB),
  ];

  /// The ground of every screen, under the Air mesh: the
  /// `scaffoldBackgroundColor` of `CompappTheme`. At night it is night. Only
  /// ink and ink-muted text sit on it directly.
  final Color air;

  /// Mesh lights of the Air ground, drawn over [air]. Lilac is the worst
  /// backdrop for text.
  final Color airPeach;
  final Color airLilac;
  final Color airSky;
  final Color airButter;

  /// The tint of each part of the day: the mesh lights lean towards it by
  /// `AppDecor.airTint` when the app passes a daypart to `AppAirBackground`.
  final Color airTintMorning;
  final Color airTintDay;
  final Color airTintEvening;
  final Color airTintNight;

  /// Tint of the Glass material: white at 52%, at night white at 10%.
  final Color glass;

  /// Links and iris text on Glass, and the liquid fill.
  final Color irisDeep;

  /// Secondary text on `colorScheme.primary` (iris).
  final Color onIrisMuted;

  /// Running late or waiting, as a fill with [onLight] text. Always with a
  /// word or an icon.
  final Color ember;

  /// Ember text, ring and glyph: in use, late, waiting.
  final Color emberInk;

  /// Fill of something in use, such as an occupied room.
  final Color emberSoft;

  /// Edge of a waiting task bubble, over [emberSoft]. Decorative: the fill and
  /// the label carry the bubble.
  final Color emberEdge;

  /// Free or done, as a fill or a glow with [onLight] text. Always with a word
  /// or an icon.
  final Color mint;

  /// Mint text and glyph.
  final Color mintInk;
  final Color mintSoft;

  /// The two pale stops of the code card foil that have no other use: a sky
  /// between iris-soft and ember-soft, and a butter between ember-soft and
  /// mint-soft. Ink keeps 4.5:1 on every stop.
  final Color foilSky;
  final Color foilButter;

  /// The plate under the code on the foil: white at 70%, at night night-raise
  /// at 70%.
  final Color foilPlate;

  /// The heart of the sheen band that sweeps the foil: white at 85%, at night
  /// white at 12%.
  final Color foilSheen;

  /// Member lights in join order.
  final List<Color> lights;

  /// Initials on a member light, and text on [mint] or [ember]. These fills
  /// stay bright at night, so the text is ink in both themes.
  final Color onLight;

  /// JSON names of [lights], in the same order.
  static const List<String> lightNames = ['rose', 'azure', 'amber', 'teal'];

  /// Every colour but the lights by its JSON name, compared against the JSON
  /// by the parity test.
  Map<String, Color> get values => {
    'air': air,
    'air-peach': airPeach,
    'air-lilac': airLilac,
    'air-sky': airSky,
    'air-butter': airButter,
    'air-tint-morning': airTintMorning,
    'air-tint-day': airTintDay,
    'air-tint-evening': airTintEvening,
    'air-tint-night': airTintNight,
    'glass': glass,
    'iris-deep': irisDeep,
    'on-iris-muted': onIrisMuted,
    'ember': ember,
    'ember-ink': emberInk,
    'ember-soft': emberSoft,
    'ember-edge': emberEdge,
    'mint': mint,
    'mint-ink': mintInk,
    'mint-soft': mintSoft,
    'foil-sky': foilSky,
    'foil-butter': foilButter,
    'foil-plate': foilPlate,
    'foil-sheen': foilSheen,
    'on-light': onLight,
  };

  /// The light of the member at [joinOrder], wrapping around.
  Color lightAt(int joinOrder) => lights[joinOrder % lights.length];

  /// The `azure` light, which the visit ribbon of the calendar uses.
  Color get lightAzure => lights[lightNames.indexOf('azure')];

  /// The `amber` light, which the overnight ribbon uses.
  Color get lightAmber => lights[lightNames.indexOf('amber')];

  /// The `teal` light, which the ribbon of any other event uses.
  Color get lightTeal => lights[lightNames.indexOf('teal')];

  @override
  AppColors copyWith({
    Color? air,
    Color? airPeach,
    Color? airLilac,
    Color? airSky,
    Color? airButter,
    Color? airTintMorning,
    Color? airTintDay,
    Color? airTintEvening,
    Color? airTintNight,
    Color? glass,
    Color? irisDeep,
    Color? onIrisMuted,
    Color? ember,
    Color? emberInk,
    Color? emberSoft,
    Color? emberEdge,
    Color? mint,
    Color? mintInk,
    Color? mintSoft,
    Color? foilSky,
    Color? foilButter,
    Color? foilPlate,
    Color? foilSheen,
    List<Color>? lights,
    Color? onLight,
  }) {
    return AppColors(
      air: air ?? this.air,
      airPeach: airPeach ?? this.airPeach,
      airLilac: airLilac ?? this.airLilac,
      airSky: airSky ?? this.airSky,
      airButter: airButter ?? this.airButter,
      airTintMorning: airTintMorning ?? this.airTintMorning,
      airTintDay: airTintDay ?? this.airTintDay,
      airTintEvening: airTintEvening ?? this.airTintEvening,
      airTintNight: airTintNight ?? this.airTintNight,
      glass: glass ?? this.glass,
      irisDeep: irisDeep ?? this.irisDeep,
      onIrisMuted: onIrisMuted ?? this.onIrisMuted,
      ember: ember ?? this.ember,
      emberInk: emberInk ?? this.emberInk,
      emberSoft: emberSoft ?? this.emberSoft,
      emberEdge: emberEdge ?? this.emberEdge,
      mint: mint ?? this.mint,
      mintInk: mintInk ?? this.mintInk,
      mintSoft: mintSoft ?? this.mintSoft,
      foilSky: foilSky ?? this.foilSky,
      foilButter: foilButter ?? this.foilButter,
      foilPlate: foilPlate ?? this.foilPlate,
      foilSheen: foilSheen ?? this.foilSheen,
      lights: lights ?? this.lights,
      onLight: onLight ?? this.onLight,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      air: mix(air, other.air),
      airPeach: mix(airPeach, other.airPeach),
      airLilac: mix(airLilac, other.airLilac),
      airSky: mix(airSky, other.airSky),
      airButter: mix(airButter, other.airButter),
      airTintMorning: mix(airTintMorning, other.airTintMorning),
      airTintDay: mix(airTintDay, other.airTintDay),
      airTintEvening: mix(airTintEvening, other.airTintEvening),
      airTintNight: mix(airTintNight, other.airTintNight),
      glass: mix(glass, other.glass),
      irisDeep: mix(irisDeep, other.irisDeep),
      onIrisMuted: mix(onIrisMuted, other.onIrisMuted),
      ember: mix(ember, other.ember),
      emberInk: mix(emberInk, other.emberInk),
      emberSoft: mix(emberSoft, other.emberSoft),
      emberEdge: mix(emberEdge, other.emberEdge),
      mint: mix(mint, other.mint),
      mintInk: mix(mintInk, other.mintInk),
      mintSoft: mix(mintSoft, other.mintSoft),
      foilSky: mix(foilSky, other.foilSky),
      foilButter: mix(foilButter, other.foilButter),
      foilPlate: mix(foilPlate, other.foilPlate),
      foilSheen: mix(foilSheen, other.foilSheen),
      lights: [
        for (var i = 0; i < lights.length; i++) mix(lights[i], other.lights[i]),
      ],
      onLight: mix(onLight, other.onLight),
    );
  }
}
