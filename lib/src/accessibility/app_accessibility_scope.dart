import 'package:compapp_design/src/foundation/accessibility_overrides.dart';
import 'package:flutter/widgets.dart';

/// Supplies the accessibility settings components choose their fallbacks
/// from, for the subtree below it. Put one above the app's `MaterialApp`
/// (or in its `builder`).
///
/// Each value is the app's answer for that setting; null follows the system.
/// Flutter does not report iOS Reduce Transparency, and this package has no
/// platform code, so the app reads it through its own platform channel and
/// passes it as [reduceTransparency]. The scope also listens to the
/// platform's Reduce Motion (iOS), which `MediaQuery` does not carry, so a
/// change applies without a restart.
class AppAccessibilityScope extends StatefulWidget {
  const new({
    required this.child,
    this.reduceMotion,
    this.reduceTransparency,
    this.highContrast,
    super.key,
  });

  /// Null follows `MediaQuery.disableAnimations` (Android "Remove
  /// animations") or iOS Reduce Motion. True turns off idle motion and
  /// replaces movement by fades.
  final bool? reduceMotion;

  /// Null falls back to the high contrast setting. True makes translucent
  /// materials opaque.
  final bool? reduceTransparency;

  /// Null follows `MediaQuery.highContrast` (iOS Increase Contrast, Android
  /// 14+ contrast above standard).
  final bool? highContrast;

  final Widget child;

  @override
  State<AppAccessibilityScope> createState() => _AppAccessibilityScopeState();
}

class _AppAccessibilityScopeState extends State<AppAccessibilityScope>
    with WidgetsBindingObserver {
  late bool _platformReduceMotion = _readPlatformReduceMotion();

  static bool _readPlatformReduceMotion() => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .reduceMotion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAccessibilityFeatures() {
    final value = _readPlatformReduceMotion();
    if (value != _platformReduceMotion) {
      setState(() => _platformReduceMotion = value);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AccessibilityOverrides(
      reduceMotion: widget.reduceMotion,
      reduceTransparency: widget.reduceTransparency,
      highContrast: widget.highContrast,
      platformReduceMotion: _platformReduceMotion,
      child: widget.child,
    );
  }
}
