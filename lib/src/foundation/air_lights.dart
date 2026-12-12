import 'package:compapp_design/src/models/app_daypart.dart';
import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The four mesh lights of the Air ground, peach, lilac, sky and butter, in
/// the order they are painted.
@immutable
class AirLights {
  const new({
    required this.peach,
    required this.lilac,
    required this.sky,
    required this.butter,
  });

  /// The lights of [colors], each leaning towards the tint of [daypart] by
  /// `AppDecor.airTint`. A null [daypart] keeps them untinted.
  factory of(AppColors colors, AppDaypart? daypart) {
    final tint = switch (daypart) {
      null => null,
      AppDaypart.morning => colors.airTintMorning,
      AppDaypart.day => colors.airTintDay,
      AppDaypart.evening => colors.airTintEvening,
      AppDaypart.night => colors.airTintNight,
    };
    Color lean(Color light) =>
        tint == null ? light : Color.lerp(light, tint, AppDecor.airTint)!;
    return AirLights(
      peach: lean(colors.airPeach),
      lilac: lean(colors.airLilac),
      sky: lean(colors.airSky),
      butter: lean(colors.airButter),
    );
  }

  final Color peach;
  final Color lilac;
  final Color sky;
  final Color butter;

  List<Color> get all => [peach, lilac, sky, butter];

  @override
  bool operator ==(Object other) =>
      other is AirLights &&
      other.peach == peach &&
      other.lilac == lilac &&
      other.sky == sky &&
      other.butter == butter;

  @override
  int get hashCode => Object.hash(peach, lilac, sky, butter);
}
