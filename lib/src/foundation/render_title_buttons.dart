import 'dart:math' as math;

import 'package:flutter/rendering.dart';

class _TitleButtonsParentData extends ContainerBoxParentData<RenderBox>;

/// The size of the box and where each child goes, left to right.
typedef _Arrangement = ({
  Size size,
  Offset leading,
  Offset title,
  Offset trailing,
});

/// The render object of `TitleButtons`.
class RenderTitleButtons extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleButtonsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleButtonsParentData> {
  new(bool stacked, double spacing, TextDirection textDirection)
    : _stacked = stacked,
      _spacing = spacing,
      _textDirection = textDirection;

  bool _stacked;
  bool get stacked => _stacked;
  set stacked(bool value) {
    if (value == _stacked) return;
    _stacked = value;
    markNeedsLayout();
  }

  double _spacing;
  double get spacing => _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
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
  RenderBox get _trailing => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleButtonsParentData) {
      child.parentData = _TitleButtonsParentData();
    }
  }

  _Arrangement _arrange(BoxConstraints constraints, ChildLayouter layoutChild) {
    final maxWidth = constraints.maxWidth;
    final loose = BoxConstraints(maxWidth: maxWidth);
    final leading = layoutChild(_leading, loose);
    final trailing = layoutChild(_trailing, loose);
    final hasLeading = !leading.isEmpty;
    final before = hasLeading ? leading.width + _spacing : 0.0;
    final hasTrailing = !trailing.isEmpty;
    final after = hasTrailing ? _spacing + trailing.width : 0.0;
    final longestWord = _title.getMinIntrinsicWidth(double.infinity);
    final under = hasLeading && before + longestWord > maxWidth;
    final below = _stacked || before + longestWord + after > maxWidth;
    final taken = before + (below ? 0 : after);
    final titleWidth = !maxWidth.isFinite
        ? _title.getMaxIntrinsicWidth(double.infinity)
        : under
        ? maxWidth
        : math.max<double>(0, maxWidth - taken);
    final title = layoutChild(
      _title,
      BoxConstraints.tightFor(width: titleWidth),
    );

    final width = maxWidth.isFinite
        ? maxWidth
        : math.max(taken + titleWidth, trailing.width);
    final row = under
        ? leading.height
        : math.max(
            math.max(leading.height, title.height),
            below ? 0.0 : trailing.height,
          );
    final titled = under ? row + _spacing + title.height : row;
    final size = constraints.constrain(
      Size(
        width,
        below && hasTrailing ? titled + _spacing + trailing.height : titled,
      ),
    );

    Offset place(double x, double y, Size child) => Offset(
      _textDirection == TextDirection.ltr ? x : size.width - x - child.width,
      y,
    );
    return (
      size: size,
      leading: place(0, (row - leading.height) / 2, leading),
      title: under
          ? place(0, row + _spacing, title)
          : place(before, (row - title.height) / 2, title),
      trailing: place(
        size.width - trailing.width,
        below ? titled + _spacing : (row - trailing.height) / 2,
        trailing,
      ),
    );
  }

  double _height(double width) => _arrange(
    BoxConstraints(maxWidth: width),
    ChildLayoutHelper.dryLayoutChild,
  ).size.height;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    math.max(
      _leading.getMinIntrinsicWidth(height),
      _title.getMinIntrinsicWidth(height),
    ),
    _trailing.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final leading = _leading.getMaxIntrinsicWidth(height);
    final row =
        (leading == 0 ? 0 : leading + _spacing) +
        _title.getMaxIntrinsicWidth(height);
    final trailing = _trailing.getMaxIntrinsicWidth(height);
    return _stacked || trailing == 0
        ? math.max(row, trailing)
        : row + _spacing + trailing;
  }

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
      (_trailing, arrangement.trailing),
    ]) {
      (child.parentData! as _TitleButtonsParentData).offset = offset;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
