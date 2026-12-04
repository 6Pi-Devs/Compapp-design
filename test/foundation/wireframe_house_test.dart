import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/foundation/wireframe_house.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// The projection of the Dashboard · loading artboard.
const _artboard = IsometricProjection(origin: Offset(180, 46));

Matcher _near(Offset expected) => isA<Offset>()
    .having((o) => o.dx, 'dx', closeTo(expected.dx, 0.15))
    .having((o) => o.dy, 'dy', closeTo(expected.dy, 0.15));

void main() {
  group('IsometricBox', () {
    const unit = IsometricProjection();

    test('shows its front face, its side face and its top, in order', () {
      const box = IsometricBox(
        plan: Rect.fromLTRB(0, 0, 10, 20),
        base: 1,
        height: 4,
      );
      final [front, side, top] = box.faces(unit);

      expect(front, [
        unit.project(const Offset(0, 20), height: 5),
        unit.project(const Offset(10, 20), height: 5),
        unit.project(const Offset(10, 20), height: 1),
        unit.project(const Offset(0, 20), height: 1),
      ]);
      expect(side, [
        unit.project(const Offset(10, 0), height: 5),
        unit.project(const Offset(10, 20), height: 5),
        unit.project(const Offset(10, 20), height: 1),
        unit.project(const Offset(10, 0), height: 1),
      ]);
      expect(top, [
        for (final corner in const [
          Offset.zero,
          Offset(10, 0),
          Offset(10, 20),
          Offset(0, 20),
        ])
          unit.project(corner, height: 5),
      ]);
    });
  });

  group('WireframeHouse.preset', () {
    const house = WireframeHouse.preset;

    test('draws the slab, a wall and a partition where the artboard does', () {
      final [slabFront, slabSide, slabTop] = house.under.first.faces(_artboard);

      expect(slabFront, [
        _near(const Offset(6.8, 141)),
        _near(const Offset(197.3, 251)),
        _near(const Offset(197.3, 259)),
        _near(const Offset(6.8, 149)),
      ]);
      expect(slabSide.first, _near(const Offset(370.5, 151)));
      expect(slabTop.first, _near(const Offset(180, 41)));
      expect(house.under[1].faces(_artboard).first, [
        _near(const Offset(180, 12)),
        _near(const Offset(361.9, 117)),
        _near(const Offset(361.9, 151)),
        _near(const Offset(180, 46)),
      ]);
      expect(house.over.first.faces(_artboard).first, [
        _near(const Offset(109.4, 73.8)),
        _near(const Offset(125, 82.8)),
        _near(const Offset(125, 95.8)),
        _near(const Offset(109.4, 86.8)),
      ]);
    });

    test('sweeps the band 176 units across the floor', () {
      expect(house.scanArea.width - house.scanBandWidth, 176);
      expect(house.floors, hasLength(8));
    });

    test('bounds hold every face, every floor and the glow', () {
      const unit = IsometricProjection();
      final bounds = house.bounds.inflate(1e-9);

      for (final box in [...house.under, ...house.over]) {
        for (final face in box.faces(unit)) {
          for (final point in face) {
            expect(bounds.contains(point), isTrue, reason: '$point');
          }
        }
      }
      for (final floor in house.floors) {
        expect(bounds.contains(unit.project(floor.bottomLeft)), isTrue);
      }
      expect(bounds.contains(house.shadow.bottomCenter), isTrue);
      expect(house.aspectRatio, house.bounds.width / house.bounds.height);
    });

    test('projectionFor fits the bounds in a size, centred, with a margin', () {
      const size = Size(300, 400);
      final projection = house.projectionFor(size, margin: 2);
      final bounds = house.bounds;
      final topLeft = projection.origin + bounds.topLeft * projection.scale;
      final bottomRight =
          projection.origin + bounds.bottomRight * projection.scale;

      expect(topLeft.dx, closeTo(2, 1e-6));
      expect(bottomRight.dx, closeTo(298, 1e-6));
      expect(topLeft.dy, closeTo(size.height - bottomRight.dy, 1e-6));
    });
  });
}
