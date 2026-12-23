import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// The render object of `HeightFactor`.
class RenderHeightFactor extends RenderProxyBox {
  new(Animation<double> factor) : _factor = factor;

  Animation<double> _factor;
  Animation<double> get factor => _factor;
  set factor(Animation<double> value) {
    if (value == _factor) return;
    if (attached) {
      _factor.removeListener(markNeedsLayout);
      value.addListener(markNeedsLayout);
    }
    final changed = value.value != _factor.value;
    _factor = value;
    if (changed) markNeedsLayout();
  }

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  Size _scaled(Size child, BoxConstraints constraints) =>
      constraints.constrain(Size(child.width, child.height * _factor.value));

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _factor.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _factor.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width) * _factor.value;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) * _factor.value;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _scaled(super.computeDryLayout(constraints), constraints);

  @override
  void performLayout() {
    super.performLayout();
    size = _scaled(size, constraints);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _factor.value < 1 ? Offset.zero & size : null;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_factor.value >= 1) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }
}
