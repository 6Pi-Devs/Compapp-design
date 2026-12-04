import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/tokens/app_spring.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Runs a spring token, or its reduced equivalent when the system asks to
/// reduce motion. The one place that branches on reduce motion for springs.
abstract final class SpringMotion {
  /// Drives [controller] from its value to [target] with [spring], starting
  /// at [velocity].
  ///
  /// When reduce motion is on it runs [AppSpring.reduced] instead: a straight
  /// run over the fade duration, which never overshoots, or a jump to
  /// [target] when the reduced motion is none. The component decides what
  /// that run moves (an opacity, not a position, for a fade).
  ///
  /// A spring with a damping ratio below 1 overshoots [target], so give it an
  /// `AnimationController.unbounded` when the overshoot must show: a bounded
  /// controller clamps it.
  static TickerFuture animateTo(
    BuildContext context,
    AnimationController controller,
    double target, {
    required AppSpring spring,
    double velocity = 0,
  }) {
    if (!AccessibilityPreferences.reduceMotionOf(context)) {
      return controller.animateWith(
        SpringSimulation(spring, controller.value, target, velocity),
      );
    }
    final reduced = spring.reduced;
    if (reduced.isNone) {
      controller.value = target;
      return TickerFuture.complete();
    }
    // animateWith, unlike animateTo, does not shorten the run when the
    // platform disables animations, so the fade keeps its token duration.
    return controller.animateWith(
      _LinearSimulation(controller.value, target, reduced.duration),
    );
  }
}

class _LinearSimulation extends Simulation {
  new(this._begin, this._end, Duration duration)
    : _seconds = duration.inMicroseconds / Duration.microsecondsPerSecond;

  final double _begin;
  final double _end;
  final double _seconds;

  @override
  double x(double time) =>
      _begin + (_end - _begin) * (time / _seconds).clamp(0.0, 1.0);

  @override
  double dx(double time) => time < _seconds ? (_end - _begin) / _seconds : 0;

  @override
  bool isDone(double time) => time >= _seconds;
}
