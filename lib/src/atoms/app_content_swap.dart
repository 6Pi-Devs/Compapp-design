import 'package:compapp_design/src/foundation/transition_child.dart';
import 'package:compapp_design/src/foundation/transition_run.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows one content at a time, such as a skeleton and then what it stood in
/// for: when the key (or the type) of [child] changes, the old child fades out
/// under the new one, which fades in (`motion.content-swap`, a shorter fade
/// under reduce motion). A child with the same key is updated in place, and the
/// first build does not animate.
///
/// It is always the size of the current child, from the first frame of a swap,
/// so what follows takes its place at once. The old child takes no taps or
/// focus and is hidden from screen readers. For boxes, not slivers.
class AppContentSwap extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<AppContentSwap> createState() => _AppContentSwapState();
}

class _Content {
  new(this.child, this.opacity);

  final Key key = UniqueKey();
  Widget child;
  Animation<double> opacity;
}

class _AppContentSwapState extends State<AppContentSwap>
    with SingleTickerProviderStateMixin, TransitionRun {
  /// The contents on screen, the current one last.
  late List<_Content> _contents = [
    _Content(widget.child, kAlwaysCompleteAnimation),
  ];

  @override
  void didUpdateWidget(AppContentSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = _contents.last;
    if (Widget.canUpdate(current.child, widget.child)) {
      current.child = widget.child;
      return;
    }
    final next = _contents.firstWhere(
      (content) => Widget.canUpdate(content.child, widget.child),
      orElse: () => _Content(widget.child, kAlwaysDismissedAnimation),
    )..child = widget.child;
    _contents = [
      for (final content in _contents)
        if (content != next) content,
      next,
    ];
    for (final content in _contents) {
      content.opacity = progress.drive(
        Tween(begin: content.opacity.value, end: content == next ? 1 : 0),
      );
    }
    run(
      duration: AppMotion.contentSwap,
      curve: AppMotion.contentSwapCurve,
      reduced: AppMotion.contentSwapReduced,
    );
  }

  @override
  void onRunEnd() => setState(() {
    _contents = [_contents.last..opacity = kAlwaysCompleteAnimation];
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        for (final content in _contents)
          TransitionChild(
            key: content.key,
            leaving: content != _contents.last,
            opacity: content.opacity,
            child: _Slot(
              takesSpace: content == _contents.last,
              textDirection: Directionality.of(context),
              child: content.child,
            ),
          ),
      ],
    );
  }
}

/// Lays out its child as if it were not there. Without [takesSpace] it reports
/// the smallest size it may have and the child hangs from its top start corner,
/// so an old content never sizes the swap.
class _Slot extends SingleChildRenderObjectWidget {
  const new({
    required this.takesSpace,
    required this.textDirection,
    required super.child,
  });

  final bool takesSpace;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSlot(takesSpace, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderSlot renderObject) {
    renderObject
      ..takesSpace = takesSpace
      ..textDirection = textDirection;
  }
}

class _RenderSlot extends RenderShiftedBox {
  new(this._takesSpace, this._textDirection) : super(null);

  bool _takesSpace;
  bool get takesSpace => _takesSpace;
  set takesSpace(bool value) {
    if (value == _takesSpace) return;
    _takesSpace = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _takesSpace ? super.computeMinIntrinsicWidth(height) : 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _takesSpace ? super.computeMaxIntrinsicWidth(height) : 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _takesSpace ? super.computeMinIntrinsicHeight(width) : 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _takesSpace ? super.computeMaxIntrinsicHeight(width) : 0;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _takesSpace ? super.computeDistanceToActualBaseline(baseline) : null;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _takesSpace ? child!.getDryBaseline(constraints, baseline) : null;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _takesSpace ? child!.getDryLayout(constraints) : constraints.smallest;

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    size = _takesSpace ? child.size : constraints.smallest;
    (child.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.ltr ? 0 : size.width - child.size.width,
      0,
    );
  }
}
