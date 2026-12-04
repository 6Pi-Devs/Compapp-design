import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/foundation/glasshouse_furniture.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene_box.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:flutter_test/flutter_test.dart';

const GlasshouseRoomKind _bedroom = GlasshouseRoomKind.bedroom;
const GlasshouseRoomKind _bathroom = GlasshouseRoomKind.bathroom;
const GlasshouseRoomKind _kitchen = GlasshouseRoomKind.kitchen;
const GlasshouseRoomKind _living = GlasshouseRoomKind.livingRoom;

/// The plan of rooms r0, r1, ... with the given kinds, in that order.
GlasshousePlan _plan(List<GlasshouseRoomKind> kinds) => GlasshousePlan.pack([
  for (final (index, kind) in kinds.indexed)
    GlasshouseRoom(
      room: RoomView(id: 'r$index', name: 'r$index'),
      kind: kind,
      semanticLabel: 'r$index',
    ),
]);

/// A seeded random home of [length] rooms, every kind equally likely.
List<GlasshouseRoomKind> _randomKinds(math.Random random, int length) => [
  for (var i = 0; i < length; i++)
    GlasshouseRoomKind.values[random.nextInt(GlasshouseRoomKind.values.length)],
];

const List<GlasshouseRoomKind> _reference = [
  _bedroom,
  _bedroom,
  _bedroom,
  _bathroom,
  _kitchen,
  _living,
];

/// Whether [b] lies entirely behind [a] on the far side along x or y, or under
/// it: written out again here so the order is checked against the geometry,
/// not against the sort's own helper.
bool _farther(IsometricBox b, IsometricBox a) =>
    b.plan.right <= a.plan.left ||
    b.plan.bottom <= a.plan.top ||
    (b.plan.overlaps(a.plan) && b.base + b.height <= a.base);

/// The bounds of the projected faces of [box], a hair smaller, so two
/// drawings that only touch do not count as overlapping.
Rect _drawn(IsometricBox box) {
  const unit = IsometricProjection();
  final points = box.faces(unit).expand((face) => face).toList();
  var rect = Rect.fromPoints(points.first, points.first);
  for (final point in points) {
    rect = rect.expandToInclude(Rect.fromPoints(point, point));
  }
  return rect.deflate(1e-6);
}

Iterable<IsometricBox> _structure(GlasshouseScene scene) => [
  for (final box in scene.boxes)
    if (box.furniture == null) box.box,
];

void main() {
  group('GlasshouseScene', () {
    test('a plan with no rooms has nothing to draw', () {
      final scene = GlasshouseScene.of(GlasshousePlan.empty);

      expect(scene.isEmpty, isTrue);
      expect(scene.boxes, isEmpty);
      expect(scene.floors, isEmpty);
      expect(scene.aspectRatio, 1);
    });

    test('builds the shell of the house around the bounds of the plan', () {
      final plan = _plan(_reference);
      final scene = GlasshouseScene.of(plan);
      // The plan of the artboard home is 197 by 187 (glasshouse_plan_test).
      expect(plan.bounds, const Rect.fromLTRB(0, 0, 197, 187));
      const inner = Rect.fromLTRB(-1.5, -1.5, 198.5, 188.5);

      expect(scene.slab!.plan, inner.inflate(GlasshouseScene.slabMargin));
      expect(scene.slab!.base, -GlasshouseScene.slabDepth);
      expect(
        scene.leftWall!.plan,
        Rect.fromLTRB(inner.left - 3, inner.top - 3, inner.left, inner.bottom),
      );
      expect(
        scene.backWall!.plan,
        Rect.fromLTRB(inner.left, inner.top - 3, inner.right, inner.top),
      );
      expect(scene.leftWall!.height, GlasshouseScene.wallHeight);
      expect(scene.backWall!.height, GlasshouseScene.wallHeight);
      final curbs = _structure(scene)
          .where((box) => box.height == GlasshouseScene.curbHeight)
          .toList();
      expect(
        curbs.map((box) => box.plan),
        unorderedEquals([
          Rect.fromLTRB(
            inner.left,
            inner.bottom,
            inner.right + 3,
            inner.bottom + 3,
          ),
          Rect.fromLTRB(
            inner.right,
            inner.top - 3,
            inner.right + 3,
            inner.bottom,
          ),
        ]),
      );
      expect(scene.floors, [for (final room in plan.rooms) room.floor]);
      expect(scene.hall, plan.hall);
      expect(scene.runner, const Rect.fromLTRB(20, 85.5, 177, 95.5));
    });

    test('puts a bedroom pane on the back wall and a sky pane on the left', () {
      final scene = GlasshouseScene.of(_plan(_reference));

      // The three bedrooms touch the back wall; the bathroom, the first
      // common room, touches the left one.
      expect(scene.windows.where((window) => !window.sky), hasLength(3));
      final bedroom = scene.windows.first;
      expect(bedroom.from, const Offset(10.4, -1.5));
      expect(bedroom.to, const Offset(41.6, -1.5));
      expect(bedroom.sill, GlasshouseScene.windowSill);
      expect(bedroom.head, GlasshouseScene.windowHead);
      final sky = scene.windows.singleWhere((window) => window.sky);
      expect(sky.from.dx, -1.5);
      expect(sky.to.dx, -1.5);
      expect(sky.from.dy, closeTo(104 + 83 * 0.2, 1e-9));
      expect(sky.to.dy, closeTo(187 - 83 * 0.2, 1e-9));
    });

    test('gives every room a partition with a doorway on its hall side', () {
      final plan = _plan(_reference);
      final scene = GlasshouseScene.of(plan);
      final partitions = _structure(scene)
          .where((box) => box.height == GlasshouseScene.partitionHeight)
          .toList();

      for (final room in plan.rooms) {
        final floor = room.floor;
        final band = room.kind == _bedroom
            ? (floor.bottom, floor.bottom + 3)
            : (floor.top - 3, floor.top);
        final hallSide = partitions
            .where((box) => (box.plan.top, box.plan.bottom) == band)
            .where(
              (box) =>
                  box.plan.left < floor.right && box.plan.right > floor.left,
            )
            .toList();
        final door = floor.left + floor.width * GlasshouseScene.doorAt;
        expect(
          hallSide.map((box) => box.plan.right),
          contains(door),
          reason: room.roomId,
        );
        expect(
          hallSide.map((box) => box.plan.left),
          contains(door + GlasshouseScene.doorWidth),
          reason: room.roomId,
        );
      }
    });

    test('parts neighbours in a row, a common room only near the hall', () {
      final scene = GlasshouseScene.of(_plan(_reference));
      final sides = _structure(scene)
          .where(
            (box) =>
                box.height == GlasshouseScene.partitionHeight &&
                box.plan.width == 3,
          )
          .map((box) => box.plan)
          .toList();

      expect(sides, [
        // Between the bedrooms, from the back wall to the hall.
        const Rect.fromLTRB(52, -1.5, 55, 77),
        const Rect.fromLTRB(107, -1.5, 110, 77),
        // Between the common rooms, from the hall over part of the depth.
        const Rect.fromLTRB(47, 104, 50, 104 + 83 * 0.53),
        const Rect.fromLTRB(127, 104, 130, 104 + 83 * 0.53),
      ]);
    });

    test('furnishes every room with the preset of its kind', () {
      final plan = _plan(_reference);
      final scene = GlasshouseScene.of(plan);
      final furniture = [
        for (final box in scene.boxes)
          if (box.furniture != null) box,
      ];

      final expected = [
        for (final room in plan.rooms)
          for (final piece in GlasshouseFurniture.of(room.kind))
            GlasshouseSceneBox(
              piece.placedIn(room.floor),
              furniture: piece.kind,
            ),
      ];
      expect(furniture, unorderedEquals(expected));
    });

    test('sorts a box behind a long partition before it', () {
      // The key of the farthest corner alone would draw the bed after the
      // partition, over its far end.
      const partition = GlasshouseSceneBox(
        IsometricBox(plan: Rect.fromLTRB(0, 101, 210, 104), height: 13),
      );
      const bed = GlasshouseSceneBox(
        IsometricBox(plan: Rect.fromLTRB(80, 50, 110, 90), height: 7),
        furniture: FurnitureKind.bed,
      );

      expect(GlasshouseScene.backToFront([partition, bed]), [bed, partition]);
      expect(GlasshouseScene.backToFront([bed, partition]), [bed, partition]);
    });

    test('sorts a box resting on another after it', () {
      final bed = GlasshouseFurniture.bedroom.first;
      final pillow = GlasshouseFurniture.bedroom.last;
      final boxes = [
        GlasshouseSceneBox(pillow.box, furniture: pillow.kind),
        GlasshouseSceneBox(bed.box, furniture: bed.kind),
      ];

      expect(GlasshouseScene.backToFront(boxes).map((box) => box.furniture), [
        FurnitureKind.bed,
        FurnitureKind.pillow,
      ]);
    });

    test('draws no box over a nearer one, for every plan up to 30 rooms', () {
      final random = math.Random(72);
      for (var length = 1; length <= 30; length++) {
        for (var sample = 0; sample < 12; sample++) {
          final scene = GlasshouseScene.of(_plan(_randomKinds(random, length)));
          final boxes = scene.boxes.map((box) => box.box).toList();
          final drawn = boxes.map(_drawn).toList();
          for (var i = 0; i < boxes.length; i++) {
            for (var j = i + 1; j < boxes.length; j++) {
              final (a, b) = (boxes[i], boxes[j]);
              // No two boxes pass through each other, so an order exists.
              final shared = a.plan.intersect(b.plan);
              if (shared.width > 1e-9 && shared.height > 1e-9) {
                expect(
                  a.base + a.height <= b.base || b.base + b.height <= a.base,
                  isTrue,
                  reason: '$a and $b pass through each other',
                );
              }
              if (drawn[i].overlaps(drawn[j]) &&
                  _farther(b, a) &&
                  !_farther(a, b)) {
                fail(
                  '${scene.boxes[j]} is drawn after ${scene.boxes[i]} '
                  'but lies behind it (home of $length rooms)',
                );
              }
            }
          }
        }
      }
    });

    test('keeps every face, pane and the glow inside its bounds', () {
      const unit = IsometricProjection();
      final scene = GlasshouseScene.of(
        _plan([..._reference, _bedroom, _bedroom, _kitchen, _kitchen]),
      );
      final bounds = scene.bounds.inflate(1e-9);
      final boxes = [
        scene.slab!,
        scene.leftWall!,
        scene.backWall!,
        for (final box in scene.boxes) box.box,
      ];
      for (final box in boxes) {
        for (final point in box.faces(unit).expand((face) => face)) {
          expect(bounds.contains(point), isTrue, reason: '$point of $box');
        }
      }
      for (final window in scene.windows) {
        for (final point in window.corners(unit)) {
          expect(bounds.contains(point), isTrue, reason: '$point');
        }
      }
      for (final floor in scene.floors) {
        for (final corner in [floor.topLeft, floor.bottomRight]) {
          expect(bounds.contains(unit.project(corner)), isTrue);
        }
      }
      expect(bounds.contains(scene.glow.topLeft), isTrue);
      expect(bounds.contains(scene.glow.bottomRight), isTrue);
      expect(scene.aspectRatio, scene.bounds.width / scene.bounds.height);
    });

    test('fits its bounds in a size, centred, with a margin', () {
      final scene = GlasshouseScene.of(_plan(_reference));
      const size = Size(328, 400);
      final projection = scene.projectionFor(size, margin: 1);
      final drawn = Rect.fromPoints(
        projection.origin + scene.bounds.topLeft * projection.scale,
        projection.origin + scene.bounds.bottomRight * projection.scale,
      );

      expect(drawn.width, closeTo(326, 1e-9));
      expect(drawn.left, closeTo(1, 1e-9));
      expect(drawn.center.dy, closeTo(200, 1e-9));
    });
  });
}
