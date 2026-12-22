import 'dart:math' as math;

import 'package:compapp_design/src/foundation/circle_packing.dart';
import 'package:compapp_design/src/foundation/circle_packing_item.dart';
import 'package:compapp_design/src/foundation/packed_circle.dart';
import 'package:flutter_test/flutter_test.dart';

const List<(double, double)> _boxes = [
  (300.0, 300.0),
  (360.0, 200.0),
  (200.0, 360.0),
  (320.0, 160.0),
];
const List<int> _seeds = [CirclePacking.defaultSeed, 1, 2, 77];

/// Diameter of a chore that has waited [days] days, from 1 to 30.
double _waiting(int days) => 44 + (days - 1) / 29 * 44;

Map<String, List<double>> _mixes(int count) => {
  'equal': List.filled(count, 72),
  'one big': [96, ...List.filled(count - 1, 44)],
  'waiting': [for (var i = 0; i < count; i++) _waiting(1 + i * 29 ~/ 4)],
};

/// The height of the box TaskBubbles gives [diameters] at [width]: three times
/// their area.
double _bubbleBoxHeight(List<double> diameters, double width) =>
    3 * diameters.fold(0, (area, d) => area + math.pi * d * d / 4) / width;

void _expectBubblesPacked(List<double> diameters, double width, String ids) {
  final height = _bubbleBoxHeight(diameters, width);
  final circles = CirclePacking.layout(
    items: [
      for (var i = 0; i < diameters.length; i++)
        CirclePackingItem('${ids}_$i', diameters[i]),
    ],
    width: width,
    height: height,
  );
  _expectPacked(circles, width, height);
}

List<CirclePackingItem> _items(List<double> diameters, {int from = 0}) => [
  for (var i = 0; i < diameters.length; i++)
    CirclePackingItem('c${i + from}', diameters[i]),
];

CirclePacking _packing(
  List<CirclePackingItem> items, {
  (double, double) box = (300, 300),
  int seed = CirclePacking.defaultSeed,
}) => CirclePacking(items: items, width: box.$1, height: box.$2, seed: seed);

void _settle(CirclePacking packing) {
  while (!packing.settled) {
    packing.step();
  }
}

double _distance(PackedCircle a, PackedCircle b) =>
    math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

void _expectPacked(List<PackedCircle> circles, double width, double height) {
  for (final circle in circles) {
    expect(circle.x - circle.radius, greaterThanOrEqualTo(-1e-9));
    expect(circle.y - circle.radius, greaterThanOrEqualTo(-1e-9));
    expect(circle.x + circle.radius, lessThanOrEqualTo(width + 1e-9));
    expect(circle.y + circle.radius, lessThanOrEqualTo(height + 1e-9));
  }
  for (var i = 0; i < circles.length; i++) {
    for (var j = i + 1; j < circles.length; j++) {
      final overlap =
          circles[i].radius +
          circles[j].radius -
          _distance(circles[i], circles[j]);
      expect(
        overlap,
        lessThanOrEqualTo(CirclePacking.overlapTolerance),
        reason: '${circles[i]} and ${circles[j]} overlap',
      );
    }
  }
}

void main() {
  group('a settled layout', () {
    for (var count = 1; count <= CirclePacking.maxItems; count++) {
      test('has no overlap and stays inside the box with $count circles', () {
        for (final box in _boxes) {
          for (final mix in _mixes(count).entries) {
            for (final seed in _seeds) {
              final packing = _packing(_items(mix.value), box: box, seed: seed);
              _settle(packing);
              expect(
                packing.stepCount,
                lessThan(CirclePacking.maxSteps),
                reason: '$count ${mix.key} in $box seed $seed',
              );
              _expectPacked(packing.circles, box.$1, box.$2);
            }
          }
        }
      });
    }

    test('has no overlap with large circles that reach the step cap', () {
      const diameters = <double>[190, 190, 155, 190, 190];
      const width = 320.0;
      final height = _bubbleBoxHeight(diameters, width);

      final packing = _packing(_items(diameters), box: (width, height));
      _settle(packing);

      expect(packing.stepCount, CirclePacking.maxSteps);
      _expectPacked(packing.circles, width, height);
    });

    test('parts circles wedged level between the walls', () {
      _expectBubblesPacked([190, 190, 190], 379, '87031');
      _expectBubblesPacked([155, 120, 190, 155, 190], 374, '50');
      _expectBubblesPacked([185, 180, 185, 120], 288, '8');
    });

    test('parts wedged circles sideways when a column does not fit', () {
      _expectBubblesPacked([130, 130, 130], 460, '430511');
    });

    test('has no overlap with bubbles at any phone width', () {
      const mixes = <List<double>>[
        [190, 190, 190],
        [190, 190, 180],
        [185, 180, 185, 120],
        [155, 120, 190, 155, 190],
      ];
      for (final width in <double>[288, 328, 374, 379, 398]) {
        for (final diameters in mixes) {
          for (var ids = 0; ids < 20; ids++) {
            _expectBubblesPacked(diameters, width, '$ids');
          }
        }
      }
    });

    test('keeps the ids, the order and the diameters', () {
      final items = _items([60, 80, 50]);
      final circles = CirclePacking.layout(
        items: items,
        width: 300,
        height: 300,
      );
      expect([for (final c in circles) c.id], ['c0', 'c1', 'c2']);
      expect([for (final c in circles) c.diameter], [60, 80, 50]);
    });

    test('puts a lone circle at the centre of the box', () {
      final circle = CirclePacking.layout(
        items: _items([80]),
        width: 360,
        height: 200,
      ).single;
      expect(circle.x, closeTo(180, 0.5));
      expect(circle.y, closeTo(100, 0.5));
    });

    test('gathers the circles around the centre', () {
      final circles = CirclePacking.layout(
        items: _items([60, 60, 60]),
        width: 400,
        height: 400,
      );
      final centerX = circles.map((c) => c.x).reduce((a, b) => a + b) / 3;
      final centerY = circles.map((c) => c.y).reduce((a, b) => a + b) / 3;
      expect(centerX, closeTo(200, 10));
      expect(centerY, closeTo(200, 10));
    });
  });

  group('determinism', () {
    test('the same input gives the same layout', () {
      final items = _items(_mixes(5)['waiting']!);
      expect(
        CirclePacking.layout(items: items, width: 320, height: 240),
        CirclePacking.layout(items: items, width: 320, height: 240),
      );
    });

    test('stepping by hand ends in the identical layout of layout()', () {
      for (final box in _boxes) {
        for (final mix in _mixes(5).values) {
          final items = _items(mix);
          final packing = _packing(items, box: box);
          _settle(packing);
          expect(
            packing.circles,
            CirclePacking.layout(items: items, width: box.$1, height: box.$2),
          );
        }
      }
    });

    test('the start of a circle does not depend on the other circles', () {
      final alone = _packing(_items([60]));
      final withOthers = _packing(_items([60, 50, 70]));
      expect(withOthers.circles.first, alone.circles.first);
    });

    test('another seed gives another layout that is just as valid', () {
      final items = _items(_mixes(5)['one big']!);
      final first = CirclePacking.layout(
        items: items,
        width: 300,
        height: 300,
        seed: 1,
      );
      final second = CirclePacking.layout(
        items: items,
        width: 300,
        height: 300,
        seed: 2,
      );
      expect(second, isNot(first));
      _expectPacked(first, 300, 300);
      _expectPacked(second, 300, 300);
    });

    test('no two circles start on the same point, inside the box', () {
      for (var seed = 0; seed < 200; seed++) {
        final circles = _packing(
          _items(List.filled(5, 50)),
          seed: seed,
        ).circles;
        for (var i = 0; i < circles.length; i++) {
          expect(circles[i].x - circles[i].radius, greaterThanOrEqualTo(0));
          expect(circles[i].x + circles[i].radius, lessThanOrEqualTo(300));
          for (var j = i + 1; j < circles.length; j++) {
            expect(_distance(circles[i], circles[j]), greaterThan(0.5));
          }
        }
      }
    });
  });

  group('settling', () {
    test('the first steps move and the packing is not settled at once', () {
      final packing = _packing(_items([60, 60, 60]));
      expect(packing.settled, isFalse);
      expect(packing.stepCount, 0);
      expect(packing.step(), isTrue);
      expect(packing.stepCount, 1);
    });

    test('a settled packing sleeps: step does nothing and returns false', () {
      final packing = _packing(_items([60, 70, 50]));
      _settle(packing);
      final steps = packing.stepCount;
      final circles = packing.circles;
      expect(packing.step(), isFalse);
      expect(packing.step(), isFalse);
      expect(packing.settled, isTrue);
      expect(packing.stepCount, steps);
      expect(packing.circles, circles);
    });

    test('an input that cannot fit is settled at the step cap, inside', () {
      final packing = _packing(_items(List.filled(5, 150)), box: (200, 200));
      _settle(packing);
      expect(packing.stepCount, CirclePacking.maxSteps);
      for (final circle in packing.circles) {
        expect(circle.x, inInclusiveRange(75, 125));
        expect(circle.y, inInclusiveRange(75, 125));
      }
    });

    test('circles that stand on the same point never turn into NaN', () {
      final circles = CirclePacking.layout(
        items: _items([60, 60]),
        width: 60,
        height: 60,
      );
      for (final circle in circles) {
        expect(circle.x.isFinite && circle.y.isFinite, isTrue);
        expect((circle.x, circle.y), (30, 30));
      }
    });

    test('a circle wider than the box sits at its centre', () {
      final circle = CirclePacking.layout(
        items: _items([120]),
        width: 100,
        height: 100,
      ).single;
      expect((circle.x, circle.y), (50, 50));
    });
  });

  group('update', () {
    test(
      'a removed circle vanishes, the others keep their place and re-pack',
      () {
        final packing = _packing(_items(_mixes(5)['waiting']!));
        _settle(packing);
        final before = packing.circles;

        packing.update([
          for (final item in _items(_mixes(5)['waiting']!))
            if (item.id != 'c2') item,
        ]);

        expect(packing.settled, isFalse);
        expect(packing.stepCount, 0);
        expect(packing.circles, [
          for (final circle in before)
            if (circle.id != 'c2') circle,
        ]);
        _settle(packing);
        expect(packing.stepCount, lessThan(CirclePacking.maxSteps));
        expect(packing.circles.map((c) => c.id), ['c0', 'c1', 'c3', 'c4']);
        _expectPacked(packing.circles, 300, 300);
      },
    );

    test('a removed circle leaves room: the rest moves towards the centre', () {
      final packing = _packing(_items([80, 80]), box: (400, 400));
      _settle(packing);
      packing.update(_items([80]));
      _settle(packing);
      final circle = packing.circles.single;
      expect(circle.x, closeTo(200, 0.5));
      expect(circle.y, closeTo(200, 0.5));
    });

    test(
      'an added circle is seeded by its id and the packing settles again',
      () {
        final grown = [
          ..._items([60, 70, 50]),
          const CirclePackingItem('new', 64),
        ];
        final results = [
          for (var i = 0; i < 2; i++)
            () {
              final packing = _packing(_items([60, 70, 50]));
              _settle(packing);
              final before = packing.circles;
              packing.update(grown);
              expect(packing.circles.take(3), before);
              expect(packing.circles.last.id, 'new');
              _settle(packing);
              expect(packing.stepCount, lessThan(CirclePacking.maxSteps));
              _expectPacked(packing.circles, 300, 300);
              return packing.circles;
            }(),
        ];
        expect(results[0], results[1]);
      },
    );

    test('a circle that keeps its id takes its new diameter in place', () {
      final packing = _packing(_items([60, 60]));
      _settle(packing);
      final before = packing.circles;
      packing.update(_items([60, 90]));
      expect(packing.circles.first, before.first);
      expect(packing.circles.last.x, before.last.x);
      expect(packing.circles.last.diameter, 90);
      _settle(packing);
      _expectPacked(packing.circles, 300, 300);
    });

    test('a packing woken mid-flight re-packs from where it was', () {
      final packing = _packing(_items([60, 70, 50, 40]));
      for (var i = 0; i < 5; i++) {
        packing.step();
      }
      packing.update(_items([60, 70, 50]));
      _settle(packing);
      _expectPacked(packing.circles, 300, 300);
    });

    test('is the same whether it follows a packing or starts from it', () {
      final one = _packing(_items([60, 70, 50]));
      final two = _packing(_items([60, 70, 50]));
      _settle(one);
      _settle(two);
      one.update(_items([60, 50]));
      two.update(_items([60, 50]));
      _settle(one);
      _settle(two);
      expect(one.circles, two.circles);
    });
  });

  group('limits', () {
    test('no circle is not a packing', () {
      expect(() => _packing(const []), throwsA(isA<AssertionError>()));
    });

    test('more than five circles is not a packing', () {
      expect(
        () => _packing(_items(List.filled(6, 30))),
        throwsA(isA<AssertionError>()),
      );
    });

    test('update holds the same limit', () {
      final packing = _packing(_items([30, 30]));
      expect(
        () => packing.update(_items(List.filled(6, 30))),
        throwsA(isA<AssertionError>()),
      );
      expect(() => packing.update(const []), throwsA(isA<AssertionError>()));
    });

    test('the ids must be unique', () {
      expect(
        () => _packing(const [
          CirclePackingItem('a', 30),
          CirclePackingItem('a', 40),
        ]),
        throwsA(isA<AssertionError>()),
      );
    });

    test('a diameter must be positive', () {
      expect(
        () => _packing(const [CirclePackingItem('a', 0)]),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('PackedCircle', () {
    test('compares by value', () {
      expect(
        const PackedCircle('a', 1, 2, 3),
        const PackedCircle('a', 1, 2, 3),
      );
      expect(
        const PackedCircle('a', 1, 2, 3).hashCode,
        const PackedCircle('a', 1, 2, 3).hashCode,
      );
      expect(
        const PackedCircle('a', 1, 2, 3),
        isNot(const PackedCircle('a', 1.5, 2, 3)),
      );
      expect(const PackedCircle('a', 1, 2, 3).radius, 1.5);
    });
  });
}
