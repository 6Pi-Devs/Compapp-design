import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/air_pool.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const phone = AirPool.referenceSize;

  test('at time zero every pool stands where the artboards put it', () {
    for (final pool in AirPool.all) {
      final placed = pool.placeIn(phone);

      expect(placed.center, offsetMoreOrLessEquals(pool.center));
      expect(placed.radius, closeTo(pool.radius, 1e-9));
      expect(placed.sigma, closeTo(pool.sigma, 1e-9));
    }
  });

  test('keeps its share of the screen and scales with the shortest side', () {
    const tablet = Size(768, 1024);
    final placed = AirPool.lilac.placeIn(tablet);

    expect(placed.center.dx, closeTo(340 / 390 * 768, 1e-9));
    expect(placed.center.dy, closeTo(330 / 844 * 1024, 1e-9));
    expect(placed.radius, closeTo(180 * 768 / 390, 1e-9));
  });

  test('wanders no farther than its drift and comes back each loop', () {
    for (final pool in AirPool.all) {
      for (var ms = 0; ms <= 48000; ms += 250) {
        final offset =
            pool.placeIn(phone, Duration(milliseconds: ms)).center -
            pool.center;
        expect(offset.dx.abs(), lessThanOrEqualTo(pool.drift.dx.abs() + 1e-9));
        expect(offset.dy.abs(), lessThanOrEqualTo(pool.drift.dy.abs() + 1e-9));
      }
      final x = pool.periodX.inMilliseconds;
      final y = pool.periodY.inMilliseconds;
      final loop = Duration(milliseconds: x * y ~/ x.gcd(y));
      expect(
        pool.placeIn(phone, loop).center,
        offsetMoreOrLessEquals(pool.center),
      );
    }
  });

  test('loops between air-drift and air-drift-max, never under 2 s', () {
    for (final pool in AirPool.all) {
      for (final period in [pool.periodX, pool.periodY]) {
        expect(period, greaterThanOrEqualTo(AppMotion.airDrift));
        expect(period, lessThanOrEqualTo(AppMotion.airDriftMax));
        expect(period, greaterThan(const Duration(seconds: 2)));
      }
    }
  });

  test('moves while the air drifts', () {
    for (final pool in AirPool.all) {
      expect(
        pool.placeIn(phone, const Duration(seconds: 3)).center,
        isNot(pool.center),
      );
    }
  });
}
