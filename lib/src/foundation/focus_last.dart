import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The parent data of a child that a container paints after the others while
/// focus is inside it, so the focus ring it draws outside its shape is not
/// hidden by the filled shape of a later neighbor.
class FocusLastParentData extends ContainerBoxParentData<RenderBox> {
  bool paintLast = false;
}

/// Marks its child as the one to paint last while focus is inside it. Its
/// parent render object must use [FocusLastParentData] and paint with
/// [paintFocusedLast].
class FocusLast extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<FocusLast> createState() => _FocusLastState();
}

class _FocusLastState extends State<FocusLast> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return _PaintLast(
      paintLast: _focused,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: widget.child,
      ),
    );
  }
}

class _PaintLast extends ParentDataWidget<FocusLastParentData> {
  const new({required this.paintLast, required super.child});

  final bool paintLast;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as FocusLastParentData;
    if (data.paintLast == paintLast) return;
    data.paintLast = paintLast;
    renderObject.parent?.markNeedsPaint();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => MultiChildRenderObjectWidget;
}

/// Paints [children] at their offsets in order, the ones marked by
/// [FocusLast] after the others.
void paintFocusedLast(
  PaintingContext context,
  Offset offset,
  List<RenderBox> children,
) {
  for (final last in [false, true]) {
    for (final child in children) {
      final data = child.parentData! as FocusLastParentData;
      if (data.paintLast == last) {
        context.paintChild(child, data.offset + offset);
      }
    }
  }
}
