import 'package:compapp_design/src/foundation/render_title_action.dart';
import 'package:flutter/widgets.dart';

/// Lays out a leading widget, a title and an action side by side across the
/// width it is given: the action takes the width of its label, and the title
/// takes the rest after the leading one, so a title that fits next to the
/// action stays on one line. When both do not fit, the action keeps at least
/// [actionShare] of that width (and at least its longest word) and the title
/// wraps at its word boundaries. When the longest word of the title does not
/// fit in its part, the title takes the full width on a row under the other
/// two. A `Row` with two flexible children would split the free width evenly
/// whatever the labels need, and a `LayoutBuilder` cannot answer the intrinsic
/// sizes the golden harness measures, so this render object does.
///
/// The leading widget is at the start and the action at the end, mirrored in
/// right-to-left text.
class TitleAction extends MultiChildRenderObjectWidget {
  new({
    required Widget leading,
    required Widget title,
    required Widget action,
    required this.leadingSpacing,
    required this.spacing,
    required this.textDirection,
    this.actionShare = 0.4,
    super.key,
  }) : assert(
         actionShare > 0 && actionShare < 1,
         'The share of the action is a fraction of the width',
       ),
       super(children: [leading, title, action]);

  /// The gap after the leading widget, sideways and between the two rows.
  final double leadingSpacing;

  /// The gap between the title and the action.
  final double spacing;
  final double actionShare;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderTitleAction(leadingSpacing, spacing, actionShare, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTitleAction renderObject,
  ) {
    renderObject
      ..leadingSpacing = leadingSpacing
      ..spacing = spacing
      ..actionShare = actionShare
      ..textDirection = textDirection;
  }
}
