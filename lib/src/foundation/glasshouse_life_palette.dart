import 'package:compapp_design/src/models/member_view.dart';
import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of the animated layer of the Glasshouse, from the theme.
///
/// Members and the items they started shine in their light
/// (`AppColors.lightAt`), a late item in ember. A beacon is a clay disc with
/// a hairline track and an ink glyph; a room that glows lights its windows
/// in the white of glass at `decor.house-window-lit`. The floor of the
/// selected room is outlined in iris over iris at `decor.house-outline`.
@immutable
class GlasshouseLifePalette {
  const new({
    required this.lights,
    required this.ember,
    required this.onLight,
    required this.ring,
    required this.beacon,
    required this.track,
    required this.glyph,
    required this.window,
    required this.outline,
    required this.outlineFill,
  });

  factory of(ColorScheme scheme, AppColors colors) => GlasshouseLifePalette(
    lights: colors.lights,
    ember: colors.ember,
    onLight: colors.onLight,
    ring: AppShadows.lightRingFor(scheme.brightness),
    beacon: scheme.surface,
    track: scheme.outlineVariant,
    glyph: scheme.onSurface,
    window: colors.glass.withValues(alpha: AppDecor.houseWindowLit),
    outline: scheme.primary,
    outlineFill: scheme.primary.withValues(alpha: AppDecor.houseOutline),
  );

  final List<Color> lights;
  final Color ember;

  /// The initials on an orb.
  final Color onLight;

  /// The ring around an orb: white by day, dimmer at night.
  final Color ring;

  /// The disc, the track of the ring and the glyph of a beacon.
  final Color beacon;
  final Color track;
  final Color glyph;

  /// A lit window pane.
  final Color window;

  /// The outline of the floor of the selected room, and the fill inside it.
  final Color outline;
  final Color outlineFill;

  /// The light of [member], wrapping after the last light.
  Color lightOf(MemberView member) => lights[member.joinOrder % lights.length];

  @override
  bool operator ==(Object other) =>
      other is GlasshouseLifePalette &&
      listEquals(other.lights, lights) &&
      other.ember == ember &&
      other.onLight == onLight &&
      other.ring == ring &&
      other.beacon == beacon &&
      other.track == track &&
      other.glyph == glyph &&
      other.window == window &&
      other.outline == outline &&
      other.outlineFill == outlineFill;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(lights),
    ember,
    onLight,
    ring,
    beacon,
    track,
    glyph,
    window,
    outline,
    outlineFill,
  );
}
