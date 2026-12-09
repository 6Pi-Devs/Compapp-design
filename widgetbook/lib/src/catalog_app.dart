import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/catalog.dart';
import 'package:compapp_design_widgetbook/src/support/accessibility_settings_addon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

class CatalogApp extends StatelessWidget {
  const new({this.initialRoute = '/', super.key});

  /// The route Widgetbook opens at: `/` for the catalog, or one with `path`,
  /// `preview` and `knobs` query parameters to open a use case with knob
  /// values, as the tests do.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      initialRoute: initialRoute,
      directories: buildCatalog(),
      appBuilder: _materialUiAppBuilder,
      addons: [
        ThemeAddon<ThemeData>(
          themes: [
            WidgetbookTheme(name: 'Light', data: CompappTheme.light),
            WidgetbookTheme(name: 'Dark', data: CompappTheme.dark),
          ],
          themeBuilder: _themed,
        ),
        LocalizationAddon(
          locales: const [Locale('en'), Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
        ),
        TextScaleAddon(),
        AccessibilitySettingsAddon(),
        ViewportAddon([
          Viewports.none,
          IosViewports.iPhone13,
          AndroidViewports.samsungGalaxyS20,
        ]),
      ],
    );
  }
}

// Widgetbook's Material app builder and theme addon are built on the bundled
// Flutter Material, whose types are not the ones compapp_design uses.
Widget _materialUiAppBuilder(BuildContext context, Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Material(child: child),
  );
}

Widget _themed(BuildContext context, ThemeData theme, Widget child) {
  return Theme(
    data: theme,
    child: ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: DefaultTextStyle(style: theme.textTheme.bodyMedium!, child: child),
    ),
  );
}
