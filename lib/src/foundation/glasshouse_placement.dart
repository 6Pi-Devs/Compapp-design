import 'dart:ui' show Rect;

import 'package:compapp_design/src/models/glasshouse_room_kind.dart';
import 'package:flutter/foundation.dart';

/// Where the plan puts one room: its [floor] in plan units, the room's
/// [kind], and the [row] of its strip it sits in (0 is the row next to the
/// hall).
@immutable
class GlasshousePlacement {
  const new({
    required this.roomId,
    required this.kind,
    required this.floor,
    required this.row,
  });

  final String roomId;
  final GlasshouseRoomKind kind;
  final Rect floor;
  final int row;

  @override
  bool operator ==(Object other) =>
      other is GlasshousePlacement &&
      other.roomId == roomId &&
      other.kind == kind &&
      other.floor == floor &&
      other.row == row;

  @override
  int get hashCode => Object.hash(roomId, kind, floor, row);

  @override
  String toString() => 'GlasshousePlacement($roomId, $kind, $floor, row $row)';
}
