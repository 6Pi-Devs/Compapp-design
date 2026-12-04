import 'dart:math' as math;

import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// Draws a liquid that fills a rounded box from the bottom up to a level: a
/// back wave in [color] at `AppDecor.liquidBack` behind a front wave in
/// [color], both clipped to [borderRadius].
///
/// [level] (0 empty, 1 full) and [phase] (one turn of the wave, 0 to 1) are
/// listened to, so a running liquid repaints only this painter and never
/// rebuilds a widget. The painter holds no clock: whoever owns the ticker
/// drives [phase], and the level comes from a prop. The two wave paths are
/// kept and reset on each paint, so a frame allocates no path.
///
/// The waves rise and fall by [amplitude] around the level and move one
/// wave length per turn of [phase], the front one to the start and the back
/// one to the end, half a wave apart. An [amplitude] of 0 draws a flat
/// surface. Near empty and near full the waves flatten, so an empty liquid
/// draws nothing and a full one fills the whole box.
class LiquidFillPainter extends CustomPainter {
  new({
    required this.level,
    required this.phase,
    required this.color,
    required this.borderRadius,
    this.amplitude = AppSizes.liquidWaveAmplitude,
    this.waveLength = AppSizes.liquidWaveLength,
  }) : assert(amplitude >= 0, 'amplitude must not be negative'),
       assert(waveLength > 0, 'waveLength must be positive'),
       super(repaint: Listenable.merge([level, phase]));

  /// How full the box is, from 0 to 1. Values outside are clamped.
  final ValueListenable<double> level;

  /// Where the waves are in their loop, in turns: 0 and 1 draw the same.
  final ValueListenable<double> phase;

  final Color color;
  final BorderRadius borderRadius;
  final double amplitude;
  final double waveLength;

  final Path _back = Path();
  final Path _front = Path();

  /// Points per wave length. Twenty-four segments keep a sine smooth at the
  /// size of a tile, with a few dozen points per path.
  static const int _segmentsPerWave = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = level.value.clamp(0.0, 1.0);
    if (fill == 0 || size.isEmpty) return;

    final height = size.height;
    final surface = height * (1 - fill);
    final swell = math.min(
      amplitude,
      math.min(height * fill, height * (1 - fill)),
    );

    canvas
      ..save()
      ..clipRRect(borderRadius.toRRect(Offset.zero & size));
    final turn = phase.value % 1;
    _wave(_back, size, surface, swell, -turn + 0.5);
    _wave(_front, size, surface, swell, turn);
    canvas
      ..drawPath(
        _back,
        Paint()..color = color.withValues(alpha: color.a * AppDecor.liquidBack),
      )
      ..drawPath(_front, Paint()..color = color)
      ..restore();
  }

  /// Resets [path] to the liquid under a sine of [swell] around [surface],
  /// shifted by [shift] wave lengths towards the start.
  void _wave(Path path, Size size, double surface, double swell, double shift) {
    path
      ..reset()
      ..moveTo(0, size.height);
    if (swell == 0) {
      path
        ..lineTo(0, surface)
        ..lineTo(size.width, surface);
    } else {
      final step = waveLength / _segmentsPerWave;
      for (var x = 0.0; ; x += step) {
        final at = math.min(x, size.width);
        final angle = 2 * math.pi * (at / waveLength + shift);
        path.lineTo(at, surface - swell * math.sin(angle));
        if (at == size.width) break;
      }
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  bool shouldRepaint(LiquidFillPainter oldDelegate) =>
      oldDelegate.level != level ||
      oldDelegate.phase != phase ||
      oldDelegate.color != color ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.waveLength != waveLength;
}
