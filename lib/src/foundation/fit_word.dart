import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shrinks a text just enough for its longest word to fit the width, and
/// leaves it alone while it does. A `FittedBox` would put a text of several
/// words on one line, and a `LayoutBuilder` cannot answer intrinsic sizes.
///
/// Texts that must keep one size, such as the day numbers of a month, pass the
/// same [longest]: the width of the longest word of them all, measured with
/// the text scale applied, never narrower than the longest word of the child.
/// Each then shrinks as far as that word needs, given the same width.
class FitWord extends SingleChildRenderObjectWidget {
  const new({required Text super.child, this.longest, super.key});

  final double? longest;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitWord(longest);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFitWord).longest = longest;
  }
}

class _RenderFitWord extends RenderProxyBox {
  new(this._longest);

  double? _longest;
  double? get longest => _longest;
  set longest(double? value) {
    if (value == _longest) return;
    _longest = value;
    markNeedsLayout();
  }

  double _scale = 1;

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  ({double scale, Size size}) _arrange(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final longest = _longest ?? child!.getMinIntrinsicWidth(double.infinity);
    // Rounded up only to lay out a word that is scaled: one that fits, even
    // by a fraction of a pixel, keeps its size.
    final fits = longest <= constraints.maxWidth + precisionErrorTolerance;
    final word = longest.ceilToDouble();
    final scale = fits ? 1.0 : constraints.maxWidth / word;
    final text = layoutChild(
      child!,
      fits ? constraints : BoxConstraints(maxWidth: word),
    );
    return (scale: scale, size: constraints.constrain(text * scale));
  }

  double _height(double width) => _arrange(
    BoxConstraints(maxWidth: width),
    ChildLayoutHelper.dryLayoutChild,
  ).size.height;

  @override
  double computeMinIntrinsicHeight(double width) => _height(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final arrangement = _arrange(constraints, ChildLayoutHelper.layoutChild);
    _scale = arrangement.scale;
    size = arrangement.size;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_transform);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _transform,
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position),
      );
}
