import 'dart:math' as math;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/liquid_fill_painter.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _color = Color(0xFF3A1DB4);
const _size = Size(160, 128);
const _radius = BorderRadius.all(Radius.circular(AppRadius.tile));

LiquidFillPainter _painter({
  double level = 0.5,
  double phase = 0,
  double amplitude = AppSizes.liquidWaveAmplitude,
}) {
  return LiquidFillPainter(
    level: AlwaysStoppedAnimation(level),
    phase: AlwaysStoppedAnimation(phase),
    color: _color,
    borderRadius: _radius,
    amplitude: amplitude,
  );
}

typedef _Drawn = ({Path path, Paint paint});

List<RecordedInvocation> _record(LiquidFillPainter painter, [Size? size]) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size ?? _size);
  return canvas.invocations;
}

List<_Drawn> _paths(List<RecordedInvocation> invocations) => [
  for (final call in invocations)
    if (call.invocation.memberName == #drawPath)
      (
        path: call.invocation.positionalArguments[0] as Path,
        paint: call.invocation.positionalArguments[1] as Paint,
      ),
];

/// The y of the front surface at [x] for a wave at [phase] around [surface].
double _surfaceAt(double x, double surface, double phase) =>
    surface -
    AppSizes.liquidWaveAmplitude *
        math.sin(2 * math.pi * (x / AppSizes.liquidWaveLength + phase));

void main() {
  group('LiquidFillPainter', () {
    test('draws a back wave at decor.liquid-back under a front wave', () {
      final drawn = _paths(_record(_painter()));

      expect(drawn, hasLength(2));
      expect(drawn[0].paint.color.a, closeTo(AppDecor.liquidBack, 0.01));
      expect(
        drawn[0].paint.color.withValues(alpha: 1).toARGB32(),
        _color.toARGB32(),
      );
      expect(drawn[1].paint.color.toARGB32(), _color.toARGB32());
    });

    test('clips both waves to the rounded box', () {
      final invocations = _record(_painter());
      final clip = invocations.singleWhere(
        (call) => call.invocation.memberName == #clipRRect,
      );

      expect(
        clip.invocation.positionalArguments[0],
        _radius.toRRect(Offset.zero & _size),
      );
      final clipAt = invocations.indexOf(clip);
      final firstPath = invocations.indexWhere(
        (call) => call.invocation.memberName == #drawPath,
      );
      expect(clipAt, lessThan(firstPath));
    });

    test('draws nothing when empty or in an empty box', () {
      expect(_paths(_record(_painter(level: 0))), isEmpty);
      expect(_paths(_record(_painter(level: -1))), isEmpty);
      expect(_paths(_record(_painter(), Size.zero)), isEmpty);
    });

    test('fills the whole box when full, with no wave left at the top', () {
      for (final level in [1.0, 2.0]) {
        final front = _paths(_record(_painter(level: level))).last.path;

        expect(front.getBounds(), Offset.zero & _size);
        expect(front.contains(const Offset(1, 1)), isTrue);
        expect(front.contains(Offset(_size.width - 1, 1)), isTrue);
      }
    });

    test('rises and falls by the amplitude around the level', () {
      const phase = 0.1;
      final front = _paths(_record(_painter(phase: phase))).last.path;
      final surface = _size.height / 2;

      for (final x in [10.0, 30.0, 52.0, 97.0, 140.0]) {
        final y = _surfaceAt(x, surface, phase);
        expect(front.contains(Offset(x, y + 1)), isTrue, reason: 'x $x');
        expect(front.contains(Offset(x, y - 1)), isFalse, reason: 'x $x');
      }
      final bounds = front.getBounds();
      expect(bounds.top, closeTo(surface - AppSizes.liquidWaveAmplitude, 0.1));
    });

    test('moves the front wave one wave length per turn, to the start', () {
      final surface = _size.height / 2;
      final quarter = _paths(_record(_painter(phase: 0.25))).last.path;

      // A quarter turn brings the crest of x = a quarter wave to x = 0.
      final crest = surface - AppSizes.liquidWaveAmplitude;
      expect(quarter.contains(Offset(1, crest + 1)), isTrue);
      expect(
        quarter.contains(Offset(AppSizes.liquidWaveLength / 2, surface - 1)),
        isFalse,
      );

      final whole = _paths(_record(_painter(phase: 1))).last.path;
      final none = _paths(_record(_painter())).last.path;
      expect(whole.getBounds(), none.getBounds());
    });

    test('keeps the back wave half a wave from the front one', () {
      final drawn = _paths(_record(_painter()));
      final surface = _size.height / 2;
      const x = AppSizes.liquidWaveLength / 4;
      final crest = surface - AppSizes.liquidWaveAmplitude;
      final trough = surface + AppSizes.liquidWaveAmplitude;

      expect(drawn.last.path.contains(Offset(x, crest + 1)), isTrue);
      expect(drawn.first.path.contains(Offset(x, trough - 1)), isFalse);
      expect(drawn.first.path.contains(Offset(x, trough + 1)), isTrue);
    });

    test('draws a flat surface with no amplitude', () {
      final front = _paths(_record(_painter(amplitude: 0))).last.path;
      final surface = _size.height / 2;

      expect(
        front.getBounds(),
        Rect.fromLTRB(0, surface, _size.width, _size.height),
      );
    });

    test('flattens the waves near empty so they stay in the box', () {
      final front = _paths(_record(_painter(level: 0.01))).last.path;

      expect(front.getBounds().bottom, _size.height);
      expect(
        front.getBounds().top,
        greaterThanOrEqualTo(_size.height * 0.98 - 1e-9),
      );
    });

    test('reuses its two paths on every frame', () {
      final painter = _painter();
      final first = _paths(_record(painter)).map((d) => d.path).toList();
      final second = _paths(_record(painter)).map((d) => d.path).toList();

      expect(identical(first[0], second[0]), isTrue);
      expect(identical(first[1], second[1]), isTrue);
    });

    test('repaints when its level or phase changes, without a rebuild', () {
      final level = ValueNotifier(0.5);
      final phase = ValueNotifier<double>(0);
      addTearDown(level.dispose);
      addTearDown(phase.dispose);
      final painter = LiquidFillPainter(
        level: level,
        phase: phase,
        color: _color,
        borderRadius: _radius,
      );
      var repaints = 0;
      void count() => repaints++;
      painter.addListener(count);
      addTearDown(() => painter.removeListener(count));

      level.value = 0.4;
      phase.value = 0.3;

      expect(repaints, 2);
    });

    test('asks for a repaint only when an input changes', () {
      final level = ValueNotifier(0.5);
      final phase = ValueNotifier<double>(0);
      addTearDown(level.dispose);
      addTearDown(phase.dispose);
      LiquidFillPainter painter({Color color = _color, double amplitude = 4}) =>
          LiquidFillPainter(
            level: level,
            phase: phase,
            color: color,
            borderRadius: _radius,
            amplitude: amplitude,
          );

      expect(painter().shouldRepaint(painter()), isFalse);
      expect(
        painter().shouldRepaint(painter(color: const Color(0xFFD8E8FF))),
        isTrue,
      );
      expect(painter().shouldRepaint(painter(amplitude: 0)), isTrue);
    });

    test('needs a non-negative amplitude and a positive wave length', () {
      expect(() => _painter(amplitude: -1), throwsAssertionError);
      expect(
        () => LiquidFillPainter(
          level: const AlwaysStoppedAnimation(0.5),
          phase: const AlwaysStoppedAnimation(0),
          color: _color,
          borderRadius: _radius,
          waveLength: 0,
        ),
        throwsAssertionError,
      );
    });
  });
}
