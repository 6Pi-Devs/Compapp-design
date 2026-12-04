import 'dart:math' as math;

import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/foundation/wireframe_house.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// Draws [house] as a wireframe: every face and floor filled with a light
/// tint and outlined with marching dashes (`size.wire-dash` on,
/// `size.wire-dash-gap` off, `size.wire-stroke` wide), and a scan band that
/// sweeps the floor.
///
/// [march] (one loop of the dashes, 0 to 1, in which they move two dash
/// periods) and [scan] (where the band is, 0 at the left edge of the scan
/// area and 1 at the right one) are listened to, so a running loader
/// repaints only this painter. The painter holds no clock. A null [scan]
/// draws no band.
///
/// The outline is projected once per size and kept: a frame only walks
/// the kept polygons to place the dashes, without measuring a path. Faces
/// are dashed in screen pixels; floors and the band are drawn in plan units
/// under the floor transform, so their strokes and dashes shear with the
/// plan as on the artboard.
class HouseOutlinePainter extends CustomPainter {
  new({
    required this.house,
    required this.march,
    required this.scan,
    required this.strokeColor,
    required this.faceColor,
    required this.floorColor,
    required this.scanColor,
  }) : super(repaint: Listenable.merge([march, ?scan]));

  final WireframeHouse house;
  final ValueListenable<double> march;
  final ValueListenable<double>? scan;

  /// The dashes, such as iris.
  final Color strokeColor;

  /// The tint of the faces of the boxes.
  final Color faceColor;

  /// The tint of the floors, a little stronger than [faceColor].
  final Color floorColor;

  /// The scan band.
  final Color scanColor;

  /// Segments that round each corner of a floor: enough for a 3 unit radius.
  static const int _cornerSegments = 3;

  /// The dashes move two dash periods per loop, as the CSS
  /// `stroke-dashoffset: -20` of the artboard over a period of 10.
  static const int _periodsPerLoop = 2;

  _Layout? _layout;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final layout = _layout?.size == size
        ? _layout!
        : _layout = _Layout(
            house,
            size,
            margin: AppSizes.wireStroke / 2,
            cornerSegments: _cornerSegments,
          );

    const period = AppSizes.wireDash + AppSizes.wireDashGap;
    final shift = (march.value * _periodsPerLoop % 1) * period;
    final unit = layout.projection.scale;
    Paint dashes(double width) => Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width;

    final facePaint = Paint()..color = faceColor;
    final faceStroke = dashes(AppSizes.wireStroke);
    void faces(List<_Polyline> polylines) {
      for (final face in polylines) {
        canvas
          ..drawPath(face.path, facePaint)
          ..drawPath(_dash(face, AppSizes.wireDash, period, shift), faceStroke);
      }
    }

    faces(layout.under);

    canvas
      ..save()
      ..transform(layout.projection.floorTransform);
    final floorPaint = Paint()..color = floorColor;
    final floorStroke = dashes(AppSizes.wireStroke / unit);
    for (final floor in layout.floors) {
      canvas
        ..drawPath(floor.path, floorPaint)
        ..drawPath(
          _dash(floor, AppSizes.wireDash / unit, period / unit, shift / unit),
          floorStroke,
        );
    }
    if (scan case final scan?) {
      final area = house.scanArea;
      final travel = area.width - house.scanBandWidth;
      final left = area.left + travel * scan.value.clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTWH(left, area.top, house.scanBandWidth, area.height),
        Paint()..color = scanColor,
      );
    }
    canvas.restore();

    faces(layout.over);
  }

  /// The dashes of [line]: [dash] on, then off up to [period], the pattern
  /// moved forward along the line by [shift].
  Path _dash(_Polyline line, double dash, double period, double shift) {
    final dashes = Path();
    var segment = 0;
    for (var start = shift - period; start < line.length; start += period) {
      final from = math.max<double>(start, 0);
      final to = math.min(start + dash, line.length);
      if (to <= from) continue;
      while (line.at[segment + 1] < from) {
        segment++;
      }
      final begin = line.pointAt(segment, from);
      dashes.moveTo(begin.dx, begin.dy);
      while (line.at[segment + 1] < to) {
        segment++;
        final corner = line.points[segment];
        dashes.lineTo(corner.dx, corner.dy);
      }
      final end = line.pointAt(segment, to);
      dashes.lineTo(end.dx, end.dy);
    }
    return dashes;
  }

  @override
  bool shouldRepaint(HouseOutlinePainter oldDelegate) =>
      oldDelegate.house != house ||
      oldDelegate.march != march ||
      oldDelegate.scan != scan ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.faceColor != faceColor ||
      oldDelegate.floorColor != floorColor ||
      oldDelegate.scanColor != scanColor;
}

/// The outline of [WireframeHouse] projected for one size.
class _Layout {
  new(
    WireframeHouse house,
    this.size, {
    required double margin,
    required int cornerSegments,
  }) : projection = house.projectionFor(size, margin: margin) {
    under = [
      for (final box in house.under)
        for (final face in box.faces(projection)) _Polyline(face),
    ];
    over = [
      for (final box in house.over)
        for (final face in box.faces(projection)) _Polyline(face),
    ];
    floors = [
      for (final floor in house.floors)
        _Polyline(_rounded(floor, house.floorRadius, cornerSegments)),
    ];
  }

  final Size size;
  final IsometricProjection projection;
  late final List<_Polyline> under;
  late final List<_Polyline> over;

  /// In plan units, drawn under the floor transform.
  late final List<_Polyline> floors;

  /// The corners of [rect] rounded by [radius], each by [segments] straight
  /// segments, clockwise from the top left.
  static List<Offset> _rounded(Rect rect, double radius, int segments) {
    if (radius <= 0) {
      return [rect.topLeft, rect.topRight, rect.bottomRight, rect.bottomLeft];
    }
    final corners = [
      (rect.topLeft + Offset(radius, radius), math.pi),
      (rect.topRight + Offset(-radius, radius), -math.pi / 2),
      (rect.bottomRight + Offset(-radius, -radius), 0.0),
      (rect.bottomLeft + Offset(radius, -radius), math.pi / 2),
    ];
    return [
      for (final (centre, from) in corners)
        for (var i = 0; i <= segments; i++)
          centre +
              Offset.fromDirection(from + math.pi / 2 * i / segments, radius),
    ];
  }
}

/// A closed polygon with its fill path and the distance along it at each
/// point, so dashes are placed without measuring the path again.
class _Polyline {
  new(List<Offset> corners)
    : points = [...corners, corners.first],
      path = Path()..addPolygon(corners, true) {
    at = [0];
    for (var i = 1; i < points.length; i++) {
      at.add(at.last + (points[i] - points[i - 1]).distance);
    }
  }

  /// The corners, the first one repeated at the end to close it.
  final List<Offset> points;
  final Path path;

  /// Distance along the outline at each of [points].
  late final List<double> at;

  double get length => at.last;

  /// The point at [distance] along the outline, on the segment that starts
  /// at [segment].
  Offset pointAt(int segment, double distance) {
    final span = at[segment + 1] - at[segment];
    if (span == 0) return points[segment];
    final t = (distance - at[segment]) / span;
    return Offset.lerp(points[segment], points[segment + 1], t)!;
  }
}
