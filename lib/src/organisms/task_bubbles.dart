import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/circle_packing.dart';
import 'package:compapp_design/src/foundation/circle_packing_item.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/spring_motion.dart';
import 'package:compapp_design/src/foundation/text_scale.dart';
import 'package:compapp_design/src/models/task_bubble_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// The tasks waiting to be done, as up to five bubbles that swell while they
/// wait, with a [caption] under them that says what the size means.
///
/// A bubble grows with its `daysWaiting`, from `size.bubble-min` (120) on the
/// day the task starts waiting to `size.bubble-max` (190) at [fullSizeDays]
/// (see [diameterOf]). It is an ember-soft circle with an ember-edge rim, the
/// name of the task on two lines at most and how long it has waited, both in
/// ember-ink, and a button named by its `semanticLabel`, which holds the full
/// name. The bubbles are packed in a box as wide as [width] by
/// `CirclePacking`, in a layout that depends only on the bubbles and the
/// width. At rest the box is as tall as the packed bubbles: the topmost one
/// touches its top and the lowest one its bottom.
///
/// A tap reports the task through [onTap], such as to open it, and leaves the
/// bubble where it is. When [items] change, the bubbles that stay re-pack on
/// `spring.reflow` and a new one appears. Under reduce motion the others jump
/// to their new places and a new bubble fades in over 150 ms.
///
/// From text scale [collapseTextScale] (1.5), or when a bubble is wider than
/// [width], the bubbles cannot hold their text: only the caption is shown and
/// [onCannotFit] reports `true` after the frame, so the app shows the plain
/// list of tasks instead. It reports `false` when the bubbles fit again, and
/// only on a change.
class TaskBubbles extends StatefulWidget {
  const new({
    required this.items,
    required this.caption,
    required this.width,
    this.onTap,
    this.onCannotFit,
    super.key,
  }) : assert(
         items.length <= CirclePacking.maxItems,
         'TaskBubbles shows at most ${CirclePacking.maxItems} bubbles',
       ),
       assert(width > 0, 'The bubbles need a width');

  /// The waiting tasks, at most [CirclePacking.maxItems].
  final List<TaskBubbleView> items;

  /// Says what the size of a bubble means ("Bigger bubbles have waited
  /// longer").
  final String caption;

  /// The width of the box the bubbles are packed in.
  final double width;

  /// Called with the id of the tapped task. Null disables the bubbles.
  final ValueChanged<String>? onTap;

  /// Called after the frame with `true` when the bubbles cannot fit, and with
  /// `false` when they fit again.
  final ValueChanged<bool>? onCannotFit;

  /// Days of waiting at which a bubble reaches `size.bubble-max`.
  static const int fullSizeDays = 14;

  /// From this text scale up the bubbles give way to the plain list.
  static const double collapseTextScale = TextScale.extraLarge;

  /// The diameter of a bubble that has waited [daysWaiting] days.
  static double diameterOf(int daysWaiting) => lerpDouble(
    AppSizes.bubbleMin,
    AppSizes.bubbleMax,
    daysWaiting.clamp(0, fullSizeDays) / fullSizeDays,
  )!;

  @override
  State<TaskBubbles> createState() => _TaskBubblesState();
}

/// The box is at least this many times the area of its bubbles, so the
/// packing settles without overlaps.
const double _boxPerBubbleArea = 3;

/// The padding of the text inside a bubble, as a share of its diameter: the
/// sides of the square inscribed in the circle.
const double _textInset = (1 - math.sqrt1_2) / 2;

class _TaskBubblesState extends State<TaskBubbles>
    with TickerProviderStateMixin {
  /// 0 at the previous layout, 1 at the current one. Unbounded, so the spring
  /// overshoots.
  late final AnimationController _reflow = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  final Map<String, AnimationController> _appears = {};

  List<(String, double)> _signature = const [];
  double _signatureWidth = 0;
  Map<String, Offset> _from = const {};
  Map<String, Offset> _to = const {};
  double _fromHeight = 0;
  double _toHeight = 0;

  bool _reportedCannotFit = false;
  bool _cannotFit = false;
  bool _reportScheduled = false;

  @override
  void initState() {
    super.initState();
    assert(_hasUniqueIds, _uniqueIdsMessage);
    _relayout(animate: false);
  }

  @override
  void didUpdateWidget(TaskBubbles oldWidget) {
    super.didUpdateWidget(oldWidget);
    assert(_hasUniqueIds, _uniqueIdsMessage);
    final ids = {for (final item in widget.items) item.id};
    for (final id in [..._appears.keys]) {
      if (!ids.contains(id)) _appears.remove(id)?.dispose();
    }
    _relayout(animate: true);
  }

  @override
  void dispose() {
    _reflow.dispose();
    for (final controller in _appears.values) {
      controller.dispose();
    }
    super.dispose();
  }

  static const String _uniqueIdsMessage = 'The bubbles need unique ids';

  bool get _hasUniqueIds =>
      {for (final item in widget.items) item.id}.length == widget.items.length;

  bool get _tooWide => widget.items.any(
    (item) => TaskBubbles.diameterOf(item.daysWaiting) > widget.width,
  );

  /// Packs the bubbles again when their ids, sizes or the width changed, and
  /// springs every bubble that stays from where it is to its new place.
  void _relayout({required bool animate}) {
    final signature = [
      for (final item in widget.items)
        (item.id, TaskBubbles.diameterOf(item.daysWaiting)),
    ];
    if (listEquals(signature, _signature) && widget.width == _signatureWidth) {
      return;
    }
    final now = _centresAt(_reflow.value);
    final nowHeight = _heightAt(_reflow.value);
    final previousIds = {for (final (id, _) in _signature) id};
    _signature = signature;
    _signatureWidth = widget.width;

    if (signature.isEmpty || _tooWide) {
      _from = _to = const {};
      _fromHeight = _toHeight = 0;
      return;
    }
    final circles = CirclePacking.layout(
      items: [for (final (id, d) in signature) CirclePackingItem(id, d)],
      width: widget.width,
      height: _packingHeight(signature, widget.width),
    );
    final top = circles.map((c) => c.y - c.diameter / 2).reduce(math.min);
    final bottom = circles.map((c) => c.y + c.diameter / 2).reduce(math.max);
    _to = {for (final c in circles) c.id: Offset(c.x, c.y - top)};
    _toHeight = bottom - top;
    if (!animate || now.isEmpty) {
      _from = _to;
      _fromHeight = _toHeight;
      _reflow.value = 1;
      return;
    }
    for (final id in _to.keys) {
      if (!previousIds.contains(id)) _appear(id);
    }
    _springFrom({
      for (final id in _to.keys) id: now[id] ?? _to[id]!,
    }, nowHeight);
  }

  void _springFrom(Map<String, Offset> centres, double height) {
    _from = centres;
    _fromHeight = height;
    _reflow.value = 0;
    unawaited(
      SpringMotion.animateTo(
        context,
        _reflow,
        1,
        spring: AppMotion.reflowSpring,
      ),
    );
  }

  static double _packingHeight(List<(String, double)> signature, double width) {
    var area = 0.0;
    var largest = 0.0;
    for (final (_, d) in signature) {
      area += math.pi * d * d / 4;
      largest = math.max(largest, d);
    }
    return math.max(largest, _boxPerBubbleArea * area / width);
  }

  Map<String, Offset> _centresAt(double t) => {
    for (final MapEntry(key: id, value: to) in _to.entries)
      id: Offset.lerp(_from[id] ?? to, to, t)!,
  };

  double _heightAt(double t) => lerpDouble(_fromHeight, _toHeight, t)!;

  void _appear(String id) {
    final controller = AnimationController.unbounded(vsync: this);
    _appears[id] = controller;
    unawaited(
      SpringMotion.animateTo(
        context,
        controller,
        1,
        spring: AppMotion.appearSpring,
      ),
    );
  }

  bool _cannotFitIn(BuildContext context) =>
      TextScale.atLeast(
        context,
        TaskBubbles.collapseTextScale,
        probe: AppTypography.labelSm.fontSize!,
      ) ||
      _tooWide;

  void _report(bool cannotFit) {
    _cannotFit = cannotFit;
    if (cannotFit == _reportedCannotFit || _reportScheduled) return;
    _reportScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reportScheduled = false;
      if (!mounted || _cannotFit == _reportedCannotFit) return;
      _reportedCannotFit = _cannotFit;
      widget.onCannotFit?.call(_cannotFit);
    });
  }

  /// The bubble of [item] centred on [centre] as its appear animation leaves
  /// it.
  Widget _placed(TaskBubbleView item, Offset centre, bool reduced) {
    final diameter = TaskBubbles.diameterOf(item.daysWaiting);
    final appear = _appears[item.id]?.value ?? 1;
    final onTap = widget.onTap;
    return Positioned(
      key: ValueKey(item.id),
      left: centre.dx - diameter / 2,
      top: centre.dy - diameter / 2,
      width: diameter,
      height: diameter,
      child: Opacity(
        opacity: appear.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: reduced ? 1 : lerpDouble(AppMotion.popFromScale, 1, appear)!,
          child: _Bubble(
            item: item,
            diameter: diameter,
            onTap: onTap == null ? null : () => onTap(item.id),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cannotFit = _cannotFitIn(context);
    _report(cannotFit);
    final caption = SizedBox(
      width: widget.width,
      child: Text(
        widget.caption,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
    if (cannotFit || widget.items.isEmpty) return caption;

    final reduced = AccessibilityPreferences.reduceMotionOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([_reflow, ..._appears.values]),
          builder: (context, _) {
            final centres = _centresAt(_reflow.value);
            return SizedBox(
              width: widget.width,
              height: _heightAt(_reflow.value),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final item in widget.items)
                    if (centres[item.id] case final centre?)
                      _placed(item, centre, reduced),
                ],
              ),
            );
          },
        ),
        caption,
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const new({required this.item, required this.diameter, required this.onTap});

  final TaskBubbleView item;
  final double diameter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = Theme.of(context).textTheme;
    return ClipOval(
      child: PressFeedback(
        key: Key('task.bubble.${item.id}'),
        enabled: onTap != null,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.emberSoft,
            shape: CircleBorder(
              side: BorderSide(
                color: colors.emberEdge,
                width: AppSizes.borderEmphasis,
              ),
            ),
          ),
          child: TextButton(
            onPressed: onTap,
            style: ButtonStyle(
              fixedSize: WidgetStatePropertyAll(Size.square(diameter)),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(
                  horizontal: diameter * _textInset,
                  vertical: AppSpacing.sm,
                ),
              ),
              shape: const WidgetStatePropertyAll(CircleBorder()),
              backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
              foregroundColor: WidgetStatePropertyAll(colors.emberInk),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Semantics(
              label: item.semanticLabel,
              excludeSemantics: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: text.labelLarge?.copyWith(color: colors.emberInk),
                  ),
                  Text(
                    item.ageLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: colors.emberInk),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
