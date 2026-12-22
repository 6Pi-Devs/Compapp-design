import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

class _TitleActionParentData extends ContainerBoxParentData<RenderBox>;

/// The widths a title and its action get for some constraints.
typedef _Split = ({double title, double action});

/// The size of the box and where each child goes.
typedef _Arrangement = ({
  Size size,
  Offset leading,
  Offset title,
  Offset action,
});

/// The render object of `TitleAction`.
class RenderTitleAction extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleActionParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleActionParentData> {
  new(
    double leadingSpacing,
    double spacing,
    double actionShare,
    TextDirection textDirection,
  ) : _leadingSpacing = leadingSpacing,
      _spacing = spacing,
      _actionShare = actionShare,
      _textDirection = textDirection;

  double _leadingSpacing;
  double get leadingSpacing => _leadingSpacing;
  set leadingSpacing(double value) {
    if (value == _leadingSpacing) return;
    _leadingSpacing = value;
    markNeedsLayout();
  }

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

  RenderBox get _leading => firstChild!;
  RenderBox get _title => childAfter(_leading)!;
  RenderBox get _action => lastChild!;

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

  _Arrangement _arrange(BoxConstraints constraints, ChildLayouter layoutChild) {
    final maxWidth = constraints.maxWidth;
    final leading = layoutChild(_leading, BoxConstraints(maxWidth: maxWidth));
    final before = leading.width + _leadingSpacing;
    final double room = math.max(0, maxWidth - before);
    final shared = _split(room);
    final under =
        _title.getMinIntrinsicWidth(double.infinity) >
        shared.title + precisionErrorTolerance;
    // Only the title moves: the action keeps its width, so it does not reach
    // further over the Air than its longest word needs.
    final actionWidth = under
        ? math.max(
            shared.action,
            math.min(room, _action.getMinIntrinsicWidth(double.infinity)),
          )
        : shared.action;
    final titleWidth = under ? maxWidth : shared.title;
    final title = layoutChild(
      _title,
      BoxConstraints.tightFor(width: titleWidth),
    );
    final action = layoutChild(
      _action,
      BoxConstraints.tightFor(width: actionWidth),
    );

    final width = maxWidth.isFinite
        ? maxWidth
        : before + shared.title + _spacing + shared.action;
    final row = math.max(
      math.max(leading.height, action.height),
      under ? 0.0 : title.height,
    );
    final size = constraints.constrain(
      Size(width, under ? row + _leadingSpacing + title.height : row),
    );

    Offset place(double x, double y, Size child) => Offset(
      _textDirection == TextDirection.ltr ? x : size.width - x - child.width,
      y,
    );
    return (
      size: size,
      leading: place(0, (row - leading.height) / 2, leading),
      title: under
          ? place(0, row + _leadingSpacing, title)
          : place(before, (row - title.height) / 2, title),
      action: place(
        size.width - action.width,
        (row - action.height) / 2,
        action,
      ),
    );
  }

  double _height(double width) => _arrange(
    BoxConstraints(maxWidth: width),
    ChildLayoutHelper.dryLayoutChild,
  ).size.height;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _leading.getMinIntrinsicWidth(height) +
        _leadingSpacing +
        _action.getMinIntrinsicWidth(height),
    _title.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _leading.getMaxIntrinsicWidth(height) +
      _leadingSpacing +
      _title.getMaxIntrinsicWidth(height) +
      _spacing +
      _action.getMaxIntrinsicWidth(height);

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
    size = arrangement.size;
    for (final (child, offset) in [
      (_leading, arrangement.leading),
      (_title, arrangement.title),
      (_action, arrangement.action),
    ]) {
      (child.parentData! as _TitleActionParentData).offset = offset;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
