import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The 30 degree isometric projection of the Glasshouse artboards, and its
/// inverse. It is the only isometric math in the package: the house loader
/// and the Glasshouse organism both draw through it.
///
/// A plan point `(x, y)` (x runs to the right and back, y to the left and
/// front) at `height` above the floor lands on the screen at
///
/// ```text
/// origin + scale * (xAxis * (x - y), yAxis * (x + y) - height)
/// ```
///
/// the CSS `matrix(0.866 0.5 -0.866 0.5 ox oy)` of the artboards, with the
/// height lifted straight up.
@immutable
class IsometricProjection {
  const new({this.origin = Offset.zero, this.scale = 1})
    : assert(scale > 0, 'scale must be positive');

  /// How far a plan unit moves across the screen: cos 30 degrees, rounded
  /// as on the artboards.
  static const double xAxis = 0.866;

  /// How far a plan unit moves down the screen: sin 30 degrees.
  static const double yAxis = 0.5;

  /// Where the plan origin `(0, 0)` lands at height 0.
  final Offset origin;

  /// Screen pixels per plan unit.
  final double scale;

  /// The screen point of the plan point [plan] at [height] above the floor.
  Offset project(Offset plan, {double height = 0}) {
    return origin +
        Offset(
              xAxis * (plan.dx - plan.dy),
              yAxis * (plan.dx + plan.dy) - height,
            ) *
            scale;
  }

  /// The plan point at [height] above the floor that lands on the screen at
  /// [point]: the inverse of [project] at that height, so a tap can be
  /// turned back into a place on the plan.
  Offset unproject(Offset point, {double height = 0}) {
    final local = (point - origin) / scale;
    final across = local.dx / xAxis;
    final down = (local.dy + height) / yAxis;
    return Offset((down + across) / 2, (down - across) / 2);
  }

  /// The transform that draws a shape given in plan units on the floor
  /// (height 0), for `Canvas.transform`. Strokes and dashes drawn under it
  /// are sheared with the plan, as on the artboards.
  Float64List get floorTransform => Float64List.fromList([
    xAxis * scale, yAxis * scale, 0, 0, //
    -xAxis * scale, yAxis * scale, 0, 0, //
    0, 0, 1, 0, //
    origin.dx, origin.dy, 0, 1, //
  ]);

  @override
  bool operator ==(Object other) =>
      other is IsometricProjection &&
      other.origin == origin &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(origin, scale);
}
