import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/glasshouse_window.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/models/glasshouse_beacon.dart';
import 'package:compapp_design/src/models/glasshouse_room.dart';
import 'package:compapp_design/src/models/member_view.dart';
import 'package:flutter/foundation.dart';

/// Something that lives in the house: a member's orb, a running item's
/// beacon or the lit windows of a room that glows, at its [spot] on the plan
/// of its room [roomId].
///
/// [key] tells it apart across rebuilds: the same key in another room is the
/// same member or item moving there.
@immutable
sealed class GlasshouseDweller {
  const new({required this.roomId, required this.spot});

  final String roomId;

  /// Where it stands on the plan, in plan units: the centre of an orb's
  /// light pool, the foot of a beacon. Unused by lit windows.
  final Offset spot;

  String get key;

  /// Whether [other] is this dweller in the same room, wherever it stands.
  bool sameRoomAs(GlasshouseDweller other) =>
      other.key == key && other.roomId == roomId;
}

/// A member at home in a room: an orb floating over a pool of their light.
final class GlasshouseOrb extends GlasshouseDweller {
  const new({required super.roomId, required super.spot, required this.member});

  final MemberView member;

  @override
  String get key => 'member:${member.id}';

  @override
  bool operator ==(Object other) =>
      other is GlasshouseOrb &&
      other.roomId == roomId &&
      other.spot == spot &&
      other.member == member;

  @override
  int get hashCode => Object.hash(roomId, spot, member);
}

/// A running item: a beacon floating over its room, the [index]th of the
/// house, which staggers its float.
final class GlasshouseBeaconSpot extends GlasshouseDweller {
  const new({
    required super.roomId,
    required super.spot,
    required this.beacon,
    required this.index,
  });

  final GlasshouseBeacon beacon;
  final int index;

  @override
  String get key => 'item:${beacon.item.id}';

  @override
  bool operator ==(Object other) =>
      other is GlasshouseBeaconSpot &&
      other.roomId == roomId &&
      other.spot == spot &&
      other.beacon == beacon &&
      other.index == index;

  @override
  int get hashCode => Object.hash(roomId, spot, beacon, index);
}

/// The [windows] of a room that glows, lit over their unlit static panes.
final class GlasshouseGlow extends GlasshouseDweller {
  const new({required super.roomId, required this.windows})
    : super(spot: Offset.zero);

  final List<GlasshouseWindow> windows;

  @override
  String get key => 'glow:$roomId';

  @override
  bool operator ==(Object other) =>
      other is GlasshouseGlow &&
      other.roomId == roomId &&
      listEquals(other.windows, windows);

  @override
  int get hashCode => Object.hash(roomId, Object.hashAll(windows));
}

/// What lives in the Glasshouse, placed on its plan: the data of the
/// animated layer, as the static layer's is [GlasshouseScene].
///
/// Every occupant of a room gets an orb and every running item a beacon.
/// When a room has both, the beacons take the far part of its floor
/// ([beaconShare] of its depth) and the orbs the rest; otherwise one kind
/// takes the whole floor. In its part, a group is spread across the screen,
/// [spacing] apart while the part is wide enough (four orbs in a bedroom),
/// so two orbs are never stacked. A room
/// that glows lights its windows.
@immutable
class GlasshouseLife {
  const new _(this.dwellers);

  /// The life of [rooms] on [plan], with the windows of [scene]. Rooms the
  /// plan does not place draw nothing.
  factory of(
    GlasshousePlan plan,
    GlasshouseScene scene,
    List<GlasshouseRoom> rooms,
  ) {
    final dwellers = <GlasshouseDweller>[];
    var beaconIndex = 0;
    for (final room in rooms) {
      final floor = plan.placementOf(room.id)?.floor;
      if (floor == null) continue;
      final inner = floor.deflate(padding);
      final occupants = room.occupants;
      final beacons = room.beacons;
      final split = occupants.isNotEmpty && beacons.isNotEmpty;
      final far = inner.top + inner.height * beaconShare;
      final orbArea = split
          ? Rect.fromLTRB(inner.left, far, inner.right, inner.bottom)
          : inner;
      final beaconArea = split
          ? Rect.fromLTRB(inner.left, inner.top, inner.right, far)
          : inner;
      if (room.glow) {
        final windows = [
          for (final window in scene.windows)
            if (window.roomId == room.id) window,
        ];
        if (windows.isNotEmpty) {
          dwellers.add(GlasshouseGlow(roomId: room.id, windows: windows));
        }
      }
      for (final (member, spot) in _zip(
        occupants,
        spread(orbArea, occupants.length),
      )) {
        dwellers.add(
          GlasshouseOrb(roomId: room.id, spot: spot, member: member),
        );
      }
      for (final (beacon, spot) in _zip(
        beacons,
        spread(beaconArea, beacons.length),
      )) {
        dwellers.add(
          GlasshouseBeaconSpot(
            roomId: room.id,
            spot: spot,
            beacon: beacon,
            index: beaconIndex++,
          ),
        );
      }
    }
    return GlasshouseLife._(List.unmodifiable(dwellers));
  }

  /// Nothing lives in the house.
  static const empty = GlasshouseLife._([]);

  /// How far orbs and beacons stay from the edges of their floor, in plan
  /// units.
  static const double padding = 6;

  /// The share of a room's depth, from its far edge, that its beacons take
  /// when people are in it too.
  static const double beaconShare = 0.4;

  /// The distance on the screen between two spots of a group, at the
  /// artboard's scale: an orb and a gap, so neighbours never touch.
  static const double spacing = orbRadius * 2 + 3;

  /// The orb of a member, as on the Dashboard artboard, in plan units at the
  /// artboard's scale: its radius, its white ring, how far its glow reaches
  /// and how high it floats over the floor.
  static const double orbRadius = 11.5;
  static const double orbRing = 1.5;
  static const double orbGlow = 17;
  static const double orbLift = 14;

  /// The radius of a member's light pool on the floor, in plan units. The
  /// pool is clipped to its room.
  static const double poolRadius = 30;

  /// The beacon of a running item: its radius, the width of its ring, the
  /// side of its glyph and how high it floats over the floor.
  static const double beaconRadius = 11;
  static const double beaconRing = 3;
  static const double beaconGlyph = 13.2;
  static const double beaconLift = 22;

  /// Orbs, beacons and lit windows, room by room in the order of the rooms.
  final List<GlasshouseDweller> dwellers;

  bool get isEmpty => dwellers.isEmpty;

  /// Whether anything idles: orbs float and their pools breathe, beacons
  /// float. Lit windows hold still.
  bool get idles => dwellers.any((dweller) => dweller is! GlasshouseGlow);

  /// [count] spots in [area], spread along the line through its centre that
  /// runs across the screen (x up while y goes down), [spacing] apart on the
  /// screen, or closer when the area is too small for that: never on top of
  /// each other.
  @visibleForTesting
  static List<Offset> spread(Rect area, int count) {
    if (count == 0) return const [];
    if (count == 1) return [area.center];
    // A step of d along x and -d along y moves 2 * xAxis * d across the
    // screen and not at all down it.
    final step = math.min(
      spacing / (2 * IsometricProjection.xAxis),
      area.shortestSide / (count - 1),
    );
    return [
      for (var index = 0; index < count; index++)
        area.center + const Offset(1, -1) * (step * (index - (count - 1) / 2)),
    ];
  }

  static Iterable<(A, Offset)> _zip<A>(List<A> items, List<Offset> spots) => [
    for (var i = 0; i < items.length; i++) (items[i], spots[i]),
  ];

  @override
  bool operator ==(Object other) =>
      other is GlasshouseLife && listEquals(other.dwellers, dwellers);

  @override
  int get hashCode => Object.hashAll(dwellers);
}
