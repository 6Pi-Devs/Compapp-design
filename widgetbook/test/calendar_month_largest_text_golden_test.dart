import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:compapp_design_widgetbook/src/catalog/catalog.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:flutter/widgets.dart';

import 'helpers/use_case_harness.dart';

/// The largest accessibility text size, past the 2.0 of the catalog goldens:
/// the two-digit days of a month no longer fit their columns there.
const _largestTextScale = 3.1;

void main() {
  // Today, the lens and the turn markers, so the golden shows the numbers
  // against every disc.
  final month = collectFixedUseCases(
    buildCatalog(),
  )['Organisms/CalendarMonth/month-turns-selected']!;

  unawaited(
    goldenTest(
      'the month at the largest text',
      fileName: 'Organisms/CalendarMonth/largest-text',
      builder: () => GoldenTestGroup(
        columns: 2,
        scenarioConstraints: const BoxConstraints(
          maxWidth: goldenScenarioWidth,
        ),
        children: [
          for (final theme in themeVariants)
            GoldenTestScenario.withTextScaleFactor(
              name: '${theme.name} ${_largestTextScale}x',
              textScaler: const TextScaler.linear(_largestTextScale),
              child: themedUseCase(month, theme.data),
            ),
        ],
      ),
    ),
  );
}
