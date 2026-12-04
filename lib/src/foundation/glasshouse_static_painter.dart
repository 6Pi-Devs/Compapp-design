import 'package:compapp_design/src/foundation/glasshouse_static_picture.dart';
import 'package:flutter/rendering.dart';

/// Draws the static layer of the Glasshouse: the kept image of [picture],
/// recorded and rasterized once per size at [pixelRatio].
///
/// It repaints only when it is handed another [picture] (the plan or the
/// theme changed) or another [pixelRatio], or its size changes, so a rebuild
/// with the same data paints nothing. Put it in its own `RepaintBoundary`,
/// under the animated layer.
class GlasshouseStaticPainter extends CustomPainter {
  const new(this.picture, {required this.pixelRatio});

  final GlasshouseStaticPicture picture;

  /// Device pixels per logical pixel, the resolution of the image.
  final double pixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final image = picture.imageFor(size, pixelRatio);
    final pixels = Size(image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(
      image,
      Offset.zero & pixels,
      Offset.zero & pixels / pixelRatio,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(GlasshouseStaticPainter oldDelegate) =>
      oldDelegate.picture != picture || oldDelegate.pixelRatio != pixelRatio;
}
