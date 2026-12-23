import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/height_factor.dart';
import 'package:compapp_design/src/foundation/transition_child.dart';
import 'package:compapp_design/src/foundation/transition_run.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/widgets.dart';

/// A block that can appear inside a page and leave it: when [child] goes from
/// null to a widget it fades in while its place opens, and back when it
/// returns to null (`motion.reveal`). The first build does not animate, unless
/// [animateFirstBuild] asks a child that is there from the start to appear.
///
/// A leaving child keeps its last look, takes no taps or focus and is hidden
/// from screen readers. Under reduce motion the place opens at once and the
/// child fades in; to leave, it fades out and its place closes at once. A gap
/// that should come and go with the block belongs inside [child].
class AppReveal extends StatefulWidget {
  const new({required this.child, this.animateFirstBuild = false, super.key});

  /// Null shows nothing and takes no space.
  final Widget? child;

  /// Read on the first build only.
  final bool animateFirstBuild;

  @override
  State<AppReveal> createState() => _AppRevealState();
}

class _AppRevealState extends State<AppReveal>
    with SingleTickerProviderStateMixin, TransitionRun {
  late Widget? _shown = widget.animateFirstBuild ? null : widget.child;
  Animation<double> _opacity = kAlwaysCompleteAnimation;
  Animation<double> _height = kAlwaysCompleteAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only a first build that animates has a child that is not shown yet.
    if (_shown == null && widget.child != null) _change();
  }

  @override
  void didUpdateWidget(AppReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    final appears = widget.child != null;
    if (appears != (oldWidget.child != null)) {
      _change();
    } else if (appears) {
      _shown = widget.child;
    }
  }

  void _change() {
    final appears = widget.child != null;
    final hidden = _shown == null;
    final target = appears ? 1.0 : 0.0;
    Animation<double> towards(Animation<double> current) =>
        progress.drive(Tween(begin: hidden ? 0 : current.value, end: target));
    _opacity = towards(_opacity);
    _height = AccessibilityPreferences.reduceMotionOf(context)
        ? kAlwaysCompleteAnimation
        : towards(_height);
    if (appears) _shown = widget.child;
    run(
      duration: AppMotion.reveal,
      curve: AppMotion.revealCurve,
      reduced: AppMotion.revealReduced,
    );
  }

  @override
  void onRunEnd() => setState(() {
    _shown = widget.child;
    _opacity = kAlwaysCompleteAnimation;
    _height = kAlwaysCompleteAnimation;
  });

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (shown == null) return const SizedBox.shrink();
    return TransitionChild(
      leaving: widget.child == null,
      opacity: _opacity,
      child: HeightFactor(factor: _height, child: shown),
    );
  }
}
