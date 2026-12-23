import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// The render object of `MovingSliverList`.
class RenderMovingSliverList extends RenderSliverList {
  new({required super.childManager, required this._progress});

  Animation<double> _progress;
  Animation<double> get progress => _progress;
  set progress(Animation<double> value) {
    if (value == _progress) return;
    if (attached) {
      _progress.removeListener(_tick);
      value.addListener(_tick);
    }
    _progress = value;
    markNeedsPaint();
  }

  /// Where each row was laid out and drawn before a change, in scroll offsets
  /// and in the old order, until the change is laid out.
  Map<RenderBox, ({double laidOut, double drawn})>? _captured;
  bool _moves = false;
  bool _anchors = false;

  /// How far each row starts from its place in the current run.
  Map<RenderBox, double> _shifts = const {};

  /// The index of the first and the last built row, or null when there is
  /// none.
  (int, int)? get builtRange =>
      firstChild == null ? null : (indexOf(firstChild!), indexOf(lastChild!));

  /// Keeps where every built row is, for the next layout. Call it before the
  /// rows and [progress] change.
  ///
  /// When [moves], each row starts from where it is drawn now. Either way a
  /// change above the first built row, which nobody sees, does not scroll the
  /// rows below it.
  void captureOffsets({required bool moves}) {
    final offsets = <RenderBox, ({double laidOut, double drawn})>{};
    for (var row = firstChild; row != null; row = childAfter(row)) {
      if (childScrollOffset(row) case final offset?) {
        offsets[row] = (laidOut: offset, drawn: offset + _shiftOf(row));
      }
    }
    _captured = offsets;
    _moves = moves;
    _anchors = firstChild != null && indexOf(firstChild!) > 0;
    markNeedsLayout();
  }

  double _shiftOf(RenderBox row) => (_shifts[row] ?? 0) * (1 - _progress.value);

  void _tick() {
    if (_shifts.isEmpty) return;
    if (_progress.isCompleted) {
      _shifts = const {};
      markNeedsLayout();
    } else {
      markNeedsPaint();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_tick);
  }

  @override
  void detach() {
    _progress.removeListener(_tick);
    super.detach();
  }

  @override
  void performLayout() {
    if (_anchors) _anchor();
    final first = firstChild;
    if (first != null &&
        indexOf(first) == 0 &&
        (childScrollOffset(first) ?? 0) > 0) {
      // Every row above is gone, so the first one is the start of the list.
      geometry = SliverGeometry(
        scrollOffsetCorrection: -childScrollOffset(first)!,
      );
      _parentDataOf(first).layoutOffset = 0;
    } else {
      super.performLayout();
    }

    final captured = _captured;
    if (geometry!.scrollOffsetCorrection case final correction?) {
      // The viewport moves by the correction and lays out again: the rows
      // stay where they are on the screen.
      _captured = captured?.map(
        (row, offset) => MapEntry(row, (
          laidOut: offset.laidOut + correction,
          drawn: offset.drawn + correction,
        )),
      );
      return;
    }
    if (captured != null) {
      _captured = null;
      _shifts = {
        if (_moves && !_progress.isCompleted)
          for (var row = firstChild; row != null; row = childAfter(row))
            if (captured[row]?.drawn case final from?
                when from != childScrollOffset(row))
              row: from - childScrollOffset(row)!,
      };
    }
    if (_shifts.isNotEmpty) {
      geometry = geometry!.copyWith(hasVisualOverflow: true);
    }
  }

  /// Puts the first row that was already built back at its own offset, where
  /// [RenderSliverList] would give it the offset of the row that had its
  /// index. The rows before it are new: without an offset they are built again
  /// from there up, if they show.
  void _anchor() {
    _anchors = false;
    final captured = _captured!;
    final first = captured.keys
        .where((row) => row.parent == this && paintsChild(row))
        .firstOrNull;
    final before = <RenderBox>[];
    var row = firstChild;
    while (row != null && !captured.containsKey(row)) {
      before.add(row);
      row = childAfter(row);
    }
    if (row == null) return;
    if (row != first) {
      _freeMovedToStart();
      return;
    }
    for (final leading in before) {
      _parentDataOf(leading).layoutOffset = null;
    }
    _parentDataOf(row).layoutOffset = captured[row]!.laidOut;
  }

  /// A row that moved to the start of the list is given the offset 0 at once,
  /// and [RenderSliverList] would lay out the rest from there instead of from
  /// where the built rows are.
  void _freeMovedToStart() {
    final start = firstChild!;
    if (indexOf(start) != 0) return;
    final next = childAfter(start);
    final offset = next != null && indexOf(next) == 1
        ? childScrollOffset(next)
        : null;
    _parentDataOf(start).layoutOffset = offset == null
        ? null
        : math.max(0, offset - paintExtentOf(start));
  }

  SliverMultiBoxAdaptorParentData _parentDataOf(RenderBox row) =>
      row.parentData! as SliverMultiBoxAdaptorParentData;

  @override
  double childMainAxisPosition(RenderBox child) =>
      super.childMainAxisPosition(child) + _shiftOf(child);
}
