import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';

/// The three system settings components choose their accessibility fallback
/// from, as the catalog forces them.
typedef AccessibilitySettings = ({
  bool reduceMotion,
  bool reduceTransparency,
  bool highContrast,
});

/// Turns reduce motion, reduce transparency and high contrast on for every
/// use case, through [AppAccessibilityScope], so each fallback can be seen in
/// the catalog. A setting that is off is not forced: it follows the system,
/// so `FrozenMotion` still freezes a use case.
class AccessibilitySettingsAddon
    extends WidgetbookAddon<AccessibilitySettings> {
  new() : super(name: 'Accessibility settings');

  static const reduceMotionField = 'reduceMotion';
  static const reduceTransparencyField = 'reduceTransparency';
  static const highContrastField = 'highContrast';

  @override
  List<Field<bool>> get fields => [
    BooleanField(name: reduceMotionField, initialValue: false),
    BooleanField(name: reduceTransparencyField, initialValue: false),
    BooleanField(name: highContrastField, initialValue: false),
  ];

  @override
  AccessibilitySettings valueFromQueryGroup(Map<String, String> group) => (
    reduceMotion: valueOf<bool>(reduceMotionField, group) ?? false,
    reduceTransparency: valueOf<bool>(reduceTransparencyField, group) ?? false,
    highContrast: valueOf<bool>(highContrastField, group) ?? false,
  );

  @override
  Widget buildUseCase(
    BuildContext context,
    Widget child,
    AccessibilitySettings setting,
  ) {
    return AppAccessibilityScope(
      reduceMotion: setting.reduceMotion ? true : null,
      reduceTransparency: setting.reduceTransparency ? true : null,
      highContrast: setting.highContrast ? true : null,
      child: child,
    );
  }
}
