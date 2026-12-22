import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_opacity.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Component themes of the Material surfaces the app shows without a
/// design-system wrapper: bars, dialogs, sheets, snackbars, cards, menus,
/// pickers and tooltips.
///
/// Like `ControlThemes`, they set colors, shapes, sizes and text styles only,
/// and keep the feedback and layout of the raw widgets. What people read sits
/// on Clay (`colorScheme.surfaceContainerLowest`); the app bar sits on Air,
/// like the page under it. Glass and the glow shadows are the business of the
/// components that float (the nav bar, sheets), not of these themes.
abstract final class SurfaceThemes {
  /// App bar: on Air like the page, ink content, the title in `title`.
  static AppBarThemeData appBar(
    ColorScheme scheme,
    AppColors colors,
    TextTheme text,
  ) {
    return AppBarThemeData(
      backgroundColor: colors.air,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.titleLarge!.copyWith(color: scheme.onSurface),
      iconTheme: IconThemeData(color: scheme.onSurface),
      actionsIconTheme: IconThemeData(color: scheme.onSurface),
    );
  }

  /// Navigation bar: Clay with a primary-soft pill under the selected icon,
  /// edged in primary so the selection never relies on color alone, as in
  /// `AppNavBar`. Labels use `nav-label`.
  static NavigationBarThemeData navigationBar(ColorScheme scheme) {
    Color ink(Set<WidgetState> states) => states.contains(WidgetState.selected)
        ? scheme.onSurface
        : scheme.onSurfaceVariant;

    return NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: StadiumBorder(
        side: BorderSide(color: scheme.primary, width: AppSizes.borderEmphasis),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: ink(states), size: AppSizes.glyphNav),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => AppTypography.navLabel.copyWith(color: ink(states)),
      ),
    );
  }

  /// Dialog: Clay, `radius.sheet` (36), the title in `title` and the message
  /// in `body`, as in `AppConfirmDialog`.
  static DialogThemeData dialog(ColorScheme scheme, TextTheme text) {
    return DialogThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
      ),
      titleTextStyle: text.titleLarge!.copyWith(color: scheme.onSurface),
      contentTextStyle: text.bodyMedium!.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  /// Bottom sheet: Clay with `radius.sheet` (36) top corners and the sheet
  /// handle of `SheetHeader`.
  static BottomSheetThemeData bottomSheet(ColorScheme scheme) {
    return BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      modalBackgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      dragHandleColor: scheme.outline,
      dragHandleSize: const Size(
        AppSizes.sheetHandleWidth,
        AppSizes.sheetHandleHeight,
      ),
    );
  }

  /// Snackbar: floating on the inverse surface, rounded by `radius.row` (26):
  /// a pill on one line, a row when the message wraps. A theme cannot paint
  /// Glass, so a raw `SnackBar` keeps this v1 bar; `AppSnackbar` is the Glass
  /// one.
  static SnackBarThemeData snackBar(ColorScheme scheme, TextTheme text) {
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: text.bodyMedium!.copyWith(
        color: scheme.onInverseSurface,
      ),
      actionTextColor: scheme.inversePrimary,
      disabledActionTextColor: scheme.onInverseSurface.withValues(
        alpha: AppOpacity.disabledInverseLabel,
      ),
      closeIconColor: scheme.onInverseSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.row)),
      ),
    );
  }

  /// Card: Clay with the hairline of `elevation.flat` and `radius.tile` (32).
  static CardThemeData card(ColorScheme scheme) {
    return CardThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.tile)),
        // The hairline of elevation.flat (AppSizes.hairline, 1 px).
        side: BorderSide(color: scheme.outlineVariant),
      ),
    );
  }

  /// Popup menu: Clay, `radius.row` (26), items in `body-lg`.
  static PopupMenuThemeData popupMenu(ColorScheme scheme, TextTheme text) {
    return PopupMenuThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.row)),
      ),
      textStyle: text.bodyLarge!.copyWith(color: scheme.onSurface),
    );
  }

  /// Date picker: a dialog, so Clay with `radius.sheet` (36).
  static DatePickerThemeData datePicker(ColorScheme scheme) {
    return DatePickerThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
      ),
    );
  }

  /// Time picker: a dialog, so Clay with `radius.sheet` (36).
  static TimePickerThemeData timePicker(ColorScheme scheme) {
    return TimePickerThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
      ),
    );
  }

  /// Tooltip: a pill of the inverse surface with `label-small` type, at least
  /// 32 tall, far enough below a 48 button to clear it.
  static TooltipThemeData tooltip(ColorScheme scheme, TextTheme text) {
    return TooltipThemeData(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.pill)),
      ),
      textStyle: text.labelSmall!.copyWith(color: scheme.onInverseSurface),
      constraints: const BoxConstraints(minHeight: AppSpacing.xl),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      verticalOffset: AppSpacing.xl,
    );
  }

  /// Divider: the decorative `line` hairline.
  static DividerThemeData divider(ColorScheme scheme) {
    return DividerThemeData(
      color: scheme.outlineVariant,
      thickness: AppSizes.hairline,
    );
  }
}
