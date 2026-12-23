import 'package:flutter/widgets.dart';

/// Marks a row of a list that keeps removed rows to animate them out.
///
/// A row that leaves on its own, as a swipe does, says so with [leftOf] before
/// the list drops it, so the list does not build it again.
class ListRowScope extends InheritedWidget {
  const new({required this.onLeft, required super.child, super.key});

  final VoidCallback onLeft;

  /// Tells the nearest list, if any, that the row of [context] has left.
  static void leftOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ListRowScope>()?.onLeft();

  @override
  bool updateShouldNotify(ListRowScope oldWidget) => false;
}
