import 'package:compapp_design/src/theme/control_themes.dart';
import 'package:compapp_design/src/theme/surface_themes.dart';
import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_palette.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 themes built from the Glasshouse tokens.
///
/// Both themes use an explicit [ColorScheme] (no seed), the [AppColors]
/// extension and the Compapp type scale, plus the component themes of the
/// controls (see `ControlThemes`) and of the Material surfaces the app shows
/// without a design-system wrapper (see `SurfaceThemes`).
///
/// The scaffold is Air ([AppColors.air]). `colorScheme.surface` is Clay, the
/// opaque surface people read on, and the surface containers are clay-sunken.
abstract final class CompappTheme {
  static final ThemeData light = _build(
    brightness: Brightness.light,
    palette: AppPalette.light,
    colors: AppColors.light,
  );

  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    palette: AppPalette.dark,
    colors: AppColors.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
    required AppColors colors,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      // Token-mapped slots.
      surface: palette.clay,
      surfaceContainerLowest: palette.clay,
      surfaceContainer: palette.claySunken,
      surfaceContainerHigh: palette.claySunken,
      onSurface: palette.ink,
      onSurfaceVariant: palette.inkMuted,
      outline: palette.inkMuted,
      outlineVariant: palette.line,
      primary: palette.iris,
      onPrimary: palette.onIris,
      primaryContainer: palette.irisSoft,
      secondary: colors.mintInk,
      secondaryContainer: colors.mintSoft,
      tertiary: colors.emberInk,
      tertiaryContainer: colors.emberSoft,
      error: palette.danger,
      errorContainer: palette.dangerSoft,
      // Filler slots, see the slot table in AGENTS.md.
      onPrimaryContainer: palette.ink,
      onSecondary: palette.onIris,
      onSecondaryContainer: palette.ink,
      onTertiary: palette.onIris,
      onTertiaryContainer: palette.ink,
      onError: palette.onIris,
      onErrorContainer: palette.ink,
      surfaceDim: palette.claySunken,
      surfaceBright: palette.clay,
      surfaceContainerLow: palette.clay,
      surfaceContainerHighest: palette.claySunken,
      inverseSurface: palette.ink,
      onInverseSurface: colors.air,
      inversePrimary: palette.irisSoft,
      surfaceTint: Colors.transparent,
    );

    final textTheme = AppTypography.textTheme.apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.bodyFamily,
      package: AppTypography.package,
      brightness: brightness,
      // Material's default is compact on desktop and the web, which would draw
      // every control 8 px shorter than its token height there.
      visualDensity: VisualDensity.standard,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.air,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: palette.ink),
      filledButtonTheme: ControlThemes.filledButton(colorScheme, textTheme),
      outlinedButtonTheme: ControlThemes.outlinedButton(colorScheme, textTheme),
      textButtonTheme: ControlThemes.textButton(colorScheme, textTheme),
      segmentedButtonTheme: ControlThemes.segmentedButton(colorScheme),
      floatingActionButtonTheme: ControlThemes.floatingActionButton(
        colorScheme,
      ),
      chipTheme: ControlThemes.chip(colorScheme, textTheme),
      switchTheme: ControlThemes.switchTheme(colorScheme),
      inputDecorationTheme: ControlThemes.inputDecoration(
        colorScheme,
        textTheme,
      ),
      textSelectionTheme: ControlThemes.textSelection(colorScheme),
      progressIndicatorTheme: ControlThemes.progressIndicator(colorScheme),
      appBarTheme: SurfaceThemes.appBar(colorScheme, colors, textTheme),
      navigationBarTheme: SurfaceThemes.navigationBar(colorScheme),
      dialogTheme: SurfaceThemes.dialog(colorScheme, textTheme),
      bottomSheetTheme: SurfaceThemes.bottomSheet(colorScheme),
      snackBarTheme: SurfaceThemes.snackBar(colorScheme, textTheme),
      cardTheme: SurfaceThemes.card(colorScheme),
      popupMenuTheme: SurfaceThemes.popupMenu(colorScheme, textTheme),
      datePickerTheme: SurfaceThemes.datePicker(colorScheme),
      timePickerTheme: SurfaceThemes.timePicker(colorScheme),
      tooltipTheme: SurfaceThemes.tooltip(colorScheme, textTheme),
      dividerTheme: SurfaceThemes.divider(colorScheme),
      extensions: [colors],
    );
  }
}
