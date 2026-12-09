import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Reads the decoration in a themed context under [highContrast].
Future<BoxDecoration> _decoration(
  WidgetTester tester, {
  required bool sunken,
  bool? highContrast,
  ThemeData? theme,
}) async {
  late BoxDecoration decoration;
  await tester.pumpWidget(
    AppAccessibilityScope(
      highContrast: highContrast,
      child: MaterialApp(
        theme: theme ?? CompappTheme.light,
        home: Builder(
          builder: (context) {
            decoration = ClayDecoration.of(
              context,
              borderRadius: BorderRadius.circular(AppRadius.row),
              sunken: sunken,
            );
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return decoration;
}

void main() {
  for (final (name, theme) in [
    ('light', CompappTheme.light),
    ('dark', CompappTheme.dark),
  ]) {
    final scheme = theme.colorScheme;

    testWidgets('raised clay takes its values from the tokens, $name', (
      tester,
    ) async {
      final decoration = await _decoration(tester, sunken: false, theme: theme);

      expect(
        decoration,
        BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.row),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: AppShadows.clayFor(theme.brightness),
        ),
      );
    });

    testWidgets('sunken clay is a plain well, $name', (tester) async {
      final decoration = await _decoration(tester, sunken: true, theme: theme);

      expect(
        decoration,
        BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppRadius.row),
        ),
      );
    });

    for (final sunken in [false, true]) {
      testWidgets('high contrast edges ${sunken ? 'sunken' : 'raised'} clay in '
          'ink-muted, $name', (tester) async {
        final decoration = await _decoration(
          tester,
          sunken: sunken,
          highContrast: true,
          theme: theme,
        );

        expect(decoration.border, Border.all(color: scheme.outline));
      });
    }
  }
}
