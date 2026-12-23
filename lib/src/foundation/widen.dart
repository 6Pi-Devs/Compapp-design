import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives its child at least [minWidth] of width, even when its parent is
/// narrower: the child is centered and spills over the sides, so the node of a
/// button in a narrow column is still a full tap target. With an [overhang]
/// the child is also that much wider than the column. It takes the width and
/// the intrinsic widths of the column, not of the wider child.
class Widen extends SingleChildRenderObjectWidget {
  const new({
    required super.child,
    this.minWidth = 0,
    this.overhang = 0,
    super.key,
  });

  final double minWidth;
  final double overhang;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderWiden(minWidth, overhang);

  @override
  void updateRenderObject(BuildContext context, RenderWiden renderObject) {
    renderObject
      ..minWidth = minWidth
      ..overhang = overhang;
  }
}

/// The render object of [Widen].
class RenderWiden extends RenderShiftedBox {
  new(this._minWidth, this._overhang) : super(null);

  double _minWidth;
  double get minWidth => _minWidth;
  set minWidth(double value) {
    if (value == _minWidth) return;
    _minWidth = value;
    markNeedsLayout();
  }

  double _overhang;
  double get overhang => _overhang;
  set overhang(double value) {
    if (value == _overhang) return;
    _overhang = value;
    markNeedsLayout();
  }

  double _childWidth(double column) => math.max(_minWidth, column + _overhang);

  BoxConstraints _childConstraints(BoxConstraints constraints) {
    if (!constraints.hasBoundedWidth) return constraints.loosen();
    final width = _childWidth(constraints.maxWidth);
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: constraints.maxHeight,
    );
  }

  Size _sizeFor(BoxConstraints constraints, Size child) =>
      constraints.constrain(
        Size(
          constraints.hasBoundedWidth ? constraints.maxWidth : child.width,
          child.height,
        ),
      );

  @override
  double computeMinIntrinsicWidth(double height) =>
      child?.getMinIntrinsicWidth(height) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(height) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      child?.getMinIntrinsicHeight(_childWidth(width)) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child?.getMaxIntrinsicHeight(_childWidth(width)) ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return _sizeFor(
      constraints,
      child.getDryLayout(_childConstraints(constraints)),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = _sizeFor(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - child.size.width) / 2,
      0,
    );
  }
}
