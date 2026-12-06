import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:compapp_design/src/foundation/glasshouse_placement.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/models/glasshouse_room.dart';
import 'package:compapp_design/src/models/glasshouse_room_kind.dart';
import 'package:flutter/foundation.dart';

/// The plan of the Glasshouse: a floor rectangle per room, in plan units of
/// the artboards, packed in strips by room kind.
///
/// The API has no room geometry, so the plan is generated from the kinds and
/// the order of the rooms alone (lists in, rectangles out, no widgets):
///
/// - Bedrooms go in the back strip and every other kind in the front strip,
///   with a hall between the two, as on the Dashboard artboard.
/// - A strip is filled in the order of the rooms, left to right, in rows no
///   wider than [maxRowWidth]. A room that does not fit starts the next row:
///   bedroom rows grow towards the back, common rows towards the front, so a
///   new row never moves the rows already there.
/// - Each kind has one size ([widthOf], [bedroomDepth], [commonDepth]), and
///   neighbouring rooms are [wall] apart.
///
/// So where a room goes depends only on the rooms before it in its own strip:
///
/// - Same rooms in the same order: the same plan.
/// - Appending a room never moves or resizes a room that was there. Only the
///   hall and [bounds] can grow.
/// - Archived rooms are left out by the app and the gap closes: archiving a
///   room moves only the rooms that come after it in its own strip, and the
///   other strip does not move. Keeping the gap would leave a hole in the
///   house for good, and archiving is a rare, deliberate change.
/// - Changing the kind of a room moves it to the other strip or resizes it,
///   as if it were archived and added back in its place.
///
/// The plan is only as stable as the order the app passes: see
/// `GlasshouseView` for the order the app must guarantee.
@immutable
class GlasshousePlan {
  const new _({
    required this.rooms,
    required this.hall,
    required this.bounds,
    required this.crowded,
  });

  /// Packs [rooms], in the order given, into a plan. The room ids must be
  /// unique.
  factory pack(List<GlasshouseRoom> rooms) {
    assert(
      rooms.map((room) => room.id).toSet().length == rooms.length,
      'Room ids must be unique',
    );
    if (rooms.isEmpty) return empty;
    final placements = <GlasshousePlacement>[];
    final rows = {for (final strip in _Strip.values) strip: 0};
    final cursors = {for (final strip in _Strip.values) strip: 0.0};
    var widest = 0.0;
    for (final room in rooms) {
      final strip = _Strip.of(room.kind);
      final width = widthOf(room.kind);
      var row = rows[strip]!;
      var left = cursors[strip]!;
      if (left > 0 && left + width > maxRowWidth) {
        row += 1;
        left = 0;
      }
      final floor = Rect.fromLTWH(left, strip.top(row), width, strip.depth);
      placements.add(
        GlasshousePlacement(
          roomId: room.id,
          kind: room.kind,
          floor: floor,
          row: row,
        ),
      );
      rows[strip] = row;
      cursors[strip] = floor.right + wall;
      widest = math.max(widest, floor.right);
    }
    final hall = Rect.fromLTWH(0, bedroomDepth + wall, widest, hallDepth);
    var bounds = hall;
    for (final placement in placements) {
      bounds = bounds.expandToInclude(placement.floor);
    }
    return GlasshousePlan._(
      rooms: List.unmodifiable(placements),
      hall: hall,
      bounds: bounds,
      crowded: rooms.length > maxDrawnRooms,
    );
  }

  /// The plan of no rooms: nothing to draw.
  static const empty = GlasshousePlan._(
    rooms: [],
    hall: null,
    bounds: Rect.zero,
    crowded: false,
  );

  /// The widest a row of rooms grows: four bedrooms or three common rooms,
  /// about the 210 units of the artboard house.
  static const double maxRowWidth = 220;

  /// The gap between two neighbouring floors, where a partition stands.
  static const double wall = 3;

  /// How deep a bedroom is, from the hall to the back.
  static const double bedroomDepth = 77;

  /// How deep a common room is, from the hall to the front.
  static const double commonDepth = 83;

  /// How deep the hall between the two strips is.
  static const double hallDepth = 21;

  /// Above this many rooms the house is [crowded]. Twelve rooms make at most
  /// three rows in a strip, which still reads on a 360 px phone.
  static const int maxDrawnRooms = 12;

  /// Every room, in the order it was packed.
  final List<GlasshousePlacement> rooms;

  /// The hall between the two strips, as wide as the widest row, or null when
  /// there are no rooms.
  final Rect? hall;

  /// The smallest rect that holds every floor and the hall.
  final Rect bounds;

  /// Whether the home has more rooms than the house draws legibly on a phone
  /// ([maxDrawnRooms]). The plan still places every room; the organism shows
  /// its fallback (the room chips and the orbs) instead of the house.
  final bool crowded;

  /// How wide a room of [kind] is, along its row.
  static double widthOf(GlasshouseRoomKind kind) => switch (kind) {
    GlasshouseRoomKind.bedroom => 52,
    GlasshouseRoomKind.bathroom => 47,
    GlasshouseRoomKind.kitchen => 77,
    GlasshouseRoomKind.livingRoom => 67,
    GlasshouseRoomKind.other => 57,
  };

  /// The placement of the room [roomId], or null when the plan has no such
  /// room.
  GlasshousePlacement? placementOf(String roomId) {
    for (final placement in rooms) {
      if (placement.roomId == roomId) return placement;
    }
    return null;
  }

  /// The id of the room drawn at the screen [point] under [projection], or
  /// null when [point] is on no room (the hall, the walls, the page around).
  ///
  /// It is arithmetic, no path is built: the point is turned back into the
  /// plan by [IsometricProjection.unproject] at every height from the floor
  /// to [reach] (the top of what stands in a room, such as its partitions),
  /// which is a short line from the back of the plan to the front. A room is
  /// hit when its floor crosses that line, and the room in front wins, since
  /// it is drawn over the ones behind.
  String? roomAt(
    Offset point,
    IsometricProjection projection, {
    required double reach,
  }) {
    final floor = projection.unproject(point);
    String? hit;
    var front = double.negativeInfinity;
    for (final placement in rooms) {
      final rect = placement.floor;
      // At height h the point lies on the plan at floor + (h, h).
      final enter = math.max(
        0,
        math.max(rect.left - floor.dx, rect.top - floor.dy),
      );
      final leave = math.min(
        reach,
        math.min(rect.right - floor.dx, rect.bottom - floor.dy),
      );
      if (enter > leave || leave <= front) continue;
      hit = placement.roomId;
      front = leave;
    }
    return hit;
  }

  @override
  bool operator ==(Object other) =>
      other is GlasshousePlan &&
      listEquals(other.rooms, rooms) &&
      other.hall == hall &&
      other.bounds == bounds &&
      other.crowded == crowded;

  @override
  int get hashCode => Object.hash(Object.hashAll(rooms), hall, bounds, crowded);
}

/// The two strips of the house, either side of the hall.
enum _Strip {
  /// Bedrooms, from y 0 towards the back (negative y), row by row.
  bedrooms,

  /// Every other kind, from past the hall towards the front.
  commons;

  static _Strip of(GlasshouseRoomKind kind) =>
      kind == GlasshouseRoomKind.bedroom ? bedrooms : commons;

  double get depth => switch (this) {
    bedrooms => GlasshousePlan.bedroomDepth,
    commons => GlasshousePlan.commonDepth,
  };

  /// The top edge (the smallest y) of row [row] of this strip.
  double top(int row) => switch (this) {
    bedrooms => -row * (GlasshousePlan.bedroomDepth + GlasshousePlan.wall),
    commons =>
      GlasshousePlan.bedroomDepth +
          GlasshousePlan.hallDepth +
          2 * GlasshousePlan.wall +
          row * (GlasshousePlan.commonDepth + GlasshousePlan.wall),
  };
}
