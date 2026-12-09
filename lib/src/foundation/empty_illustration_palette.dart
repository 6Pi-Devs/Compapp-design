import 'package:compapp_design/src/foundation/glasshouse_palette.dart';
import 'package:compapp_design/src/foundation/illustration_tone.dart';
import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of an empty state illustration, all derived from the theme,
/// so the night theme follows without colours of its own.
///
/// A box that is missing has a top of clay at `decor.illustration-top`, a
/// front face of clay at `decor.illustration-front` and a side face of
/// iris-soft at `decor.illustration-side`, outlined in iris, as on the Items
/// · empty artboard. Furniture takes the colours of the Glasshouse.
@immutable
class EmptyIllustrationPalette {
  const new({
    required this.stroke,
    required this.top,
    required this.front,
    required this.side,
    required this.glow,
    required this.tones,
    required this.house,
  });

  /// The palette of the theme of [scheme] and [colors].
  factory of(ColorScheme scheme, AppColors colors) {
    Color share(Color color, double share) =>
        color.withValues(alpha: color.a * share);
    return EmptyIllustrationPalette(
      stroke: scheme.primary,
      top: share(scheme.surface, AppDecor.illustrationTop),
      front: share(scheme.surface, AppDecor.illustrationFront),
      side: share(scheme.primaryContainer, AppDecor.illustrationSide),
      glow: share(colors.irisDeep, AppDecor.illustrationShadow),
      tones: {
        IllustrationTone.sky: colors.foilSky,
        IllustrationTone.peach: colors.emberSoft,
        IllustrationTone.mint: colors.mintSoft,
        IllustrationTone.butter: colors.foilButter,
        IllustrationTone.iris: scheme.primaryContainer,
      },
      house: GlasshousePalette.of(scheme, colors),
    );
  }

  /// The dashed outline of a box and the outline of a detail.
  final Color stroke;

  /// The faces of a box that is missing.
  final Color top;
  final Color front;
  final Color side;

  /// The glow under the scene, at its centre.
  final Color glow;

  /// The fill of each tone of detail.
  final Map<IllustrationTone, Color> tones;

  /// The colours of the furniture.
  final GlasshousePalette house;

  @override
  bool operator ==(Object other) =>
      other is EmptyIllustrationPalette &&
      other.stroke == stroke &&
      other.top == top &&
      other.front == front &&
      other.side == side &&
      other.glow == glow &&
      mapEquals(other.tones, tones) &&
      other.house == house;

  @override
  int get hashCode => Object.hash(
    stroke,
    top,
    front,
    side,
    glow,
    Object.hashAll(tones.entries.map((e) => Object.hash(e.key, e.value))),
    house,
  );
}
