import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/dashed_outline.dart';
import 'package:compapp_design/src/foundation/empty_illustration.dart';
import 'package:compapp_design/src/foundation/empty_illustration_palette.dart';
import 'package:compapp_design/src/foundation/illustration_box.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/rendering.dart';

/// Draws an [EmptyIllustration] fitted in its size: the glow under it (a
/// radial gradient, no blur), then each box back to front.
///
/// A box that is missing has light faces, the details on its front face and
/// a dashed iris outline (`size.wire-dash` on, `size.wire-dash-gap` off,
/// `size.illustration-stroke` wide), standing still: the marching dashes of
/// the artboard are left out, so it costs nothing per frame. Furniture is
/// solid, with the white edge of the Glasshouse.
///
/// It holds no clock and repaints only when it is handed another scene or
/// palette. No `saveLayer` and no blur.
class EmptyIllustrationPainter extends CustomPainter {
  const new({required this.illustration, required this.palette});

  final EmptyIllustration illustration;
  final EmptyIllustrationPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final projection = IsometricProjection.fitting(
      illustration.bounds,
      size,
      margin: AppSizes.illustrationStroke,
    );
    _glow(canvas, projection);
    for (final box in illustration.boxes) {
      _box(canvas, projection, box);
    }
  }

  void _glow(Canvas canvas, IsometricProjection projection) {
    final oval = illustration.glow;
    final scale = projection.scale;
    final centre = projection.origin + oval.center * scale;
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..scale(oval.width / 2 * scale, oval.height / 2 * scale)
      ..drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, 1, [
            palette.glow,
            palette.glow.withValues(alpha: 0),
          ]),
      )
      ..restore();
  }

  void _box(
    Canvas canvas,
    IsometricProjection projection,
    IllustrationBox standing,
  ) {
    final box = standing.box;
    final faces = box.faces(projection);
    final [front, side, top] = faces;
    final Paint? edge;
    switch (standing.furniture) {
      case final kind?:
        final colour = palette.house.furniture[kind]!;
        _fill(canvas, front, palette.house.front(colour));
        _fill(canvas, side, palette.house.side(colour));
        _fill(canvas, top, colour);
        edge = Paint()
          ..color = palette.house.edge
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = AppSizes.houseEdge * projection.scale;
      case null:
        _fill(canvas, front, palette.front);
        _fill(canvas, side, palette.side);
        _fill(canvas, top, palette.top);
        edge = null;
    }

    if (standing.marks.isNotEmpty) {
      final scale = projection.scale;
      final outline = Paint()
        ..color = palette.stroke
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = AppSizes.illustrationStroke / scale;
      canvas
        ..save()
        ..transform(
          projection.frontFaceTransform(box.plan.bottomLeft, height: box.base),
        );
      for (final mark in standing.marks) {
        final path = mark.round
            ? (Path()..addOval(mark.bounds))
            : (Path()..addRect(mark.bounds));
        canvas
          ..drawPath(path, Paint()..color = palette.tones[mark.tone]!)
          ..drawPath(path, outline);
      }
      canvas.restore();
    }

    for (final face in faces) {
      final path = Path()..addPolygon(face, true);
      if (edge != null) {
        canvas.drawPath(path, edge);
      } else {
        paintDashedPath(
          canvas,
          path,
          color: palette.stroke,
          width: AppSizes.illustrationStroke,
          dash: AppSizes.wireDash,
          gap: AppSizes.wireDashGap,
          join: StrokeJoin.round,
        );
      }
    }
  }

  void _fill(Canvas canvas, List<Offset> face, Color colour) {
    canvas.drawPath(Path()..addPolygon(face, true), Paint()..color = colour);
  }

  @override
  bool shouldRepaint(EmptyIllustrationPainter oldDelegate) =>
      oldDelegate.illustration != illustration ||
      oldDelegate.palette != palette;
}
