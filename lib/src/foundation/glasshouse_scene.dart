import 'dart:ui' show Offset, Rect, Size;

import 'package:compapp_design/src/foundation/glasshouse_furniture.dart';
import 'package:compapp_design/src/foundation/glasshouse_placement.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene_box.dart';
import 'package:compapp_design/src/foundation/glasshouse_window.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/models/glasshouse_room_kind.dart';
import 'package:flutter/foundation.dart';

/// The static geometry of the Glasshouse, built from a [GlasshousePlan], in
/// plan units of the artboards: what the static layer draws, in the order it
/// draws it.
///
/// As on the Dashboard artboard, the house stands on a [slab]; two glass
/// walls ([leftWall], [backWall]) close its far sides, with [windows] on
/// their inner faces; the [floors] of the rooms and the [hall] lie on the
/// slab; and partitions, curbs and furniture stand on the floors ([boxes]).
///
/// The house is generated from the plan, so every home gets the same parts:
///
/// - The walls run along the far edges of the plan's bounds and the curbs
///   along the near ones.
/// - Every room has a partition with a doorway on its hall side, which for a
///   room in a farther row stands between it and the row in front. A room
///   and its neighbour in the row are parted by a partition the depth of a
///   bedroom, or part of the depth of a common room, which stays open plan.
/// - A room against the back wall has a bedroom window there; a common room
///   against the left wall has a sky window.
/// - Each room gets the furniture preset of its kind.
///
/// [boxes] are sorted back to front, so drawing them in order never paints a
/// box over a nearer one, for every plan the packer can produce.
@immutable
class GlasshouseScene {
  const new _({
    required this.slab,
    required this.leftWall,
    required this.backWall,
    required this.windows,
    required this.floors,
    required this.hall,
    required this.runner,
    required this.boxes,
    required this.glow,
    required this.bounds,
  });

  /// The scene of [plan]. A plan with no rooms has nothing to draw.
  factory of(GlasshousePlan plan) {
    final rooms = plan.rooms;
    final hall = plan.hall;
    if (rooms.isEmpty || hall == null) return empty;
    final edges = plan.bounds;
    final inner = edges.inflate(inset);
    const wall = GlasshousePlan.wall;

    final slab = IsometricBox(
      plan: inner.inflate(slabMargin),
      base: -slabDepth,
      height: slabDepth,
    );
    final leftWall = IsometricBox(
      plan: Rect.fromLTRB(
        inner.left - wall,
        inner.top - wall,
        inner.left,
        inner.bottom,
      ),
      height: wallHeight,
    );
    final backWall = IsometricBox(
      plan: Rect.fromLTRB(inner.left, inner.top - wall, inner.right, inner.top),
      height: wallHeight,
    );

    final windows = <GlasshouseWindow>[];
    final boxes = <GlasshouseSceneBox>[];
    for (final (index, room) in rooms.indexed) {
      final floor = room.floor;
      final bedroom = room.kind == GlasshouseRoomKind.bedroom;
      final next = _nextInRow(rooms, index);

      // The partition on the hall side, with its doorway.
      final (near, far) = bedroom
          ? (floor.bottom, floor.bottom + wall)
          : (floor.top - wall, floor.top);
      final from = floor.left == edges.left ? inner.left : floor.left;
      final to =
          next?.floor.left ??
          (floor.right == edges.right ? inner.right : floor.right);
      final door = floor.left + floor.width * doorAt;
      for (final (left, right) in [(from, door), (door + doorWidth, to)]) {
        if (right <= left) continue;
        boxes.add(
          GlasshouseSceneBox(
            IsometricBox(
              plan: Rect.fromLTRB(left, near, right, far),
              height: partitionHeight,
            ),
          ),
        );
      }

      // The partition to the next room of the row.
      if (next != null) {
        final top = floor.top == edges.top ? inner.top : floor.top;
        final bottom = bedroom
            ? floor.bottom
            : floor.top + floor.height * openPlanShare;
        boxes.add(
          GlasshouseSceneBox(
            IsometricBox(
              plan: Rect.fromLTRB(floor.right, top, next.floor.left, bottom),
              height: partitionHeight,
            ),
          ),
        );
      }

      if (floor.top == edges.top) {
        final margin = floor.width * (1 - windowShare) / 2;
        windows.add(
          GlasshouseWindow(
            roomId: room.roomId,
            from: Offset(floor.left + margin, inner.top),
            to: Offset(floor.right - margin, inner.top),
            sill: windowSill,
            head: windowHead,
            sky: false,
          ),
        );
      }
      if (!bedroom && floor.left == edges.left) {
        final margin = floor.height * (1 - windowShare) / 2;
        windows.add(
          GlasshouseWindow(
            roomId: room.roomId,
            from: Offset(inner.left, floor.top + margin),
            to: Offset(inner.left, floor.bottom - margin),
            sill: windowSill,
            head: windowHead,
            sky: true,
          ),
        );
      }

      for (final piece in GlasshouseFurniture.of(room.kind)) {
        boxes.add(
          GlasshouseSceneBox(piece.placedIn(floor), furniture: piece.kind),
        );
      }
    }

    boxes
      ..add(
        GlasshouseSceneBox(
          IsometricBox(
            plan: Rect.fromLTRB(
              inner.left,
              inner.bottom,
              inner.right + wall,
              inner.bottom + wall,
            ),
            height: curbHeight,
          ),
        ),
      )
      ..add(
        GlasshouseSceneBox(
          IsometricBox(
            plan: Rect.fromLTRB(
              inner.right,
              inner.top - wall,
              inner.right + wall,
              inner.bottom,
            ),
            height: curbHeight,
          ),
        ),
      );

    final runner = hall.width > 2 * runnerInset.dx
        ? Rect.fromLTRB(
            hall.left + runnerInset.dx,
            hall.top + runnerInset.dy,
            hall.right - runnerInset.dx,
            hall.bottom - runnerInset.dy,
          )
        : null;

    const unit = IsometricProjection();
    Rect? around(Rect? start, Iterable<Offset> points) {
      var bounds = start;
      for (final point in points) {
        final spot = Rect.fromPoints(point, point);
        bounds = bounds?.expandToInclude(spot) ?? spot;
      }
      return bounds;
    }

    final base = around(null, slab.faces(unit).expand((face) => face))!;
    final glow = Rect.fromCenter(
      center: base.center + Offset(0, base.height * glowDrop),
      width: base.width * glowWidth,
      height: base.height * glowHeight,
    );
    final bounds = around(base, [
      for (final box in [leftWall, backWall])
        for (final face in box.faces(unit)) ...face,
    ])!.expandToInclude(_reach(glow));

    return GlasshouseScene._(
      slab: slab,
      leftWall: leftWall,
      backWall: backWall,
      windows: List.unmodifiable(windows),
      floors: List.unmodifiable([for (final room in rooms) room.floor]),
      hall: hall,
      runner: runner,
      boxes: List.unmodifiable(backToFront(boxes)),
      glow: glow,
      bounds: bounds,
    );
  }

  /// The scene of no rooms: nothing to draw.
  static const empty = GlasshouseScene._(
    slab: null,
    leftWall: null,
    backWall: null,
    windows: [],
    floors: [],
    hall: null,
    runner: null,
    boxes: [],
    glow: Rect.zero,
    bounds: Rect.zero,
  );

  /// How far the walls stand outside the rooms: the margin between a floor
  /// and a wall.
  static const double inset = 1.5;

  /// How far the slab reaches past the walls, and how deep it is.
  static const double slabMargin = 5;
  static const double slabDepth = 8;

  /// How tall the glass walls, the partitions and the curbs are.
  static const double wallHeight = 34;
  static const double partitionHeight = 13;
  static const double curbHeight = 4;

  /// How wide a doorway is, and where along its room it starts, as a share
  /// of the width of the room.
  static const double doorWidth = 14;
  static const double doorAt = 0.35;

  /// How much of the depth of a common room the partition to its neighbour
  /// covers, from the hall: the rest stays open plan.
  static const double openPlanShare = 0.53;

  /// Where a window sits in its wall: from its sill up to its head, centred
  /// on its room and as wide as this share of the room.
  static const double windowSill = 11;
  static const double windowHead = 28;
  static const double windowShare = 0.6;

  /// The corners of a floor and of the runner.
  static const double floorRadius = 3;
  static const double runnerRadius = 5;

  /// How far the runner rug stays from the ends and the sides of the hall.
  static const Offset runnerInset = Offset(20, 5.5);

  /// The oval of the glow under the house, as shares of the slab on the
  /// screen: its width, its height, and how far below the centre it sits.
  static const double glowWidth = 0.91;
  static const double glowHeight = 0.79;
  static const double glowDrop = 0.1;

  /// How far the gradient of the glow reaches past its oval, as a share of
  /// its radii, where it fades out as a blur of the artboard would.
  static const double glowReach = 1.15;

  /// Where the gradient of the glow starts to fade, as a share of its reach.
  static const double glowCore = 0.55;

  /// The slab the house stands on, drawn first. Null when there is nothing
  /// to draw.
  final IsometricBox? slab;

  /// The glass walls along the far edges, the left one drawn first: its
  /// inner face is its side face, the back one's its front face.
  final IsometricBox? leftWall;
  final IsometricBox? backWall;

  /// The panes on the inner faces of the walls.
  final List<GlasshouseWindow> windows;

  /// The floor of every room, in the order of the plan, rounded by
  /// [floorRadius].
  final List<Rect> floors;

  /// The hall between the two strips, and the runner rug along it (null when
  /// the hall is too short for one).
  final Rect? hall;
  final Rect? runner;

  /// Partitions, curbs and furniture, back to front.
  final List<GlasshouseSceneBox> boxes;

  /// The oval of the glow under the house, in screen units of a projection
  /// of scale 1 whose origin is zero. Its gradient reaches [glowReach] times
  /// as far.
  final Rect glow;

  /// Everything the house draws under a projection of scale 1 whose origin
  /// is zero: the slab, the walls and the glow.
  final Rect bounds;

  /// Whether there is anything to draw.
  bool get isEmpty => slab == null;

  /// Width over height of [bounds], or 1 when there is nothing to draw.
  double get aspectRatio => isEmpty ? 1 : bounds.width / bounds.height;

  /// The projection that fits [bounds] in [size], centred, leaving [margin]
  /// on every side.
  IsometricProjection projectionFor(Size size, {double margin = 0}) =>
      IsometricProjection.fitting(bounds, size, margin: margin);

  /// [boxes] in an order where no box comes after a box that hides part of
  /// it: a box is drawn before every box it is behind and that overlaps it on
  /// the screen.
  ///
  /// Boxes stand on the floor without passing through each other, so one is
  /// behind another when it lies entirely on the far side of it along x or
  /// along y, or under it. Among the boxes that are free to go, the farthest
  /// (by the corner of its plan nearest the back) goes first, so the order
  /// is stable.
  @visibleForTesting
  static List<GlasshouseSceneBox> backToFront(List<GlasshouseSceneBox> boxes) {
    final count = boxes.length;
    final after = List.generate(count, (_) => <int>[]);
    final waiting = List.filled(count, 0);
    for (var a = 0; a < count; a++) {
      for (var b = 0; b < count; b++) {
        if (a == b) continue;
        final first = boxes[a].box;
        final second = boxes[b].box;
        if (overlapOnScreen(first, second) && isBehind(first, second)) {
          after[a].add(b);
          waiting[b]++;
        }
      }
    }
    double depth(int index) {
      final box = boxes[index].box;
      return box.plan.left + box.plan.top + box.base;
    }

    final ready = [
      for (var i = 0; i < count; i++)
        if (waiting[i] == 0) i,
    ];
    final order = <int>[];
    final placed = List.filled(count, false);
    while (order.length < count) {
      if (ready.isEmpty) {
        // Not reached for boxes that do not pass through each other; if it
        // were, the rest still go in the order of their depth.
        ready.addAll([
          for (var i = 0; i < count; i++)
            if (!placed[i]) i,
        ]);
      }
      var pick = 0;
      for (var i = 1; i < ready.length; i++) {
        final candidate = ready[i];
        final best = ready[pick];
        final nearer = depth(candidate).compareTo(depth(best));
        if (nearer < 0 || (nearer == 0 && candidate < best)) pick = i;
      }
      final index = ready.removeAt(pick);
      if (placed[index]) continue;
      placed[index] = true;
      order.add(index);
      for (final next in after[index]) {
        if (--waiting[next] == 0) ready.add(next);
      }
    }
    return [for (final index in order) boxes[index]];
  }

  /// Whether [a] lies entirely behind [b]: on the far side of it along x or
  /// y, or under it where their plans overlap.
  @visibleForTesting
  static bool isBehind(IsometricBox a, IsometricBox b) {
    const tolerance = 1e-9;
    if (a.plan.right <= b.plan.left + tolerance) return true;
    if (a.plan.bottom <= b.plan.top + tolerance) return true;
    final overlap = a.plan.intersect(b.plan);
    return overlap.width > tolerance &&
        overlap.height > tolerance &&
        a.base + a.height <= b.base + tolerance;
  }

  /// Whether the drawings of [a] and [b] can overlap on the screen: their
  /// bounding boxes there overlap by more than an edge.
  @visibleForTesting
  static bool overlapOnScreen(IsometricBox a, IsometricBox b) {
    const tolerance = 1e-9;
    final first = _screenBounds(a);
    final second = _screenBounds(b);
    return first.left < second.right - tolerance &&
        second.left < first.right - tolerance &&
        first.top < second.bottom - tolerance &&
        second.top < first.bottom - tolerance;
  }

  /// The bounds of [box] on the screen, across (x minus y) and down (half of
  /// x plus y, minus the height), up to the scale of the projection.
  static Rect _screenBounds(IsometricBox box) {
    final Rect(:left, :top, :right, :bottom) = box.plan;
    return Rect.fromLTRB(
      left - bottom,
      (left + top) / 2 - box.base - box.height,
      right - top,
      (right + bottom) / 2 - box.base,
    );
  }

  /// The room that follows [index] in its row, or null when it is the last
  /// one. The plan packs a strip left to right, so the next room of the same
  /// strip is the neighbour when it is in the same row.
  static GlasshousePlacement? _nextInRow(
    List<GlasshousePlacement> rooms,
    int index,
  ) {
    final room = rooms[index];
    final bedroom = room.kind == GlasshouseRoomKind.bedroom;
    for (final other in rooms.skip(index + 1)) {
      if ((other.kind == GlasshouseRoomKind.bedroom) != bedroom) continue;
      return other.row == room.row ? other : null;
    }
    return null;
  }

  static Rect _reach(Rect glow) => Rect.fromCenter(
    center: glow.center,
    width: glow.width * glowReach,
    height: glow.height * glowReach,
  );
}
