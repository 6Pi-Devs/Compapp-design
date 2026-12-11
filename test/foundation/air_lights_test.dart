import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/air_lights.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, colors) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    group('AirLights.of, $name', () {
      test('without a daypart are the mesh lights', () {
        expect(AirLights.of(colors, null).all, [
          colors.airPeach,
          colors.airLilac,
          colors.airSky,
          colors.airButter,
        ]);
      });

      for (final (daypart, tint) in [
        (AppDaypart.morning, colors.airTintMorning),
        (AppDaypart.day, colors.airTintDay),
        (AppDaypart.evening, colors.airTintEvening),
        (AppDaypart.night, colors.airTintNight),
      ]) {
        test('${daypart.name} leans each light towards its tint', () {
          final lights = AirLights.of(colors, daypart);
          final untinted = AirLights.of(colors, null);

          for (var i = 0; i < 4; i++) {
            expect(
              lights.all[i],
              Color.lerp(untinted.all[i], tint, AppDecor.airTint),
            );
          }
        });
      }

      test('each daypart gives other lights', () {
        final sets = {
          for (final daypart in [null, ...AppDaypart.values])
            AirLights.of(colors, daypart),
        };

        expect(sets, hasLength(AppDaypart.values.length + 1));
      });
    });
  }
}
