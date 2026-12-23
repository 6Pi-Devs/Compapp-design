import 'package:flutter/widgets.dart';

/// A child that fades with [opacity]. While it is [leaving] it takes no taps
/// and no focus and is hidden from screen readers. The tree is the same either
/// way, so the child keeps its state when it leaves or comes back.
class TransitionChild extends StatelessWidget {
  const new({
    required this.leaving,
    required this.opacity,
    required this.child,
    super.key,
  });

  final bool leaving;
  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: leaving,
      child: ExcludeSemantics(
        excluding: leaving,
        child: ExcludeFocus(
          excluding: leaving,
          child: FadeTransition(opacity: opacity, child: child),
        ),
      ),
    );
  }
}
