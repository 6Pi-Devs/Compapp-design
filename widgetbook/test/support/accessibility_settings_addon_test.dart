import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog_app.dart';
import 'package:compapp_design_widgetbook/src/support/accessibility_settings_addon.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

const _useCase = 'atoms/appbutton/primary-lg-default';

Future<AppAccessibilityScope> _open(
  WidgetTester tester,
  Map<String, String> settings,
) async {
  final route = Uri(
    path: '/',
    queryParameters: {
      'path': _useCase,
      'preview': '',
      if (settings.isNotEmpty)
        AccessibilitySettingsAddon().groupName: FieldCodec.encodeQueryGroup(
          settings,
        ),
    },
  ).toString();
  await tester.pumpWidget(
    CatalogApp(key: ValueKey(route), initialRoute: route),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return tester.widget<AppAccessibilityScope>(
    find.byType(AppAccessibilityScope),
  );
}

void main() {
  testWidgets('forces nothing by default', (tester) async {
    final scope = await _open(tester, {});

    expect(scope.reduceMotion, isNull);
    expect(scope.reduceTransparency, isNull);
    expect(scope.highContrast, isNull);
  });

  for (final field in [
    AccessibilitySettingsAddon.reduceMotionField,
    AccessibilitySettingsAddon.reduceTransparencyField,
    AccessibilitySettingsAddon.highContrastField,
  ]) {
    testWidgets('turns $field on from the URL', (tester) async {
      final scope = await _open(tester, {field: 'true'});

      expect(
        {
          AccessibilitySettingsAddon.reduceMotionField: scope.reduceMotion,
          AccessibilitySettingsAddon.reduceTransparencyField:
              scope.reduceTransparency,
          AccessibilitySettingsAddon.highContrastField: scope.highContrast,
        },
        {
          for (final other in [
            AccessibilitySettingsAddon.reduceMotionField,
            AccessibilitySettingsAddon.reduceTransparencyField,
            AccessibilitySettingsAddon.highContrastField,
          ])
            other: other == field ? true : null,
        },
      );
    });
  }
}
