import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/light_decoration.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final light = AppColors.light.lights.first;

  test('an orb is a lit circle with the glow and the ring of its light', () {
    expect(
      LightDecoration.of(light),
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
      LightDecoration.of(light, borderRadius: radius),
      BoxDecoration(
        gradient: AppShadows.lightFill(light),
        borderRadius: radius,
        boxShadow: AppShadows.light(light),
      ),
    );
  });

  test('the highlight sits up and left, as on the canvas', () {
    final fill = AppShadows.lightFill(light);

    expect(fill.center, const Alignment(-0.36, -0.48));
    expect(fill.colors, [AppShadows.lightHighlight, light, light]);
    expect(fill.stops, [0, 0.52, 1]);
  });
}
