import 'dart:ui' show Rect;

import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/foundation/furniture_piece.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:compapp_design/src/models/glasshouse_room_kind.dart';

/// The furniture of each room kind, one preset per kind, as plain data for
/// the Glasshouse painter.
///
/// Every room of a kind has the same size in the plan (`GlasshousePlan`), so
/// a preset is in plan units relative to the top-left corner of the floor,
/// taken from the Dashboard artboard. The pieces are listed back to front (by
/// the corner of their plan nearest the back, `left + top`), the order the
/// painter draws them in.
abstract final class GlasshouseFurniture {
  /// The pieces of a room of [kind].
  static List<FurniturePiece> of(GlasshouseRoomKind kind) => switch (kind) {
    GlasshouseRoomKind.bedroom => bedroom,
    GlasshouseRoomKind.bathroom => bathroom,
    GlasshouseRoomKind.kitchen => kitchen,
    GlasshouseRoomKind.livingRoom => livingRoom,
    GlasshouseRoomKind.other => other,
  };

  /// A bed along the back wall with its pillow on it.
  static const bedroom = [
    FurniturePiece(
      FurnitureKind.bed,
      IsometricBox(plan: Rect.fromLTWH(6.5, 6.5, 26, 40), height: 7),
    ),
    FurniturePiece(
      FurnitureKind.pillow,
      IsometricBox(plan: Rect.fromLTWH(9.5, 8.5, 20, 9), base: 7, height: 3),
    ),
  ];

  /// A bathtub along the hall and a sink by the far wall.
  static const bathroom = [
    FurniturePiece(
      FurnitureKind.bathtub,
      IsometricBox(plan: Rect.fromLTWH(4.5, 3.5, 38, 16), height: 8),
    ),
    FurniturePiece(
      FurnitureKind.sink,
      IsometricBox(plan: Rect.fromLTWH(35.5, 54.5, 8, 14), height: 10),
    ),
  ];

  /// A run of fridge, counters and stove along the left wall, and a table.
  static const kitchen = [
    FurniturePiece(
      FurnitureKind.fridge,
      IsometricBox(plan: Rect.fromLTWH(1.5, 6.5, 14, 18), height: 13),
    ),
    FurniturePiece(
      FurnitureKind.counter,
      IsometricBox(plan: Rect.fromLTWH(1.5, 26.5, 13, 16), height: 12),
    ),
    FurniturePiece(
      FurnitureKind.stove,
      IsometricBox(plan: Rect.fromLTWH(1.5, 44.5, 14, 18), height: 13),
    ),
    FurniturePiece(
      FurnitureKind.table,
      IsometricBox(plan: Rect.fromLTWH(32.5, 26.5, 22, 22), height: 10),
    ),
    FurniturePiece(
      FurnitureKind.counter,
      IsometricBox(plan: Rect.fromLTWH(1.5, 64.5, 13, 16), height: 12),
    ),
  ];

  /// A rug in the middle, a plant by the hall and a sofa at the front.
  static const livingRoom = [
    FurniturePiece(
      FurnitureKind.rug,
      IsometricBox(plan: Rect.fromLTWH(10.5, 18.5, 46, 40), height: 0.5),
    ),
    FurniturePiece(
      FurnitureKind.plant,
      IsometricBox(plan: Rect.fromLTWH(55.5, 3.5, 6, 6), height: 6),
    ),
    FurniturePiece(
      FurnitureKind.sofa,
      IsometricBox(plan: Rect.fromLTWH(14.5, 64.5, 40, 12), height: 8),
    ),
    FurniturePiece(
      FurnitureKind.sofaBack,
      IsometricBox(plan: Rect.fromLTWH(14.5, 76.5, 40, 4), height: 15),
    ),
  ];

  /// A shelf along the left wall and a table: a room the app has no kind
  /// for (a study, a storeroom) still looks lived in.
  static const other = [
    FurniturePiece(
      FurnitureKind.shelf,
      IsometricBox(plan: Rect.fromLTWH(2.5, 4.5, 10, 30), height: 14),
    ),
    FurniturePiece(
      FurnitureKind.table,
      IsometricBox(plan: Rect.fromLTWH(20, 30, 24, 20), height: 9),
    ),
  ];
}
