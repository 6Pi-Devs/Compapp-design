import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A box standing on the plan: its footprint [plan] in plan units, from
/// [base] up to [base] plus [height].
@immutable
class IsometricBox {
  const new({required this.plan, required this.height, this.base = 0});

  final Rect plan;
  final double base;
  final double height;

  double get _top => base + height;

  /// The three faces the projection shows, back to front: the front face
  /// (the plan's bottom edge), the side face (its right edge), then the top.
  /// Each is a closed polygon on the screen.
  List<List<Offset>> faces(IsometricProjection projection) {
    Offset at(double x, double y, double z) =>
        projection.project(Offset(x, y), height: z);
    final Rect(:left, :top, :right, :bottom) = plan;
    return [
      [
        at(left, bottom, _top),
        at(right, bottom, _top),
        at(right, bottom, base),
        at(left, bottom, base),
      ],
      [
        at(right, top, _top),
        at(right, bottom, _top),
        at(right, bottom, base),
        at(right, top, base),
      ],
      [
        at(left, top, _top),
        at(right, top, _top),
        at(right, bottom, _top),
        at(left, bottom, _top),
      ],
    ];
  }
}
