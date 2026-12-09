import 'dart:ui' show Brightness;

import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:flutter/painting.dart';

/// Light, the material of people and running things: they emit colour
/// instead of casting a neutral drop shadow. A radial highlight from white to
/// the colour of the light ([AppShadows.lightFill]) under a 2 px white ring
/// and a glow of that colour ([AppShadows.light]).
///
/// A circle (a member orb) when `borderRadius` is null, else a rounded box
/// (the iris tile). The lights and the glow stay bright at night; only the
/// ring dims ([AppShadows.lightNight]). There is no blur and no filter: its
/// cost is two shadows and a gradient.
abstract final class LightDecoration {
  static BoxDecoration of(
    Color color, {
    required Brightness brightness,
    BorderRadiusGeometry? borderRadius,
  }) {
    return BoxDecoration(
      gradient: AppShadows.lightFill(color),
      shape: borderRadius == null ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: borderRadius,
      boxShadow: AppShadows.lightFor(color, brightness),
    );
  }
}
