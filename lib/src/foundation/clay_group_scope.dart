import 'package:flutter/widgets.dart';

/// Marks a subtree that already sits on one Clay surface: a group of rows,
/// such as the "Your details" card of the Account artboard, `AppClay`, or the
/// card of an organism.
///
/// A reading row is a Clay surface of its own when it stands alone in a list
/// (Tasks, Calendar). Inside a group it paints no surface and no padding of its
/// own, so the group owns both and Clay is never stacked on Clay.
class ClayGroupScope extends InheritedWidget {
  const new({required super.child, super.key});

  /// Whether [context] sits inside a Clay group.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClayGroupScope>() != null;

  @override
  bool updateShouldNotify(ClayGroupScope oldWidget) => false;
}
