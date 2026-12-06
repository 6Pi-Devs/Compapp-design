import 'dart:io';

import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:flutter_test/flutter_test.dart';

/// The projection of the Dashboard · loading artboard: the plan origin lands
/// at (180, 46) of its 380 by 300 view box.
const _artboard = IsometricProjection(origin: Offset(180, 46));

Matcher _near(Offset expected) => isA<Offset>()
    .having((o) => o.dx, 'dx', closeTo(expected.dx, 0.05))
    .having((o) => o.dy, 'dy', closeTo(expected.dy, 0.05));

void main() {
  group('IsometricProjection', () {
    test('uses the 30 degree axes of the artboards', () {
      expect(IsometricProjection.xAxis, 0.866);
      expect(IsometricProjection.yAxis, 0.5);
    });

    test('projects plan corners where the artboard draws them', () {
      expect(_artboard.project(Offset.zero), const Offset(180, 46));
      expect(
        _artboard.project(const Offset(210, 0)),
        _near(const Offset(361.9, 151)),
      );
      expect(
        _artboard.project(const Offset(210, 0), height: 34),
        _near(const Offset(361.9, 117)),
      );
      expect(
        _artboard.project(const Offset(-5, 195), height: -8),
        _near(const Offset(6.8, 149)),
      );
    });

    test('scales around its origin', () {
      const half = IsometricProjection(origin: Offset(10, 20), scale: 0.5);

      expect(
        half.project(const Offset(100, 40), height: 10),
        _near(const Offset(10 + 0.5 * 0.866 * 60, 20 + 0.5 * (70 - 10))),
      );
    });

    test('unproject is the inverse of project at the same height', () {
      const projection = IsometricProjection(
        origin: Offset(37, -12),
        scale: 1.7,
      );
      for (final plan in const [
        Offset.zero,
        Offset(210, 0),
        Offset(-5, 195),
        Offset(104.5, 81.25),
        Offset(-40, -60),
      ]) {
        for (final height in const [0.0, 13.0, -8.0]) {
          final screen = projection.project(plan, height: height);
          final back = projection.unproject(screen, height: height);

          expect(back, _near(plan), reason: '$plan at $height');
          expect(
            projection.project(back, height: height),
            _near(screen),
            reason: '$plan at $height',
          );
        }
      }
    });

    test('a screen point maps to another plan point at another height', () {
      final screen = _artboard.project(const Offset(50, 50), height: 10);

      expect(_artboard.unproject(screen), isNot(_near(const Offset(50, 50))));
      expect(
        _artboard.unproject(screen, height: 10),
        _near(const Offset(50, 50)),
      );
    });

    test('the floor transform maps a plan point as project does', () {
      const projection = IsometricProjection(
        origin: Offset(180, 46),
        scale: 0.9,
      );
      final matrix = projection.floorTransform;
      for (final plan in const [
        Offset.zero,
        Offset(30, 186),
        Offset(210, 190),
      ]) {
        final mapped = Offset(
          matrix[0] * plan.dx + matrix[4] * plan.dy + matrix[12],
          matrix[1] * plan.dx + matrix[5] * plan.dy + matrix[13],
        );

        expect(mapped, _near(projection.project(plan)));
      }
    });

    test('the front face transform maps a face point as project does', () {
      const projection = IsometricProjection(
        origin: Offset(12, 30),
        scale: 1.4,
      );
      const foot = Offset(64, 44);
      final matrix = projection.frontFaceTransform(foot, height: 3);
      for (final (along, up) in const [
        (0.0, 0.0),
        (22.0, 26.0),
        (44.0, 52.0),
      ]) {
        final mapped = Offset(
          matrix[0] * along + matrix[4] * up + matrix[12],
          matrix[1] * along + matrix[5] * up + matrix[13],
        );

        expect(
          mapped,
          _near(projection.project(foot + Offset(along, 0), height: 3 + up)),
        );
      }
    });

    test('compares by origin and scale', () {
      const a = IsometricProjection(origin: Offset(1, 2), scale: 3);
      const b = IsometricProjection(origin: Offset(1, 2), scale: 3);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        const IsometricProjection(scale: 2),
        isNot(const IsometricProjection()),
      );
    });

    test('is the only isometric math in the package', () {
      final offenders = [
        for (final file in Directory('lib').listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              !file.uri.pathSegments.last.startsWith('isometric_projection') &&
              RegExp(r'0\.866|sqrt\(3\)|pi / 6')
                  .hasMatch(file.readAsStringSync()))
            file.path,
      ];

      expect(offenders, isEmpty);
    });
  });
}
