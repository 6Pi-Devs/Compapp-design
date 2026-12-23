import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/height_factor.dart';
import 'package:compapp_design/src/foundation/list_row_scope.dart';
import 'package:compapp_design/src/foundation/moving_sliver_list.dart';
import 'package:compapp_design/src/foundation/render_moving_sliver_list.dart';
import 'package:compapp_design/src/foundation/transition_child.dart';
import 'package:compapp_design/src/foundation/transition_run.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A vertical sliver of rows that animates its changes (`motion.row-change`):
/// a new row fades and grows in, a removed one fades and shrinks out, and the
/// others move to their new place. Rows are built lazily, the first build does
/// not animate, and a change during another continues from where every row is.
///
/// [idOf] tells rows apart: it must be stable and unique in [items]. A row
/// keeps its state while its id stays. A row whose id stays but whose item
/// changed is only rebuilt. A removed row keeps its last item until it is
/// gone, takes no taps or focus and is hidden from screen readers.
///
/// A row that is not built is not seen: when it goes, or one is added above
/// the built ones, nothing moves on the screen.
///
/// A row that left by itself, as a swiped `ShoppingRow` does, is not built
/// again: only the room it still takes, its gap, closes (at once under reduce
/// motion), and an item with its id that returns gets a new row.
///
/// Under reduce motion nothing moves or grows: new rows fade in at their full
/// height, removed ones fade out in place and then the rest jump. The gap
/// between rows belongs inside the row, so it opens and closes with it.
class AppListTransition<T> extends StatefulWidget {
  const new({
    required this.items,
    required this.idOf,
    required this.itemBuilder,
    super.key,
  });

  /// How many new rows of one change grow in, the first ones. The rest fade in
  /// at their full height: a row of no height takes no room, so the list would
  /// build them all at once.
  static const int maxGrowingRows = 20;

  final List<T> items;
  final Object Function(T item) idOf;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  State<AppListTransition<T>> createState() => _AppListTransitionState<T>();
}

class _Row<T> {
  new(this.id, this.item);

  final Object id;
  T item;
  bool leaving = false;

  /// The height, at a factor of 1, of a row that left by itself. Set for the
  /// frame in which the items can drop it.
  double? left;

  /// The empty room a leaving row that left by itself closes.
  double? gap;

  Animation<double> opacity = kAlwaysCompleteAnimation;
  Animation<double> height = kAlwaysCompleteAnimation;
}

class _AppListTransitionState<T> extends State<AppListTransition<T>>
    with SingleTickerProviderStateMixin, TransitionRun {
  /// The rows on screen: those of the items and, among them, the leaving ones.
  List<_Row<T>> _rows = [];
  final Map<Object, int> _indexes = {};

  /// How many rows that are not leaving come before each one.
  final List<int> _semanticIndexes = [];

  @override
  void initState() {
    super.initState();
    _show([for (final item in widget.items) _Row(widget.idOf(item), item)]);
  }

  @override
  void didUpdateWidget(AppListTransition<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = [for (final item in widget.items) widget.idOf(item)];
    final live = [
      for (final row in _rows)
        if (!row.leaving) row,
    ];
    if (listEquals(ids, [for (final row in live) row.id])) {
      for (final (index, row) in live.indexed) {
        row.item = widget.items[index];
      }
      return;
    }
    _change(ids);
  }

  void _show(List<_Row<T>> rows) {
    _rows = rows;
    _indexes.clear();
    _semanticIndexes.clear();
    var live = 0;
    for (final (index, row) in rows.indexed) {
      _indexes[row.id] = index;
      _semanticIndexes.add(live);
      if (!row.leaving) live++;
    }
    assert(_indexes.length == rows.length, 'Two rows have the same id');
  }

  RenderMovingSliverList get _list =>
      context.findRenderObject()! as RenderMovingSliverList;

  void _change(List<Object> ids) {
    final reduced = AccessibilityPreferences.reduceMotionOf(context);
    final list = _list;
    final staying = ids.toSet();
    final leaving = _leavingAfter(staying, list.builtRange, reduced: reduced);

    var growing = 0;
    final rows = <_Row<T>>[...?leaving[null]];
    for (final (index, id) in ids.indexed) {
      final item = widget.items[index];
      final known = _indexes[id];
      final _Row<T> row;
      if (known != null && _rows[known].gap == null) {
        row = _rows[known]..item = item;
      } else {
        row = _Row(id, item)..opacity = kAlwaysDismissedAnimation;
        if (growing < AppListTransition.maxGrowingRows) {
          growing++;
          row.height = kAlwaysDismissedAnimation;
        }
      }
      rows
        ..add(row..leaving = false)
        ..addAll(leaving[id] ?? const []);
    }
    for (final row in rows) {
      final target = row.leaving ? 0.0 : 1.0;
      row
        ..opacity = _towards(target, row.opacity)
        ..height = reduced
            ? kAlwaysCompleteAnimation
            : _towards(target, row.height);
    }

    list.captureOffsets(moves: !reduced);
    _show(rows);
    run(
      duration: AppMotion.rowChange,
      curve: AppMotion.rowChangeCurve,
      reduced: AppMotion.rowChangeReduced,
    );
  }

  /// The rows that are leaving, by the id of the row they follow (null at the
  /// start): the nearest one before them that stays. A row that is not built
  /// is not seen, so it goes at once, and so does one that left by itself when
  /// [reduced], as nothing of it is left to fade.
  Map<Object?, List<_Row<T>>> _leavingAfter(
    Set<Object> staying,
    (int, int)? built, {
    required bool reduced,
  }) {
    final leaving = <Object?, List<_Row<T>>>{};
    Object? previous;
    for (final (index, row) in _rows.indexed) {
      if (staying.contains(row.id)) {
        previous = row.id;
      } else if (row.leaving ||
          (built != null && index >= built.$1 && index <= built.$2)) {
        if (reduced && row.left != null) continue;
        row
          ..leaving = true
          ..gap ??= row.left;
        (leaving[previous] ??= []).add(row);
      }
    }
    return leaving;
  }

  Animation<double> _towards(double target, Animation<double> current) =>
      current.value == target
      ? AlwaysStoppedAnimation(target)
      : progress.drive(Tween(begin: current.value, end: target));

  @override
  void onRunEnd() {
    _list.captureOffsets(moves: false);
    setState(
      () => _show([
        for (final row in _rows)
          if (!row.leaving)
            row
              ..opacity = kAlwaysCompleteAnimation
              ..height = kAlwaysCompleteAnimation,
      ]),
    );
  }

  /// Something in [row] has left by itself and must not be built again if the
  /// row goes, or now if it is already going. What is left of it is the height
  /// of [rowContext].
  void _onRowLeft(_Row<T> row, BuildContext rowContext) {
    final height = rowContext.size!.height;
    if (row.leaving) {
      setState(() => row.gap = height);
      return;
    }
    row.left = height;
    // An item that stays, such as a section that lost one of its rows, is
    // animated as any other when it goes later.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.left = null);
  }

  Widget _buildRow(BuildContext context, int index) {
    final row = _rows[index];
    return TransitionChild(
      key: ValueKey(row.id),
      leaving: row.leaving,
      opacity: row.opacity,
      child: HeightFactor(
        factor: row.height,
        child: IndexedSemantics(
          index: _semanticIndexes[index],
          child: switch (row.gap) {
            final gap? => SizedBox(height: gap),
            null => Builder(
              builder: (rowContext) => ListRowScope(
                onLeft: () => _onRowLeft(row, rowContext),
                child: widget.itemBuilder(context, row.item),
              ),
            ),
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MovingSliverList(
      progress: progress,
      delegate: SliverChildBuilderDelegate(
        _buildRow,
        childCount: _rows.length,
        findChildIndexCallback: (key) =>
            _indexes[(key as ValueKey<Object>).value],
        addSemanticIndexes: false,
      ),
    );
  }
}
