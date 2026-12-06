import 'dart:math' as math;

import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/painting.dart';

/// Strokes [outline] as dashes on [canvas]: a dash is [AppSizes.dash] and a gap
/// [AppSizes.dashGap] times [width], so the pattern scales with the stroke.
///
/// [outline] is the path of the stroke centre, so a caller that wants the
/// stroke inside its box deflates the box by half of [width] first.
///
/// [width] must be positive: a dash and a gap are multiples of it, so a zero
/// width has no pattern to repeat. A release build draws nothing for it.
void paintDashedOutline(
  Canvas canvas,
  RRect outline, {
  required Color color,
  required double width,
}) {
  assert(width > 0, 'A dashed outline needs a positive stroke width.');
  if (width <= 0) return;
  paintDashedPath(
    canvas,
    Path()..addRRect(outline),
    color: color,
    width: width,
    dash: width * AppSizes.dash,
    gap: width * AppSizes.dashGap,
  );
}

/// Strokes [path] as dashes on [canvas]: [dash] on, then [gap] off, from the
/// start of each contour, [width] wide, with [join] where a dash turns a
/// corner.
void paintDashedPath(
  Canvas canvas,
  Path path, {
  required Color color,
  required double width,
  required double dash,
  required double gap,
  StrokeJoin join = StrokeJoin.miter,
}) {
  assert(dash > 0 && gap >= 0, 'A dash pattern needs a positive dash.');
  if (dash <= 0) return;
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeJoin = join
    ..strokeWidth = width;
  for (final metric in path.computeMetrics()) {
    for (var start = 0.0; start < metric.length; start += dash + gap) {
      canvas.drawPath(
        metric.extractPath(start, math.min(start + dash, metric.length)),
        paint,
      );
    }
  }
}
