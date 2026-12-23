import 'package:compapp_design/src/foundation/render_moving_sliver_list.dart';
import 'package:flutter/widgets.dart';

/// A lazy [SliverList] whose rows can travel to a new place: after
/// [RenderMovingSliverList.captureOffsets], the next layout paints each row
/// where it stood and [progress] takes it to where it belongs.
class MovingSliverList extends SliverList {
  const new({required super.delegate, required this.progress, super.key});

  final Animation<double> progress;

  @override
  RenderMovingSliverList createRenderObject(BuildContext context) =>
      RenderMovingSliverList(
        childManager: context as SliverMultiBoxAdaptorElement,
        progress: progress,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMovingSliverList renderObject,
  ) {
    renderObject.progress = progress;
  }
}
