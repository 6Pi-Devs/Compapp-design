import 'dart:math' as math;

import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/widgets.dart';

/// The spinner a control shows in place of its glyph while it works: a quarter
/// arc of [color] on a [trackColor] ring of [ring], turning once per
/// `AppMotion.spin` in a [size] box. It stands still under reduce motion and
/// is excluded from semantics: the control says it is busy.
class Spinner extends StatefulWidget {
  const new({
    required this.size,
    required this.ring,
    required this.color,
    required this.trackColor,
    super.key,
  });

  /// The box the spinner takes, like the glyph it replaces.
  final double size;

  /// Diameter of the ring drawn in the middle of the box.
  final double ring;
  final Color color;
  final Color trackColor;

  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.spin,
  );
  late final Animation<double> _turns = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.spinCurve,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AccessibilityPreferences.reduceMotionOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    (_turns as CurvedAnimation).dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RotationTransition(
        turns: _turns,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _SpinnerPainter(
            widget.ring,
            widget.color,
            widget.trackColor,
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const new(this.ring, this.color, this.trackColor);

  final double ring;
  final Color color;
  final Color trackColor;

  /// A quarter turn, starting at the top.
  static const double _sweep = math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppSizes.borderEmphasis;
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: ring,
      height: ring,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, 0, 2 * math.pi, false, paint..color = trackColor)
      ..drawArc(rect, -math.pi / 2, _sweep, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) =>
      oldDelegate.ring != ring ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
