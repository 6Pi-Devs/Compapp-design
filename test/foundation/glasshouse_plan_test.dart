import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:flutter_test/flutter_test.dart';

const GlasshouseRoomKind _bedroom = GlasshouseRoomKind.bedroom;
const GlasshouseRoomKind _bathroom = GlasshouseRoomKind.bathroom;
const GlasshouseRoomKind _kitchen = GlasshouseRoomKind.kitchen;
const GlasshouseRoomKind _living = GlasshouseRoomKind.livingRoom;
const GlasshouseRoomKind _other = GlasshouseRoomKind.other;

GlasshouseRoom _room(String id, GlasshouseRoomKind kind) => GlasshouseRoom(
  room: RoomView(id: id, name: id),
  kind: kind,
  semanticLabel: id,
);

/// Rooms named r0, r1, ... with the given kinds, in that order.
List<GlasshouseRoom> _home(List<GlasshouseRoomKind> kinds) => [
  for (final (index, kind) in kinds.indexed) _room('r$index', kind),
];

/// A seeded random home of [length] rooms, every kind equally likely.
List<GlasshouseRoomKind> _randomKinds(math.Random random, int length) => [
  for (var i = 0; i < length; i++)
    GlasshouseRoomKind.values[random.nextInt(GlasshouseRoomKind.values.length)],
];

/// Every home the property tests run on: each single-kind home and 40
/// seeded random mixes for every size from 1 to 30 rooms (the API limit).
final List<List<GlasshouseRoomKind>> _homes = () {
  final random = math.Random(71);
  return [
    for (var length = 1; length <= 30; length++) ...[
      for (final kind in GlasshouseRoomKind.values) List.filled(length, kind),
      for (var i = 0; i < 40; i++) _randomKinds(random, length),
    ],
  ];
}();

/// Whether two floors overlap or come closer than a wall to each other.
bool _tooClose(Rect a, Rect b) =>
    a.inflate(GlasshousePlan.wall / 2 - 1e-9).overlaps(b);

void main() {
  group('GlasshousePlan.pack', () {
    test('packs the house of the Dashboard artboard', () {
      final plan = GlasshousePlan.pack(
        _home([_bedroom, _bedroom, _bedroom, _bathroom, _kitchen, _living]),
      );

      expect(plan.rooms.map((room) => (room.roomId, room.floor, room.row)), [
        ('r0', const Rect.fromLTWH(0, 0, 52, 77), 0),
        ('r1', const Rect.fromLTWH(55, 0, 52, 77), 0),
        ('r2', const Rect.fromLTWH(110, 0, 52, 77), 0),
        ('r3', const Rect.fromLTWH(0, 104, 47, 83), 0),
        ('r4', const Rect.fromLTWH(50, 104, 77, 83), 0),
        ('r5', const Rect.fromLTWH(130, 104, 67, 83), 0),
      ]);
      expect(plan.hall, const Rect.fromLTWH(0, 80, 197, 21));
      expect(plan.bounds, const Rect.fromLTRB(0, 0, 197, 187));
      expect(plan.crowded, isFalse);
    });

    test('starts a new row when a room does not fit the current one', () {
      final plan = GlasshousePlan.pack(
        _home([...List.filled(5, _bedroom), _kitchen, _living, _other, _other]),
      );

      expect(
        plan.placementOf('r3')!.floor,
        const Rect.fromLTWH(165, 0, 52, 77),
      );
      expect(
        plan.placementOf('r4')!.floor,
        const Rect.fromLTWH(0, -80, 52, 77),
      );
      expect(plan.placementOf('r4')!.row, 1);
      expect(
        plan.placementOf('r7')!.floor,
        const Rect.fromLTWH(150, 104, 57, 83),
      );
      expect(
        plan.placementOf('r8')!.floor,
        const Rect.fromLTWH(0, 190, 57, 83),
      );
      expect(plan.placementOf('r8')!.row, 1);
    });

    test('gives every kind its own width and its strip its depth', () {
      final plan = GlasshousePlan.pack(_home(GlasshouseRoomKind.values));

      for (final placement in plan.rooms) {
        expect(
          placement.floor.width,
          GlasshousePlan.widthOf(placement.kind),
          reason: '${placement.kind}',
        );
        expect(
          placement.floor.height,
          placement.kind == _bedroom
              ? GlasshousePlan.bedroomDepth
              : GlasshousePlan.commonDepth,
        );
      }
    });

    test('puts bedrooms behind the hall and every other kind in front', () {
      for (final kinds in _homes) {
        final plan = GlasshousePlan.pack(_home(kinds));
        final hall = plan.hall!;
        for (final placement in plan.rooms) {
          if (placement.kind == _bedroom) {
            expect(placement.floor.bottom, lessThan(hall.top));
          } else {
            expect(placement.floor.top, greaterThan(hall.bottom));
          }
        }
      }
    });

    test('an empty home has an empty plan', () {
      final plan = GlasshousePlan.pack(const []);

      expect(plan, GlasshousePlan.empty);
      expect(plan.rooms, isEmpty);
      expect(plan.hall, isNull);
      expect(plan.bounds, Rect.zero);
      expect(plan.placementOf('r0'), isNull);
    });

    test('rejects two rooms with the same id', () {
      expect(
        () => GlasshousePlan.pack([_room('a', _bedroom), _room('a', _kitchen)]),
        throwsAssertionError,
      );
    });
  });

  group('GlasshousePlan properties, 1 to 30 rooms of every kind mix', () {
    test('the same rooms in the same order give the same plan', () {
      for (final kinds in _homes) {
        final plan = GlasshousePlan.pack(_home(kinds));
        final again = GlasshousePlan.pack(_home(List.of(kinds)));

        expect(again, plan);
        expect(again.hashCode, plan.hashCode);
      }
    });

    test('places every room once, in the order given', () {
      for (final kinds in _homes) {
        final plan = GlasshousePlan.pack(_home(kinds));

        expect(plan.rooms.map((room) => room.roomId), [
          for (var i = 0; i < kinds.length; i++) 'r$i',
        ]);
        expect(plan.rooms.map((room) => room.kind), kinds);
      }
    });

    test(
      'no two floors overlap, nor touch the hall, and walls fit between',
      () {
        for (final kinds in _homes) {
          final plan = GlasshousePlan.pack(_home(kinds));
          final floors = [for (final room in plan.rooms) room.floor];
          for (var i = 0; i < floors.length; i++) {
            expect(_tooClose(floors[i], plan.hall!), isFalse, reason: '$kinds');
            for (var j = i + 1; j < floors.length; j++) {
              expect(
                _tooClose(floors[i], floors[j]),
                isFalse,
                reason: '$kinds: r$i and r$j',
              );
            }
          }
        }
      },
    );

    test('everything is inside the bounds and no row is too wide', () {
      for (final kinds in _homes) {
        final plan = GlasshousePlan.pack(_home(kinds));
        var union = plan.hall!;
        for (final room in plan.rooms) {
          union = union.expandToInclude(room.floor);
          expect(plan.bounds.intersect(room.floor), room.floor);
          expect(room.floor.left, greaterThanOrEqualTo(0));
          expect(
            room.floor.right,
            lessThanOrEqualTo(GlasshousePlan.maxRowWidth),
          );
        }
        expect(plan.bounds, union);
        expect(plan.hall!.right, plan.bounds.right);
      }
    });

    test('appending 1 to 5 rooms never moves or resizes a room', () {
      final random = math.Random(5);
      for (final kinds in _homes) {
        final before = GlasshousePlan.pack(_home(kinds));
        for (var extra = 1; extra <= 5; extra++) {
          final after = GlasshousePlan.pack(
            _home([...kinds, ..._randomKinds(random, extra)]),
          );

          expect(
            after.rooms.take(before.rooms.length),
            before.rooms,
            reason: '$kinds plus $extra',
          );
          expect(after.bounds.intersect(before.bounds), before.bounds);
        }
      }
    });

    test('archiving a room moves only the rooms after it in its own strip', () {
      final random = math.Random(17);
      for (final kinds in _homes.where((kinds) => kinds.length > 1)) {
        final rooms = _home(kinds);
        final archived = random.nextInt(rooms.length);
        final before = GlasshousePlan.pack(rooms);
        final after = GlasshousePlan.pack([...rooms]..removeAt(archived));
        final strip = kinds[archived] == _bedroom;

        expect(after.placementOf('r$archived'), isNull);
        for (final (index, placement) in before.rooms.indexed) {
          final moved = after.placementOf(placement.roomId);
          if (index == archived) continue;
          final sameStrip = (placement.kind == _bedroom) == strip;
          if (index < archived || !sameStrip) {
            expect(moved, placement, reason: '$kinds without r$archived');
          }
        }
      }
    });

    test('is crowded only above the rooms it draws legibly', () {
      for (final kinds in _homes) {
        final plan = GlasshousePlan.pack(_home(kinds));

        expect(plan.crowded, kinds.length > GlasshousePlan.maxDrawnRooms);
        expect(plan.rooms, hasLength(kinds.length));
      }
    });
  });

  group('GlasshousePlan.roomAt', () {
    const projection = IsometricProjection(origin: Offset(120, 40), scale: 2);
    const reach = 13.0;

    test('finds every room at the centre of its floor, over every home', () {
      for (final kinds in _homes.where((kinds) => kinds.length <= 12)) {
        final plan = GlasshousePlan.pack(_home(kinds));
        for (final placement in plan.rooms) {
          final point = projection.project(placement.floor.center);
          expect(
            plan.roomAt(point, projection, reach: reach),
            placement.roomId,
            reason: '$kinds',
          );
        }
      }
    });

    test('finds no room in the hall or off the house', () {
      final plan = GlasshousePlan.pack(_home([_bedroom, _kitchen]));
      final hall = projection.project(plan.hall!.center);
      expect(plan.roomAt(hall, projection, reach: reach), isNull);
      expect(
        plan.roomAt(
          projection.project(plan.bounds.topLeft - const Offset(40, 40)),
          projection,
          reach: reach,
        ),
        isNull,
      );
    });

    test('the room in front wins where two are drawn on one spot', () {
      // Two bedroom rows: the second row is behind the first.
      final plan = GlasshousePlan.pack(_home(List.filled(5, _bedroom)));
      final front = plan.placementOf('r0')!.floor;
      final back = plan.placementOf('r4')!.floor;
      expect(back.bottom, lessThan(front.top));
      // A point of the front row's back edge, drawn halfway up its
      // partitions, lands on the screen over the back row's floor.
      final edge = Offset(front.left + 10, front.top + 1);
      final point = projection.project(edge, height: reach / 2);
      final behind = projection.unproject(point);
      expect(back.contains(behind), isTrue);
      expect(plan.roomAt(point, projection, reach: reach), 'r0');
      // With no reach only the floor counts, and the back room is there.
      expect(plan.roomAt(point, projection, reach: 0), 'r4');
    });
  });
}
