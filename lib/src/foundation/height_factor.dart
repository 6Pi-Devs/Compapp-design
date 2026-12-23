import 'package:compapp_design/src/foundation/render_height_factor.dart';
import 'package:flutter/widgets.dart';

/// Takes [factor] of the height of its child, which is laid out as if this
/// widget were not there, stays at the top and is cut at the bottom while the
/// factor is below 1. It answers intrinsic sizes, for the golden harness.
class HeightFactor extends SingleChildRenderObjectWidget {
  const new({required this.factor, super.child, super.key});

  final Animation<double> factor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderHeightFactor(factor);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderHeightFactor renderObject,
  ) {
    renderObject.factor = factor;
  }
}
