import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/catalog.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/use_case_harness.dart';

void main() {
  final useCases = collectFixedUseCases(buildCatalog());

  for (final MapEntry(key: path, value: useCase) in useCases.entries) {
    testWidgets('$path builds with each accessibility setting on', (
      tester,
    ) async {
      for (final setting in AccessibilitySetting.values) {
        await pumpUseCaseWith(tester, useCase, setting);

        final scope = tester.widget<AppAccessibilityScope>(
          find.byType(AppAccessibilityScope),
        );
        expect(
          (scope.reduceMotion, scope.reduceTransparency, scope.highContrast),
          switch (setting) {
            AccessibilitySetting.reduceMotion => (true, null, null),
            AccessibilitySetting.reduceTransparency => (null, true, null),
            AccessibilitySetting.highContrast => (null, null, true),
          },
          reason: setting.name,
        );
        expect(tester.takeException(), isNull, reason: setting.name);
      }
    });
  }
}
