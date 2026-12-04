import 'dart:ui' show Offset, Rect;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/foundation/furniture_piece.dart';
import 'package:compapp_design/src/foundation/glasshouse_furniture.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:flutter_test/flutter_test.dart';

/// The floor of a room of [kind] with its top-left corner at the origin.
Rect _floorOf(GlasshouseRoomKind kind) => Rect.fromLTWH(
  0,
  0,
  GlasshousePlan.widthOf(kind),
  kind == GlasshouseRoomKind.bedroom
      ? GlasshousePlan.bedroomDepth
      : GlasshousePlan.commonDepth,
);

void main() {
  test('every kind has furniture that stands inside its floor', () {
    for (final kind in GlasshouseRoomKind.values) {
      final pieces = GlasshouseFurniture.of(kind);
      final floor = _floorOf(kind);

      expect(pieces, isNotEmpty, reason: '$kind');
      for (final piece in pieces) {
        expect(
          floor.intersect(piece.box.plan),
          piece.box.plan,
          reason: '$kind',
        );
        expect(piece.box.height, greaterThan(0));
        expect(piece.box.base, greaterThanOrEqualTo(0));
      }
    }
  });

  test('pieces are listed back to front', () {
    for (final kind in GlasshouseRoomKind.values) {
      final depths = [
        for (final piece in GlasshouseFurniture.of(kind))
          piece.box.plan.left + piece.box.plan.top,
      ];

      expect(depths, [...depths]..sort(), reason: '$kind');
    }
  });

  test('pieces that stand on the floor do not overlap', () {
    for (final kind in GlasshouseRoomKind.values) {
      final standing = [
        for (final piece in GlasshouseFurniture.of(kind))
          if (piece.box.base == 0 && piece.kind != FurnitureKind.rug)
            piece.box.plan,
      ];
      for (var i = 0; i < standing.length; i++) {
        for (var j = i + 1; j < standing.length; j++) {
          expect(standing[i].overlaps(standing[j]), isFalse, reason: '$kind');
        }
      }
    }
  });

  test('a bedroom has a bed with the pillow on it', () {
    final [bed, pillow] = GlasshouseFurniture.bedroom;

    expect(bed.kind, FurnitureKind.bed);
    expect(pillow.kind, FurnitureKind.pillow);
    expect(pillow.box.base, bed.box.height);
    expect(bed.box.plan.intersect(pillow.box.plan), pillow.box.plan);
  });

  test('a piece moves with the floor of its room and keeps its height', () {
    const piece = FurniturePiece(
      FurnitureKind.table,
      IsometricBox(plan: Rect.fromLTWH(2, 3, 4, 5), base: 1, height: 6),
    );
    final placed = piece.placedIn(const Rect.fromLTWH(100, -80, 52, 77));

    expect(placed.plan, const Rect.fromLTWH(102, -77, 4, 5));
    expect(placed.base, 1);
    expect(placed.height, 6);
    expect(
      placed.plan.topLeft - piece.box.plan.topLeft,
      const Offset(100, -80),
    );
  });
}
