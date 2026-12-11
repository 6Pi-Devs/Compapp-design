import 'package:flutter/foundation.dart';

/// A circle to pack: a stable [id] that tells it apart across updates and its
/// [diameter] in the units of the box.
@immutable
class CirclePackingItem {
  const new(this.id, this.diameter);

  final String id;
  final double diameter;
}
