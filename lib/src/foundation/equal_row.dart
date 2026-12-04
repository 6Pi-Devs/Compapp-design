import 'dart:math' as math;

import 'package:compapp_design/src/foundation/focus_last.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays out its children in one row of equal columns that share the width it
/// is given, as a `Row` of `Expanded` children does, top aligned and as tall as
/// the tallest child, mirrored in right-to-left. A child wrapped in
/// [FocusLast] paints after the others while focus is inside it, so a focus
/// ring that spills over a neighbor stays visible.
class EqualRow extends MultiChildRenderObjectWidget {
  const new({required this.textDirection, required super.children, super.key});

  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderEqualRow(textDirection);

  @override
  void updateRenderObject(BuildContext context, RenderEqualRow renderObject) {
    renderObject.textDirection = textDirection;
  }
}

/// The render object of [EqualRow].
class RenderEqualRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, FocusLastParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, FocusLastParentData> {
  new(this._textDirection);

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! FocusLastParentData) {
      child.parentData = FocusLastParentData();
    }
  }

  List<RenderBox> get _children => getChildrenAsList();

  double _widest(double Function(RenderBox child) width) =>
      _children.fold(0, (widest, child) => math.max(widest, width(child)));

  double _columnWidth(BoxConstraints constraints) => constraints.hasBoundedWidth
      ? constraints.maxWidth / childCount
      : _widest((child) => child.getMaxIntrinsicWidth(double.infinity));

  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final width = _columnWidth(constraints);
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: constraints.maxHeight,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      childCount * _widest((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      childCount * _widest((child) => child.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) => childCount == 0
      ? 0
      : _widest((child) => child.getMinIntrinsicHeight(width / childCount));

  @override
  double computeMaxIntrinsicHeight(double width) => childCount == 0
      ? 0
      : _widest((child) => child.getMaxIntrinsicHeight(width / childCount));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (childCount == 0) return constraints.smallest;
    final childConstraints = _childConstraints(constraints);
    final height = _widest(
      (child) => child.getDryLayout(childConstraints).height,
    );
    return constraints.constrain(
      Size(childConstraints.maxWidth * childCount, height),
    );
  }

  @override
  void performLayout() {
    if (childCount == 0) {
      size = constraints.smallest;
      return;
    }
    final childConstraints = _childConstraints(constraints);
    final width = childConstraints.maxWidth;
    var height = 0.0;
    for (final child in _children) {
      child.layout(childConstraints, parentUsesSize: true);
      height = math.max(height, child.size.height);
    }
    size = constraints.constrain(Size(width * childCount, height));
    final rtl = _textDirection == TextDirection.rtl;
    var column = 0;
    for (final child in _children) {
      final x = rtl ? size.width - (column + 1) * width : column * width;
      (child.parentData! as FocusLastParentData).offset = Offset(x, 0);
      column++;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      paintFocusedLast(context, offset, _children);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
