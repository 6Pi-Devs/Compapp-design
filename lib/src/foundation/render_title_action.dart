import 'dart:math' as math;

import 'package:flutter/rendering.dart';

class _TitleActionParentData extends ContainerBoxParentData<RenderBox>;

/// The widths a title and its action get for some constraints.
typedef _Split = ({double title, double action});

/// The render object of `TitleAction`.
class RenderTitleAction extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleActionParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleActionParentData> {
  new(double spacing, double actionShare, TextDirection textDirection)
    : _spacing = spacing,
      _actionShare = actionShare,
      _textDirection = textDirection;

  double _spacing;
  double get spacing => _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _actionShare;
  double get actionShare => _actionShare;
  set actionShare(double value) {
    if (value == _actionShare) return;
    _actionShare = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _title => firstChild!;
  RenderBox get _action => childAfter(_title)!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleActionParentData) {
      child.parentData = _TitleActionParentData();
    }
  }

  _Split _split(double maxWidth) {
    final titleWide = _title.getMaxIntrinsicWidth(double.infinity);
    final actionWide = _action.getMaxIntrinsicWidth(double.infinity);
    if (!maxWidth.isFinite) return (title: titleWide, action: actionWide);

    final double free = math.max(0, maxWidth - _spacing);
    final actionWord = _action.getMinIntrinsicWidth(double.infinity);
    double action = math.min(
      actionWide,
      math.max(free * _actionShare, free - titleWide),
    );
    action = math.min(free, math.max(action, math.min(actionWord, free / 2)));
    return (title: free - action, action: action);
  }

  BoxConstraints _constraintsFor(double width, double maxHeight) =>
      BoxConstraints(minWidth: width, maxWidth: width, maxHeight: maxHeight);

  Size _size(BoxConstraints constraints) {
    final split = _split(constraints.maxWidth);
    final height = math.max(
      _title.getDryLayout(_constraintsFor(split.title, double.infinity)).height,
      _action
          .getDryLayout(_constraintsFor(split.action, double.infinity))
          .height,
    );
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : split.title + _spacing + split.action;
    return constraints.constrain(Size(width, height));
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _title.getMinIntrinsicWidth(height) +
      _spacing +
      _action.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _title.getMaxIntrinsicWidth(height) +
      _spacing +
      _action.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _size(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _size(constraints);

  @override
  void performLayout() {
    size = _size(constraints);
    final split = _split(size.width);
    _title.layout(
      _constraintsFor(split.title, constraints.maxHeight),
      parentUsesSize: true,
    );
    _action.layout(
      _constraintsFor(split.action, constraints.maxHeight),
      parentUsesSize: true,
    );
    final ltr = _textDirection == TextDirection.ltr;
    final titleX = ltr ? 0.0 : size.width - _title.size.width;
    final actionX = ltr ? size.width - _action.size.width : 0.0;
    (_title.parentData! as _TitleActionParentData).offset = Offset(
      titleX,
      (size.height - _title.size.height) / 2,
    );
    (_action.parentData! as _TitleActionParentData).offset = Offset(
      actionX,
      (size.height - _action.size.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
