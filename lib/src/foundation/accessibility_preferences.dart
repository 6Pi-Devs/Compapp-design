import 'package:compapp_design/src/foundation/accessibility_overrides.dart';
import 'package:flutter/widgets.dart';

/// The one place a component reads the three system settings that choose an
/// accessibility fallback: reduce motion, reduce transparency and high
/// contrast. Components never read them from `MediaQuery` or the platform
/// dispatcher themselves.
///
/// A value the app gives `AppAccessibilityScope` wins. Without one:
///
/// - reduce motion follows `MediaQuery.disableAnimations` (Android "Remove
///   animations") or the platform's `AccessibilityFeatures.reduceMotion` (iOS
///   Reduce Motion, which does not set `disableAnimations`);
/// - high contrast follows `MediaQuery.highContrast` (iOS Increase Contrast,
///   Android 14+ contrast above standard);
/// - reduce transparency, which Flutter does not report, falls back to high
///   contrast.
abstract final class AccessibilityPreferences {
  static bool reduceMotionOf(BuildContext context) {
    final overrides = AccessibilityOverrides.maybeOf(context);
    return overrides?.reduceMotion ??
        ((MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
            (overrides?.platformReduceMotion ??
                _platformReduceMotion(context)));
  }

  static bool highContrastOf(BuildContext context) =>
      AccessibilityOverrides.maybeOf(context)?.highContrast ??
      MediaQuery.maybeHighContrastOf(context) ??
      false;

  static bool reduceTransparencyOf(BuildContext context) =>
      AccessibilityOverrides.maybeOf(context)?.reduceTransparency ??
      highContrastOf(context);

  /// Outside a scope nothing listens for changes, so this is read on each
  /// build only: the app puts an `AppAccessibilityScope` at its root to make
  /// it live.
  static bool _platformReduceMotion(BuildContext context) =>
      View.maybeOf(context)
          ?.platformDispatcher
          .accessibilityFeatures
          .reduceMotion ??
      false;
}
