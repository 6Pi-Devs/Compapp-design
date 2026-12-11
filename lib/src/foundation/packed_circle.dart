import 'package:flutter/foundation.dart';

/// A circle of a `CirclePacking` at a moment: its centre ([x], [y], from the
/// top left of the box) and its [diameter].
@immutable
class PackedCircle {
  const new(this.id, this.x, this.y, this.diameter);

  final String id;
  final double x;
  final double y;
  final double diameter;

  double get radius => diameter / 2;

  @override
  bool operator ==(Object other) =>
      other is PackedCircle &&
      other.id == id &&
      other.x == x &&
      other.y == y &&
      other.diameter == diameter;

  @override
  int get hashCode => Object.hash(id, x, y, diameter);

  @override
  String toString() => 'PackedCircle($id, $x, $y, d: $diameter)';
}
