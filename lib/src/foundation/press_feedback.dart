import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/spring_motion.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/widgets.dart';

/// The press feedback of every control, written once: while a pointer is down
/// on [child] it scales to `AppMotion.pressScale` and, on release, springs
/// back with `AppMotion.pressSpring`, through [SpringMotion.animateTo].
///
/// With reduce motion it does not scale: its opacity dips to
/// `AppMotion.pressReducedOpacity` over the reduced fade of the spring
/// (100 ms) and comes back the same way.
///
/// A press on a [PressFeedback] inside another one belongs to the inner one:
/// while it is [enabled], the outer one stays at rest.
///
/// It follows the pointer only, so keyboard activation, focus and semantics
/// stay those of [child], and a static build (a story, a golden) is always at
/// rest. While not [enabled] it ignores the pointer and stays at rest.
class PressFeedback extends StatefulWidget {
  const new({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  State<PressFeedback> createState() => _PressFeedbackState();
}

class _PressFeedbackState extends State<PressFeedback>
    with SingleTickerProviderStateMixin {
  /// 0 at rest, 1 pressed. Unbounded, so the spring back overshoots past
  /// rest.
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
  );
  double _target = 0;

  /// The last pointer a [PressFeedback] below this one took for itself.
  int? _takenPointer;

  @override
  void didUpdateWidget(PressFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _moveTo(0);
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _moveTo(double target) {
    if (target == _target) return;
    _target = target;
    unawaited(
      SpringMotion.animateTo(
        context,
        _press,
        target,
        spring: AppMotion.pressSpring,
      ),
    );
  }

  /// Pointer downs arrive innermost first, so the ancestor knows of a taken
  /// pointer before its own listener sees it.
  void _down(PointerDownEvent event) {
    final taken = event.pointer == _takenPointer;
    if (!taken && !widget.enabled) return;
    context.findAncestorStateOfType<_PressFeedbackState>()?._takenPointer =
        event.pointer;
    if (!taken) _moveTo(1);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AccessibilityPreferences.reduceMotionOf(context);
    return Listener(
      onPointerDown: _down,
      onPointerUp: (_) => _moveTo(0),
      onPointerCancel: (_) => _moveTo(0),
      child: AnimatedBuilder(
        animation: _press,
        child: widget.child,
        builder: (context, child) {
          final t = _press.value;
          if (reduceMotion) {
            return Opacity(
              opacity: lerpDouble(
                1,
                AppMotion.pressReducedOpacity,
                t.clamp(0.0, 1.0),
              )!,
              child: child,
            );
          }
          return Transform.scale(
            scale: lerpDouble(1, AppMotion.pressScale, t),
            child: child,
          );
        },
      ),
    );
  }
}
