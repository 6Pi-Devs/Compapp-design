import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppColors', () {
    test('copyWith replaces only the given fields', () {
      final copy = AppColors.light.copyWith(
        emberInk: Colors.red,
        glass: Colors.blue,
      );

      expect(copy.emberInk, Colors.red);
      expect(copy.glass, Colors.blue);
      expect(copy.emberSoft, AppColors.light.emberSoft);
      expect(copy.mint, AppColors.light.mint);
      expect(copy.lights, AppColors.light.lights);
      expect(copy.onLight, AppColors.light.onLight);
    });

    test('copyWith without arguments keeps every value', () {
      final copy = AppColors.light.copyWith();

      expect(copy.values, AppColors.light.values);
      expect(copy.lights, AppColors.light.lights);
    });

    test('copyWith replaces every field', () {
      const red = Color(0xFFFF0000);
      final copy = AppColors.light.copyWith(
        air: red,
        airPeach: red,
        airLilac: red,
        airSky: red,
        airButter: red,
        airTintMorning: red,
        airTintDay: red,
        airTintEvening: red,
        airTintNight: red,
        glass: red,
        irisDeep: red,
        onIrisMuted: red,
        ember: red,
        emberInk: red,
        emberSoft: red,
        emberEdge: red,
        mint: red,
        mintInk: red,
        mintSoft: red,
        foilSky: red,
        foilButter: red,
        foilPlate: red,
        foilSheen: red,
        lights: const [red],
        onLight: red,
      );

      expect(copy.values.values, everyElement(red));
      expect(copy.lights, [red]);
    });

    test('lerp hits both ends and blends every colour in between', () {
      const light = AppColors.light;
      const dark = AppColors.dark;

      expect(light.lerp(dark, 0).values, light.values);
      expect(light.lerp(dark, 1).values, dark.values);
      final half = light.lerp(dark, 0.5);
      for (final name in light.values.keys) {
        expect(
          half.values[name],
          Color.lerp(light.values[name], dark.values[name], 0.5),
          reason: name,
        );
      }
      expect(half.lights, hasLength(4));
    });

    test('lerp ignores other theme extensions', () {
      expect(AppColors.light.lerp(null, 0.5), AppColors.light);
    });

    test('lightAt wraps around the lights', () {
      const colors = AppColors.light;

      expect(colors.lightAt(0), colors.lights.first);
      expect(colors.lightAt(3), colors.lights.last);
      expect(colors.lightAt(4), colors.lights.first);
      expect(colors.lightAt(13), colors.lights[1]);
    });
  });

  test('the named light accessors are the azure, amber and teal lights', () {
    for (final colors in [AppColors.light, AppColors.dark]) {
      expect(colors.lightAzure, colors.lights[1]);
      expect(colors.lightAmber, colors.lights[2]);
      expect(colors.lightTeal, colors.lights[3]);
      expect(AppColors.lightNames[1], 'azure');
      expect(AppColors.lightNames[2], 'amber');
      expect(AppColors.lightNames[3], 'teal');
    }
  });
}
