import 'package:compapp_design/src/foundation/render_title_action.dart';
import 'package:flutter/widgets.dart';

/// Lays out a title and an action side by side across the width it is given:
/// the action takes the width of its label, and the title takes the rest, so a
/// title that fits next to the action stays on one line. When both do not
/// fit, the action keeps at least [actionShare] of the width (and at least its
/// longest word) and the title wraps at its word boundaries. A `Row` with two
/// flexible children would split the free width evenly whatever the labels
/// need, and a `LayoutBuilder` cannot answer the intrinsic sizes the golden
/// harness measures, so this render object does.
///
/// The first child is the title and the second the action; the action is at
/// the end, mirrored in right-to-left text.
class TitleAction extends MultiChildRenderObjectWidget {
  new({
    required Widget title,
    required Widget action,
    required this.spacing,
    required this.textDirection,
    this.actionShare = 0.4,
    super.key,
  }) : assert(
         actionShare > 0 && actionShare < 1,
         'The share of the action is a fraction of the width',
       ),
       super(children: [title, action]);

  final double spacing;
  final double actionShare;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderTitleAction(spacing, actionShare, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTitleAction renderObject,
  ) {
    renderObject
      ..spacing = spacing
      ..actionShare = actionShare
      ..textDirection = textDirection;
  }
}
