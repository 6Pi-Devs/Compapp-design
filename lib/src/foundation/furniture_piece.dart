import 'dart:ui' show Offset, Rect;

import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:flutter/foundation.dart';

/// One piece of furniture of a room preset: what it is ([kind]) and its
/// [box], whose plan is relative to the top-left corner of the room's floor.
@immutable
class FurniturePiece {
  const new(this.kind, this.box);

  final FurnitureKind kind;
  final IsometricBox box;

  /// The box of this piece in a room whose floor is [floor], in plan units.
  IsometricBox placedIn(Rect floor) => IsometricBox(
    plan: box.plan.shift(Offset(floor.left, floor.top)),
    base: box.base,
    height: box.height,
  );
}
