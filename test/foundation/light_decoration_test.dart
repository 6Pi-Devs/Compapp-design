import 'dart:ui' show Brightness;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/light_decoration.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final light = AppColors.light.lights.first;

  test('an orb is a lit circle with the glow and the ring of its light', () {
    expect(
      LightDecoration.of(light, brightness: Brightness.light),
      BoxDecoration(
        gradient: AppShadows.lightFill(light),
        shape: BoxShape.circle,
        boxShadow: AppShadows.light(light),
      ),
    );
  });

  test('a radius makes it a rounded box, such as the iris tile', () {
    final radius = BorderRadius.circular(AppRadius.tile);

    expect(
      LightDecoration.of(
        light,
        brightness: Brightness.light,
        borderRadius: radius,
      ),
      BoxDecoration(
        gradient: AppShadows.lightFill(light),
        borderRadius: radius,
        boxShadow: AppShadows.light(light),
      ),
    );
  });

  test('at night the ring dims and the glow and the fill stay', () {
    final decoration = LightDecoration.of(light, brightness: Brightness.dark);
    final shadows = decoration.boxShadow!;

    expect(decoration.gradient, AppShadows.lightFill(light));
    expect(shadows, AppShadows.lightNight(light));
    expect(shadows.first, AppShadows.light(light).first);
    expect(shadows.last.color, AppShadows.lightRingNight);
    expect(
      shadows.last.spreadRadius,
      AppShadows.light(light).last.spreadRadius,
    );
    expect(
      shadows.last.color.a,
      lessThan(AppShadows.light(light).last.color.a),
    );
  });

  test('the highlight sits up and left, as on the canvas', () {
    final fill = AppShadows.lightFill(light);

    expect(fill.center, const Alignment(-0.36, -0.48));
    expect(fill.colors, [AppShadows.lightHighlight, light, light]);
    expect(fill.stops, [0, 0.52, 1]);
  });
}
