import 'package:flutter/widgets.dart';

/// What `AppAccessibilityScope` hands down to `AccessibilityPreferences`: the
/// values the app supplies (null where it supplies none) and the platform's
/// Reduce Motion, which `MediaQuery` does not carry.
class AccessibilityOverrides extends InheritedWidget {
  const new({
    required this.reduceMotion,
    required this.reduceTransparency,
    required this.highContrast,
    required this.platformReduceMotion,
    required super.child,
    super.key,
  });

  final bool? reduceMotion;
  final bool? reduceTransparency;
  final bool? highContrast;

  /// `AccessibilityFeatures.reduceMotion` of the platform dispatcher, kept up
  /// to date by the scope (iOS Reduce Motion; always false on Android).
  final bool platformReduceMotion;

  /// The nearest overrides, or null outside any scope. Registers [context]
  /// as a dependent, so it rebuilds when any value changes.
  static AccessibilityOverrides? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccessibilityOverrides>();

  @override
  bool updateShouldNotify(AccessibilityOverrides oldWidget) =>
      reduceMotion != oldWidget.reduceMotion ||
      reduceTransparency != oldWidget.reduceTransparency ||
      highContrast != oldWidget.highContrast ||
      platformReduceMotion != oldWidget.platformReduceMotion;
}
