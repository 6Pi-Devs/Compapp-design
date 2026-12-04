import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glasshouse_life.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_motion.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';

MemberView _member(String id, int joinOrder) => MemberView(
  id: id,
  name: id,
  initials: id.substring(0, 1).toUpperCase(),
  joinOrder: joinOrder,
  semanticLabel: id,
);

GlasshouseBeacon _beacon(String id, {bool overdue = false}) => GlasshouseBeacon(
  item: ItemView(id: id, name: id, icon: AppIcons.washer),
  user: _member('ana', 0),
  semanticLabel: id,
  progress: 0.4,
  overdue: overdue,
);

GlasshouseRoom _room(
  String id,
  GlasshouseRoomKind kind, {
  List<MemberView> occupants = const [],
  List<GlasshouseBeacon> beacons = const [],
  bool glow = false,
}) => GlasshouseRoom(
  room: RoomView(id: id, name: id),
  kind: kind,
  semanticLabel: id,
  occupants: occupants,
  beacons: beacons,
  glow: glow,
);

GlasshouseLife _life(List<GlasshouseRoom> rooms) {
  final plan = GlasshousePlan.pack(rooms);
  return GlasshouseLife.of(plan, GlasshouseScene.of(plan), rooms);
}

void main() {
  group('GlasshouseLife.spread', () {
    const area = Rect.fromLTWH(0, 0, 40, 65);

    test('places nothing for no one', () {
      expect(GlasshouseLife.spread(area, 0), isEmpty);
    });

    test('puts one in the centre', () {
      expect(GlasshouseLife.spread(area, 1), [area.center]);
    });

    test('keeps every spot inside its area', () {
      for (var count = 1; count <= 8; count++) {
        for (final spot in GlasshouseLife.spread(area, count)) {
          expect(
            area.inflate(1e-9).contains(spot),
            isTrue,
            reason: '$count: $spot',
          );
        }
      }
    });

    test('never stacks two orbs of a room on the screen', () {
      // A bedroom, the narrowest room, with up to four people in it.
      final plan = GlasshousePlan.pack([
        _room('b', GlasshouseRoomKind.bedroom),
      ]);
      final inner = plan.rooms.single.floor.deflate(GlasshouseLife.padding);
      const projection = IsometricProjection();
      for (var count = 2; count <= 4; count++) {
        final screen = [
          for (final spot in GlasshouseLife.spread(inner, count))
            projection.project(spot),
        ];
        for (var a = 0; a < count; a++) {
          for (var b = a + 1; b < count; b++) {
            expect(
              (screen[a] - screen[b]).distance,
              greaterThanOrEqualTo(GlasshouseLife.orbRadius * 2),
              reason: '$count people, orbs $a and $b',
            );
          }
        }
      }
    });

    test('spreads a crowd closer, but never on one spot', () {
      final spots = GlasshouseLife.spread(area, 8);
      expect(spots.toSet(), hasLength(8));
    });
  });

  group('GlasshouseLife.of', () {
    test('has nothing for a home with nobody in and nothing running', () {
      final life = _life([
        _room('a', GlasshouseRoomKind.bedroom),
        _room('k', GlasshouseRoomKind.kitchen),
      ]);
      expect(life.isEmpty, isTrue);
      expect(life.idles, isFalse);
    });

    test('puts every occupant and beacon on the floor of their room', () {
      final rooms = [
        _room(
          'a',
          GlasshouseRoomKind.bedroom,
          occupants: [_member('ana', 0), _member('bea', 1)],
        ),
        _room(
          'k',
          GlasshouseRoomKind.kitchen,
          occupants: [_member('carl', 2)],
          beacons: [_beacon('oven'), _beacon('washer', overdue: true)],
        ),
      ];
      final plan = GlasshousePlan.pack(rooms);
      final life = GlasshouseLife.of(plan, GlasshouseScene.of(plan), rooms);

      expect(life.dwellers.whereType<GlasshouseOrb>(), hasLength(3));
      expect(life.dwellers.whereType<GlasshouseBeaconSpot>(), hasLength(2));
      for (final dweller in life.dwellers) {
        final floor = plan.placementOf(dweller.roomId)!.floor;
        expect(floor.contains(dweller.spot), isTrue);
      }
      expect(life.idles, isTrue);
      expect(
        [
          for (final beacon in life.dwellers.whereType<GlasshouseBeaconSpot>())
            beacon.index,
        ],
        [0, 1],
      );
    });

    test('gives beacons the far part of a room people are in', () {
      final life = _life([
        _room(
          'k',
          GlasshouseRoomKind.kitchen,
          occupants: [_member('ana', 0)],
          beacons: [_beacon('oven')],
        ),
      ]);
      final orb = life.dwellers.whereType<GlasshouseOrb>().single;
      final beacon = life.dwellers.whereType<GlasshouseBeaconSpot>().single;
      expect(beacon.spot.dy, lessThan(orb.spot.dy));
    });

    test('lights the windows of a room that glows, and only those', () {
      final life = _life([
        _room('a', GlasshouseRoomKind.bedroom, glow: true),
        _room('b', GlasshouseRoomKind.bedroom),
        _room('k', GlasshouseRoomKind.kitchen, glow: true),
      ]);
      final glows = life.dwellers.whereType<GlasshouseGlow>().toList();
      // The kitchen is not against a wall with windows in this plan when a
      // bedroom row is behind it; only rooms with windows light any.
      expect(glows.map((glow) => glow.roomId), contains('a'));
      expect(glows.map((glow) => glow.roomId), isNot(contains('b')));
      for (final glow in glows) {
        expect(glow.windows, isNotEmpty);
        expect(glow.windows.every((w) => w.roomId == glow.roomId), isTrue);
      }
      expect(life.idles, isFalse);
    });

    test('is equal for equal rooms', () {
      List<GlasshouseRoom> rooms() => [
        _room('a', GlasshouseRoomKind.bedroom, occupants: [_member('ana', 0)]),
      ];
      expect(_life(rooms()), _life(rooms()));
      expect(_life(rooms()).hashCode, _life(rooms()).hashCode);
    });
  });

  group('GlasshouseLifeMotion', () {
    final ana = _member('ana', 0);
    final bea = _member('bea', 1);
    GlasshouseLife inRoom(String? annaRoom, {bool withBea = false}) => _life([
      _room(
        'a',
        GlasshouseRoomKind.bedroom,
        occupants: [if (annaRoom == 'a') ana, if (withBea) bea],
      ),
      _room(
        'b',
        GlasshouseRoomKind.bedroom,
        occupants: [if (annaRoom == 'b') ana],
      ),
    ]);
    const start = Duration(seconds: 3);
    const half = Duration(milliseconds: 300);

    test('starts settled, with everyone already in', () {
      final motion = GlasshouseLifeMotion(inRoom('a'));
      final sprites = motion.spritesAt(Duration.zero);
      expect(sprites, hasLength(1));
      expect(sprites.single.presence(half, AppMotion.presenceCurve), 1);
      expect(motion.settledAt(Duration.zero), isTrue);
    });

    test('an arrival scales from nothing and settles after its length', () {
      final motion = GlasshouseLifeMotion(inRoom(null))
        ..update(inRoom('a'), start, reduced: false);
      final midway = motion.spritesAt(start + half).single;
      expect(midway.sinceArrival, half);
      expect(
        midway.presence(AppMotion.presence, Curves.linear),
        closeTo(0.5, 1e-9),
      );
      expect(motion.settledAt(start + half), isFalse);
      expect(
        motion.settledAt(start + GlasshouseLifeMotion.defaultLength),
        isTrue,
      );
    });

    test('a departure plays back from where it stood, then is gone', () {
      final motion = GlasshouseLifeMotion(inRoom('a'))
        ..update(inRoom(null), start, reduced: false);
      final midway = motion.spritesAt(start + half).single;
      expect(midway.sinceDeparture, half);
      expect(midway.dweller.roomId, 'a');
      expect(
        midway.presence(AppMotion.presence, Curves.linear),
        closeTo(0.5, 1e-9),
      );
      expect(
        motion.spritesAt(start + GlasshouseLifeMotion.defaultLength),
        isEmpty,
      );
    });

    test('a member changing rooms leaves the old and arrives in the new', () {
      final motion = GlasshouseLifeMotion(inRoom('a'))
        ..update(inRoom('b'), start, reduced: false);
      final sprites = motion.spritesAt(start + half);
      expect(
        [
          for (final s in sprites)
            (
              s.dweller.roomId,
              s.sinceDeparture != null,
              s.sinceArrival != null,
            ),
        ],
        [('a', true, false), ('b', false, true)],
      );
    });

    test('someone moving up in their room slides there', () {
      final motion = GlasshouseLifeMotion(inRoom('a', withBea: true));
      final before = motion.spritesAt(Duration.zero).first.spot;
      motion.update(inRoom('a'), start, reduced: false);
      final after = motion.life.dwellers.single.spot;
      expect(after, isNot(before));

      final midway = motion
          .spritesAt(start + half)
          .firstWhere((s) => s.sinceDeparture == null);
      expect(midway.spot, isNot(before));
      expect(midway.spot, isNot(after));
      expect(midway.sinceArrival, isNull);
      expect(
        motion
            .spritesAt(start + GlasshouseLifeMotion.defaultLength)
            .single
            .spot,
        after,
      );
    });

    test('under reduce motion a move up is a jump', () {
      final motion = GlasshouseLifeMotion(inRoom('a', withBea: true))
        ..length = AppMotion.presenceOrbReduced.duration
        ..update(inRoom('a'), start, reduced: true);
      final ana = motion
          .spritesAt(start)
          .firstWhere((s) => s.sinceDeparture == null);
      expect(ana.spot, motion.life.dwellers.single.spot);
      expect(
        motion.settledAt(start + AppMotion.presenceOrbReduced.duration),
        isTrue,
      );
    });

    test('counts its revisions, and an equal life is no change', () {
      final motion = GlasshouseLifeMotion(inRoom('a'))
        ..update(inRoom('a'), start, reduced: false);
      expect(motion.revision, 0);
      motion.update(inRoom('b'), start, reduced: false);
      expect(motion.revision, 1);
    });

    test('presence of a zero length is immediate', () {
      final sprite = GlasshouseLifeSprite(
        dweller: inRoom('a').dwellers.single,
        spot: Offset.zero,
        sinceArrival: Duration.zero,
      );
      expect(sprite.presence(Duration.zero, Curves.linear), 1);
    });
  });
}
