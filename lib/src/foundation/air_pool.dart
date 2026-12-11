import 'dart:math' as math;

import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// One pool of light of the Air ground, placed on the 390 x 844 phone of the
/// Glasshouse artboards: a disc of [radius] around [center], softened by a
/// blur of [sigma], as the canvas draws it (`filter: blur`).
///
/// While the air drifts the pool wanders around [center] on a Lissajous path:
/// [drift] is how far on each axis, and each axis loops over one of the
/// `motion.air-drift` periods, from `AppMotion.airDrift` to `airDriftMax`.
@immutable
class AirPool {
  const new(
    this.center,
    this.radius,
    this.sigma, {
    required this.drift,
    required this.periodX,
    required this.periodY,
  });

  final Offset center;
  final double radius;
  final double sigma;
  final Offset drift;
  final Duration periodX;
  final Duration periodY;

  /// The phone the artboards are drawn on. The pool centers keep their place
  /// as a share of the width and height; radii, blur and drift grow with the
  /// shortest side, so a tablet gets larger pools in the same places.
  static const referenceSize = Size(390, 844);

  static const peach = AirPool(
    Offset(80, 80),
    170,
    50,
    drift: Offset(40, 32),
    periodX: AppMotion.airDrift,
    periodY: AppMotion.airDriftMax,
  );
  static const lilac = AirPool(
    Offset(340, 330),
    180,
    60,
    drift: Offset(-36, 48),
    periodX: AppMotion.airDriftMax,
    periodY: AppMotion.airDrift,
  );
  static const sky = AirPool(
    Offset(50, 680),
    160,
    60,
    drift: Offset(44, -40),
    periodX: AppMotion.airDriftMax,
    periodY: AppMotion.airDriftMax,
  );
  static const butter = AirPool(
    Offset(320, 764),
    150,
    60,
    drift: Offset(-32, -36),
    periodX: AppMotion.airDrift,
    periodY: AppMotion.airDrift,
  );

  /// The pools in the order they are painted, matching `AirLights.all`.
  static const List<AirPool> all = [peach, lilac, sky, butter];

  /// How much of the light remains at a distance of `radius + k * sigma` from
  /// the center of a blurred disc, for k = -2 to 3: the Gaussian edge of
  /// `filter: blur`, as gradient stops. `shaders/air.frag` holds the same
  /// stops.
  static const edgeSteps = [-2.0, -1.0, 0.0, 1.0, 2.0, 3.0];
  static const edgeLight = [0.977, 0.841, 0.5, 0.159, 0.023, 0.0];

  /// The pool on a screen of [size] after the air has drifted for [time]:
  /// at zero it stands where the artboards put it.
  AirPoolPlacement placeIn(Size size, [Duration time = Duration.zero]) {
    final scale = size.shortestSide / referenceSize.shortestSide;
    return (
      center: Offset(
        center.dx / referenceSize.width * size.width +
            drift.dx * _wave(time, periodX) * scale,
        center.dy / referenceSize.height * size.height +
            drift.dy * _wave(time, periodY) * scale,
      ),
      radius: radius * scale,
      sigma: sigma * scale,
    );
  }

  static double _wave(Duration time, Duration period) {
    final turn =
        (time.inMicroseconds % period.inMicroseconds) / period.inMicroseconds;
    return math.sin(turn * 2 * math.pi);
  }
}

/// Where an [AirPool] is drawn on a screen, in local pixels.
typedef AirPoolPlacement = ({Offset center, double radius, double sigma});
