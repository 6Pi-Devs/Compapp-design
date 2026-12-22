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
import 'package:flutter/services.dart';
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
/// A tap swells the bubble, pops it in a burst of ember particles and fades
/// it over `motion.bubble-pop` (420 ms), plays a medium haptic and reports
/// the task through [onPop]. The app should remove the task in [onPop]: the
/// others re-pack on `spring.reflow` at once, and the popped bubble keeps
/// playing its pop where it stood even though [items] dropped it. A bubble
/// that [items] still holds when its pop ends (the app kept the task) comes
/// back with the appear animation. Under reduce motion the bubble only fades
/// out over 150 ms, the others jump to their new places, and a new bubble
/// fades in over 150 ms.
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
    this.onPop,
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

  /// Called with the id of a popped task. Null disables the bubbles.
  final ValueChanged<String>? onPop;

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

/// The share of the pop spent swelling, and where the bubble has burst.
const double _swellEnd = 0.35;
const double _burstEnd = 0.55;
const double _swellScale = 1.12;
const double _burstScale = 1.25;

/// How far a particle travels past the rim, and its starting radius, as
/// shares of the diameter.
const double _particleTravel = 0.6;
const double _particleRadius = 0.04;

const double _eighthTurn = math.pi / 8;
const double _angleJitter = 0.1;
const double _reachFar = 1;
const double _reachNear = 0.75;

/// The direction of each of the 16 particles of a burst, a sixteenth of a
/// turn apart, alternately nudged either way.
const List<double> _burstAngles = [
  0 * _eighthTurn + _angleJitter,
  1 * _eighthTurn - _angleJitter,
  2 * _eighthTurn + _angleJitter,
  3 * _eighthTurn - _angleJitter,
  4 * _eighthTurn + _angleJitter,
  5 * _eighthTurn - _angleJitter,
  6 * _eighthTurn + _angleJitter,
  7 * _eighthTurn - _angleJitter,
  8 * _eighthTurn + _angleJitter,
  9 * _eighthTurn - _angleJitter,
  10 * _eighthTurn + _angleJitter,
  11 * _eighthTurn - _angleJitter,
  12 * _eighthTurn + _angleJitter,
  13 * _eighthTurn - _angleJitter,
  14 * _eighthTurn + _angleJitter,
  15 * _eighthTurn - _angleJitter,
];

/// How far each particle of [_burstAngles] travels, as a share of
/// [_particleTravel].
const List<double> _burstReach = [
  _reachFar, _reachNear, _reachFar, _reachNear, //
  _reachFar, _reachNear, _reachFar, _reachNear, //
  _reachFar, _reachNear, _reachFar, _reachNear, //
  _reachFar, _reachNear, _reachFar, _reachNear, //
];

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
  final Map<String, AnimationController> _pops = {};
  final Map<String, AnimationController> _appears = {};

  /// Popped bubbles that [TaskBubbles.items] dropped while their pop was
  /// playing, with where they stood. Their controllers stay in [_pops].
  final Map<String, (TaskBubbleView, Offset)> _leaving = {};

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
    final centres = _centresAt(_reflow.value);
    for (final id in [..._pops.keys, ..._appears.keys]) {
      if (ids.contains(id)) {
        _leaving.remove(id);
        continue;
      }
      _appears.remove(id)?.dispose();
      if (_leaving.containsKey(id)) continue;
      final centre = centres[id];
      final item = oldWidget.items.where((item) => item.id == id).firstOrNull;
      if (_pops.containsKey(id) && centre != null && item != null) {
        _leaving[id] = (item, centre);
      } else {
        _pops.remove(id)?.dispose();
      }
    }
    _relayout(animate: true);
  }

  @override
  void dispose() {
    _reflow.dispose();
    for (final controller in [..._pops.values, ..._appears.values]) {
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

  /// The height of the box now, held open for the bubbles that are leaving.
  double get _boxHeight => math.max(_heightAt(_reflow.value), _leavingBottom);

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

  void _pop(String id) {
    final onPop = widget.onPop;
    if (onPop == null || _pops.containsKey(id)) return;
    final reduced = AccessibilityPreferences.reduceMotionOf(context);
    final controller = AnimationController(
      vsync: this,
      duration: reduced
          ? AppMotion.bubblePopReduced.duration
          : AppMotion.bubblePop,
    );
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _popEnded(id, controller);
    });
    setState(() => _pops[id] = controller);
    controller.forward();
    unawaited(HapticFeedback.mediumImpact());
    onPop(id);
  }

  /// Forgets a finished pop. A task the list still holds comes back.
  void _popEnded(String id, AnimationController controller) {
    if (!mounted || _pops[id] != controller) return;
    final kept = widget.items.any((item) => item.id == id);
    final height = _boxHeight;
    setState(() {
      _pops.remove(id);
      _leaving.remove(id);
      if (kept) {
        _appears.remove(id)?.dispose();
        _appear(id);
      }
    });
    // The room held for the bubble that left closes on a spring.
    if (_boxHeight < height) _springFrom(_centresAt(_reflow.value), height);
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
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

  double get _leavingBottom => _leaving.values.fold(
    0,
    (bottom, (TaskBubbleView, Offset) leaving) => math.max(
      bottom,
      leaving.$2.dy + TaskBubbles.diameterOf(leaving.$1.daysWaiting) / 2,
    ),
  );

  /// The bubble of [item] centred on [centre] as its pop and appear
  /// animations leave it, adding its burst to [bursts] while it flies.
  Widget _placed(
    TaskBubbleView item,
    Offset centre,
    bool reduced,
    List<_Burst> bursts,
  ) {
    final diameter = TaskBubbles.diameterOf(item.daysWaiting);
    final pop = _pops[item.id];
    final popT = pop == null
        ? 0.0
        : (reduced ? pop.value : AppMotion.bubblePopCurve.transform(pop.value));
    final look = _PopLook.at(popT, reduced: reduced);
    if (look.burst case final burst?) {
      bursts.add(_Burst(centre, diameter, burst));
    }
    final appear = _appears[item.id]?.value ?? 1;
    return Positioned(
      key: ValueKey(item.id),
      left: centre.dx - diameter / 2,
      top: centre.dy - diameter / 2,
      width: diameter,
      height: diameter,
      child: IgnorePointer(
        ignoring: pop != null,
        child: ExcludeSemantics(
          excluding: pop != null,
          child: Opacity(
            opacity: (look.opacity * appear).clamp(0.0, 1.0),
            child: Transform.scale(
              scale:
                  look.scale *
                  (reduced
                      ? 1
                      : lerpDouble(AppMotion.popFromScale, 1, appear)!),
              child: _Bubble(
                item: item,
                diameter: diameter,
                onTap: widget.onPop == null ? null : () => _pop(item.id),
              ),
            ),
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
    if (cannotFit || (widget.items.isEmpty && _leaving.isEmpty)) return caption;

    final reduced = AccessibilityPreferences.reduceMotionOf(context);
    final colors = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([
            _reflow,
            ..._pops.values,
            ..._appears.values,
          ]),
          builder: (context, _) {
            final centres = _centresAt(_reflow.value);
            final bursts = <_Burst>[];
            final bubbles = <Widget>[];
            for (final item in widget.items) {
              final centre = centres[item.id];
              if (centre == null) continue;
              bubbles.add(_placed(item, centre, reduced, bursts));
            }
            for (final (item, centre) in _leaving.values) {
              bubbles.add(_placed(item, centre, reduced, bursts));
            }
            return SizedBox(
              width: widget.width,
              height: _boxHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ...bubbles,
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _BurstPainter(
                          bursts: bursts,
                          color: colors.ember,
                        ),
                      ),
                    ),
                  ),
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

/// How a bubble looks at a point `t` of its pop: it swells to [_swellScale],
/// then bursts to [_burstScale] while it fades, and its particles fly from
/// [_swellEnd] to the end. Reduced, it only fades.
class _PopLook {
  const new(this.scale, this.opacity, this.burst);

  factory at(double t, {required bool reduced}) {
    if (t == 0) return const _PopLook(1, 1, null);
    if (reduced) return _PopLook(1, 1 - t, null);
    if (t <= _swellEnd) {
      return _PopLook(lerpDouble(1, _swellScale, t / _swellEnd)!, 1, null);
    }
    final burst = ((t - _swellEnd) / (_burstEnd - _swellEnd)).clamp(0.0, 1.0);
    return _PopLook(
      lerpDouble(_swellScale, _burstScale, burst)!,
      1 - burst,
      ((t - _swellEnd) / (1 - _swellEnd)).clamp(0.0, 1.0),
    );
  }

  final double scale;
  final double opacity;

  /// How far the particles have flown, from 0 to 1, or null with no burst.
  final double? burst;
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

@immutable
class _Burst {
  const new(this.centre, this.diameter, this.progress);

  final Offset centre;
  final double diameter;
  final double progress;

  @override
  bool operator ==(Object other) =>
      other is _Burst &&
      other.centre == centre &&
      other.diameter == diameter &&
      other.progress == progress;

  @override
  int get hashCode => Object.hash(centre, diameter, progress);
}

/// Draws the particles of every bubble that is bursting: 16 ember dots that
/// fly out from its rim and shrink to nothing.
class _BurstPainter extends CustomPainter {
  new({required this.bursts, required this.color});

  final List<_Burst> bursts;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final burst in bursts) {
      final rim = burst.diameter / 2;
      final travel = _particleTravel * burst.diameter * burst.progress;
      final radius = _particleRadius * burst.diameter * (1 - burst.progress);
      if (radius <= 0) continue;
      for (var i = 0; i < _burstAngles.length; i++) {
        final angle = _burstAngles[i];
        final distance = rim + travel * _burstReach[i];
        canvas.drawCircle(
          burst.centre + Offset(math.cos(angle), math.sin(angle)) * distance,
          radius,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      color != oldDelegate.color || !listEquals(bursts, oldDelegate.bursts);
}
