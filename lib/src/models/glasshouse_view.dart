import 'package:compapp_design/src/models/glasshouse_room.dart';
import 'package:flutter/foundation.dart';

/// What the Glasshouse draws, as plain data: the [rooms] of the home and the
/// one that is selected.
///
/// The API has no room geometry, so the design system generates the plan
/// from the kinds and the order of the [rooms] (see `GlasshousePlan`). The
/// plan is only stable if that order is. The app must pass:
///
/// - the rooms that are not archived, each once (their ids are unique);
/// - in creation order: the same rooms always in the same order, a new room
///   always after every room that already exists, and nothing else (a rename,
///   who is in a room, what runs in it) ever changes the order. A store that
///   returns rooms in no guaranteed order, or sorting by a random id, breaks
///   it: the app needs a creation date or a position from the backend.
///
/// Then adding a room never moves or resizes the others, and archiving one
/// only moves the rooms created after it in its own strip. [selectedRoomId]
/// is the id of the selected room, or null when none is.
@immutable
class GlasshouseView {
  const new({required this.rooms, this.selectedRoomId});

  final List<GlasshouseRoom> rooms;
  final String? selectedRoomId;

  /// The selected room, or null when none is selected or the id names no
  /// room of the home.
  GlasshouseRoom? get selectedRoom {
    for (final room in rooms) {
      if (room.id == selectedRoomId) return room;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is GlasshouseView &&
      listEquals(other.rooms, rooms) &&
      other.selectedRoomId == selectedRoomId;

  @override
  int get hashCode => Object.hash(Object.hashAll(rooms), selectedRoomId);
}
