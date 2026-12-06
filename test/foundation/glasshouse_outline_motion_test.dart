import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glasshouse_outline_motion.dart';
import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';

const _ms = Duration(milliseconds: 1);

Map<String, double> _at(GlasshouseOutlineMotion outline, Duration now) => {
  for (final (id, alpha) in outline.outlinesAt(now)) id: alpha,
};

void main() {
  group('GlasshouseOutlineMotion', () {
    test('fades over motion.room-outline, eased, by default', () {
      final outline = GlasshouseOutlineMotion(null);
      expect(outline.length, AppMotion.roomOutline);
      expect(outline.curve, AppMotion.roomOutlineCurve);
    });

    test('outlines the room selected at the start at once', () {
      final outline = GlasshouseOutlineMotion('a');
      expect(outline.selected, 'a');
      expect(_at(outline, Duration.zero), {'a': 1});
      expect(outline.settledAt(Duration.zero), isTrue);
    });

    test('draws nothing and is settled with no selection', () {
      final outline = GlasshouseOutlineMotion(null);
      expect(_at(outline, Duration.zero), isEmpty);
      expect(outline.settledAt(Duration.zero), isTrue);
    });

    test('fades the new room in and the old one out', () {
      final outline = GlasshouseOutlineMotion('a')..curve = Curves.linear;
      const start = Duration(seconds: 1);
      outline.select('b', start);
      expect(outline.selected, 'b');

      final half = start + AppMotion.roomOutline ~/ 2;
      final midway = _at(outline, half);
      expect(midway['a'], closeTo(0.5, 0.01));
      expect(midway['b'], closeTo(0.5, 0.01));
      expect(outline.settledAt(half), isFalse);

      final end = start + AppMotion.roomOutline;
      expect(_at(outline, end), {'b': 1});
      expect(outline.settledAt(end), isTrue);
    });

    test('clearing the selection fades the outline out', () {
      final outline = GlasshouseOutlineMotion('a');
      outline.select(null, Duration.zero);
      expect(outline.selected, isNull);
      expect(_at(outline, Duration.zero), {'a': 1});
      expect(_at(outline, AppMotion.roomOutline), isEmpty);
    });

    test('a change midway fades on from where the outline was', () {
      final outline = GlasshouseOutlineMotion(null)..curve = Curves.linear;
      outline.select('a', Duration.zero);
      final quarter = AppMotion.roomOutline ~/ 4;
      outline.select(null, quarter);
      expect(_at(outline, quarter)['a'], closeTo(0.25, 0.01));
      expect(_at(outline, quarter * 3)['a'], closeTo(0.125, 0.01));
      expect(_at(outline, quarter + AppMotion.roomOutline), isEmpty);
    });

    test('selecting the same room again changes nothing', () {
      final outline = GlasshouseOutlineMotion('a');
      outline.select('a', const Duration(seconds: 3));
      expect(outline.settledAt(const Duration(seconds: 3)), isTrue);
      expect(_at(outline, const Duration(seconds: 3)), {'a': 1});
    });

    test('under reduce motion it takes the length it is given', () {
      final outline = GlasshouseOutlineMotion(null)
        ..length = AppMotion.roomOutlineReduced.duration;
      outline.select('a', Duration.zero);
      final length = AppMotion.roomOutlineReduced.duration;
      expect(outline.settledAt(length - _ms), isFalse);
      expect(outline.settledAt(length), isTrue);
    });
  });
}
