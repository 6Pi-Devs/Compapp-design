import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/widgets.dart';

/// The focus halo of a field, written once: a soft band `size.focus-ring`
/// wide around [child] while [focused], in [color], following [child]'s
/// corner [radius]. It is a fill, not a shadow, so it also shows in CI
/// goldens. It shows for any focus, touch or keyboard.
class FocusHalo extends StatelessWidget {
  const new({
    required this.focused,
    required this.color,
    required this.radius,
    required this.child,
    super.key,
  });

  final bool focused;
  final Color color;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (focused)
          Positioned(
            left: -AppSizes.focusRing,
            top: -AppSizes.focusRing,
            right: -AppSizes.focusRing,
            bottom: -AppSizes.focusRing,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(
                      radius + AppSizes.focusRing,
                    ),
                  ),
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}
