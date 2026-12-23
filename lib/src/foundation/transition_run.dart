import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/tokens/reduced_motion.dart';
import 'package:flutter/widgets.dart';

/// The clock of a component that animates only when it changes.
///
/// [progress] rests at 1, so a first build shows the final state unless it
/// calls [run], and goes from 0 to 1 on each [run]. It goes straight to 1 when
/// nobody can see it (its tickers are off) and when reduce motion turns on
/// halfway.
mixin TransitionRun<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  /// It keeps its durations when the platform disables animations: reduce
  /// motion has a fade of its own.
  late final AnimationController progress;
  bool _reduced = false;

  /// Called when a run ends, not when another one interrupts it.
  void onRunEnd();

  /// Starts over from 0. Read the current values and hand out the animations
  /// of the new run before calling it.
  void run({
    required Duration duration,
    required Curve curve,
    required ReducedMotion reduced,
  }) {
    _reduced = AccessibilityPreferences.reduceMotionOf(context);
    progress.value = 0;
    if (!TickerMode.valuesOf(context).enabled) {
      progress.value = 1;
      return;
    }
    progress.animateTo(
      1,
      duration: _reduced ? reduced.duration : duration,
      curve: _reduced ? Curves.linear : curve,
    );
  }

  @override
  void initState() {
    super.initState();
    progress =
        AnimationController(
          vsync: this,
          value: 1,
          animationBehavior: AnimationBehavior.preserve,
        )..addStatusListener((status) {
          if (status.isCompleted) onRunEnd();
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AccessibilityPreferences.reduceMotionOf(context);
    final stopped =
        !TickerMode.valuesOf(context).enabled || (reduced && !_reduced);
    _reduced = reduced;
    if (stopped && progress.isAnimating) progress.value = 1;
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }
}
