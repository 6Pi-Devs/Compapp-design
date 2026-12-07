import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/empty_illustration.dart';
import 'package:compapp_design/src/foundation/glasshouse_furniture.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _near(Offset expected) => isA<Offset>()
    .having((o) => o.dx, 'dx', closeTo(expected.dx, 0.1))
    .having((o) => o.dy, 'dy', closeTo(expected.dy, 0.1));

void main() {
  group('EmptyIllustration', () {
    test('has a scene for every illustration', () {
      expect(
        EmptyIllustration.of(AppEmptyIllustration.items),
        same(EmptyIllustration.items),
      );
      expect(
        EmptyIllustration.of(AppEmptyIllustration.tasks),
        same(EmptyIllustration.tasks),
      );
      expect(
        EmptyIllustration.of(AppEmptyIllustration.calendar),
        same(EmptyIllustration.calendar),
      );
      expect(
        EmptyIllustration.of(AppEmptyIllustration.activity),
        same(EmptyIllustration.activity),
      );
      expect(
        EmptyIllustration.of(AppEmptyIllustration.rooms),
        same(EmptyIllustration.rooms),
      );
      for (final illustration in AppEmptyIllustration.values) {
        expect(
          EmptyIllustration.of(illustration).boxes,
          isNotEmpty,
          reason: illustration.name,
        );
      }
    });

    test('the washing machine and the oven stand where the artboard draws '
        'them', () {
      // The Items · empty artboard puts the plan origin at (158.7, 63) of its
      // 300 by 150 view box.
      const artboard = IsometricProjection(origin: Offset(158.7, 63));
      final [washer, oven] = EmptyIllustration.items.boxes;

      final [_, _, washerTop] = washer.box.faces(artboard);
      expect(washerTop, [
        _near(const Offset(158.7, 11)),
        _near(const Offset(196.8, 33)),
        _near(const Offset(158.7, 55)),
        _near(const Offset(120.6, 33)),
      ]);
      final [ovenFront, _, _] = oven.box.faces(artboard);
      expect(ovenFront, [
        _near(const Offset(176, 65)),
        _near(const Offset(214.1, 87)),
        _near(const Offset(214.1, 139)),
        _near(const Offset(176, 117)),
      ]);
    });

    test('every detail lies on the front face of its box', () {
      for (final illustration in AppEmptyIllustration.values) {
        for (final standing in EmptyIllustration.of(illustration).boxes) {
          final face = Rect.fromLTWH(
            0,
            0,
            standing.box.plan.width,
            standing.box.height,
          );
          for (final mark in standing.marks) {
            expect(
              face.contains(mark.bounds.topLeft) &&
                  face.contains(
                    mark.bounds.bottomRight - const Offset(0.01, 0.01),
                  ),
              isTrue,
              reason: '${illustration.name}: ${mark.bounds} in $face',
            );
          }
        }
      }
    });

    test('the boxes of a scene never overlap on the plan, except furniture '
        'on its floor', () {
      for (final illustration in AppEmptyIllustration.values) {
        final boxes = EmptyIllustration.of(illustration).boxes;
        for (var i = 0; i < boxes.length; i++) {
          for (var j = i + 1; j < boxes.length; j++) {
            final a = boxes[i];
            final b = boxes[j];
            final overlap = a.box.plan.intersect(b.box.plan);
            if (overlap.width <= 0 || overlap.height <= 0) continue;
            final aTop = a.box.base + a.box.height;
            final bTop = b.box.base + b.box.height;
            expect(
              b.box.base >= aTop || a.box.base >= bTop,
              isTrue,
              reason: '${illustration.name}: boxes $i and $j overlap',
            );
          }
        }
      }
    });

    test('the rooms stand the furniture of the Glasshouse on their floors', () {
      final boxes = EmptyIllustration.rooms.boxes;
      final floors = [
        for (final b in boxes)
          if (b.furniture == null) b.box,
      ];
      final furniture = [
        for (final b in boxes)
          if (b.furniture != null) b,
      ];

      expect(floors, hasLength(2));
      expect(
        [for (final b in furniture) b.furniture],
        [
          for (final piece in [
            ...GlasshouseFurniture.bedroom,
            ...GlasshouseFurniture.other,
          ])
            piece.kind,
        ],
      );
      for (final piece in furniture) {
        final floor = floors.firstWhere(
          (f) =>
              f.plan.contains(piece.box.plan.topLeft) &&
              f.plan.contains(piece.box.plan.bottomRight),
        );
        expect(piece.box.base, greaterThanOrEqualTo(floor.base + floor.height));
      }
    });

    test('the bounds hold every face and the glow', () {
      const unit = IsometricProjection();
      for (final illustration in AppEmptyIllustration.values) {
        final scene = EmptyIllustration.of(illustration);
        final bounds = scene.bounds.inflate(1e-6);

        expect(bounds.contains(scene.glow.topLeft), isTrue);
        expect(bounds.contains(scene.glow.bottomRight), isTrue);
        for (final standing in scene.boxes) {
          for (final face in standing.box.faces(unit)) {
            for (final point in face) {
              expect(bounds.contains(point), isTrue, reason: illustration.name);
            }
          }
        }
      }
    });

    test('the glow spreads past the footprint of the boxes', () {
      const scene = EmptyIllustration.items;
      final footprint = scene.footprint;

      expect(scene.glow.center, footprint.center);
      expect(
        scene.glow.width,
        footprint.width + 2 * EmptyIllustration.glowSpread.dx,
      );
      expect(
        scene.glow.height,
        footprint.height + 2 * EmptyIllustration.glowSpread.dy,
      );
    });
  });
}
