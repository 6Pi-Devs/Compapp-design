import 'dart:ui' show Offset;

import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:flutter/foundation.dart';

/// A window of the Glasshouse: a pane on the inner face of a glass wall,
/// along the plan segment from [from] to [to], from [sill] up to [head], in
/// the room [roomId].
///
/// A [sky] window belongs to a common room and shows the sky; any other is a
/// bedroom window, unlit in the static layer. The animated layer lights the
/// windows of a room that glows over the static pane.
@immutable
class GlasshouseWindow {
  const new({
    required this.roomId,
    required this.from,
    required this.to,
    required this.sill,
    required this.head,
    required this.sky,
  });

  final String roomId;
  final Offset from;
  final Offset to;
  final double sill;
  final double head;
  final bool sky;

  /// The pane on the screen, a closed polygon.
  List<Offset> corners(IsometricProjection projection) => [
    projection.project(from, height: head),
    projection.project(to, height: head),
    projection.project(to, height: sill),
    projection.project(from, height: sill),
  ];

  @override
  bool operator ==(Object other) =>
      other is GlasshouseWindow &&
      other.roomId == roomId &&
      other.from == from &&
      other.to == to &&
      other.sill == sill &&
      other.head == head &&
      other.sky == sky;

  @override
  int get hashCode => Object.hash(roomId, from, to, sill, head, sky);
}
