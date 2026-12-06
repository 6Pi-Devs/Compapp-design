import 'package:compapp_design/src/models/glasshouse_beacon.dart';
import 'package:compapp_design/src/models/glasshouse_room_kind.dart';
import 'package:compapp_design/src/models/member_view.dart';
import 'package:compapp_design/src/models/room_view.dart';
import 'package:flutter/foundation.dart';

/// A room of the Glasshouse, as plain data: the [room] (its stable id and its
/// name), what it is ([kind]), whether it [glow]s, who is in it and what runs
/// in it.
///
/// [semanticLabel] is the spoken label of the room's chip, the semantic twin
/// of the room in the house, so it says everything the house shows of it:
/// who is in, what runs and whether it is free ("Kitchen, Marta is here,
/// oven running", "Kitchen, free. Tap to use it."). It must contain the
/// visible name of the room in the same words (WCAG 2.5.3, label in name).
/// The [occupants] are drawn as orbs in the room, each in their own light,
/// and the [beacons] float above it.
/// The app decides who is where and what glows; the design system only draws
/// it.
@immutable
class GlasshouseRoom {
  const new({
    required this.room,
    required this.kind,
    required this.semanticLabel,
    this.glow = false,
    this.occupants = const [],
    this.beacons = const [],
  }) : assert(semanticLabel != '', 'A room needs a spoken label');

  final RoomView room;
  final GlasshouseRoomKind kind;
  final String semanticLabel;
  final bool glow;
  final List<MemberView> occupants;
  final List<GlasshouseBeacon> beacons;

  /// The stable id of the room, which keys and the plan are built from.
  String get id => room.id;

  @override
  bool operator ==(Object other) =>
      other is GlasshouseRoom &&
      other.room == room &&
      other.kind == kind &&
      other.semanticLabel == semanticLabel &&
      other.glow == glow &&
      listEquals(other.occupants, occupants) &&
      listEquals(other.beacons, beacons);

  @override
  int get hashCode => Object.hash(
    room,
    kind,
    semanticLabel,
    glow,
    Object.hashAll(occupants),
    Object.hashAll(beacons),
  );
}
