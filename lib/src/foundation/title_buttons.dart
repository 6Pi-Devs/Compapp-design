import 'package:compapp_design/src/foundation/render_title_buttons.dart';
import 'package:flutter/widgets.dart';

/// Lays out an optional leading widget, a title and an optional trailing one
/// in a row, the title taking the width the other two leave. The trailing one
/// moves to a row of its own under them, at the end, when [stacked] is set or
/// the longest word of the title does not fit between the two, so a word is not
/// broken to make room for it. When that word does not fit beside the leading
/// one either, the title takes the full width on a row under it. A `Row`
/// cannot ask that, and a `LayoutBuilder` cannot answer the intrinsic sizes
/// the golden harness measures, so this render object does.
class TitleButtons extends MultiChildRenderObjectWidget {
  new({
    required Widget title,
    required this.stacked,
    required this.spacing,
    required this.textDirection,
    Widget? leading,
    Widget? trailing,
    super.key,
  }) : super(
         children: [
           leading ?? const SizedBox.shrink(),
           title,
           trailing ?? const SizedBox.shrink(),
         ],
       );

  final bool stacked;

  /// The gap between two of them, sideways and between the two rows.
  final double spacing;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderTitleButtons(stacked, spacing, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTitleButtons renderObject,
  ) {
    renderObject
      ..stacked = stacked
      ..spacing = spacing
      ..textDirection = textDirection;
  }
}
