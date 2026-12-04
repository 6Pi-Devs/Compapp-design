import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/glasshouse_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The static layer of the Glasshouse for one [scene] in one [palette]:
/// recorded once into a [ui.Picture] and rasterized once into a [ui.Image]
/// per size and pixel ratio, then drawn as that image.
///
/// It draws, back to front: the glow under the house (a radial gradient, no
/// blur), the slab, the glass walls with their windows, the floors and the
/// hall, then the partitions, curbs and furniture of [GlasshouseScene.boxes].
/// No `saveLayer` and no blur, so the picture is pure Canvas and draws the
/// same on Skia and Impeller.
///
/// The picture alone would be replayed by the raster thread on every frame
/// anything else on the screen changes, which costs as much as the first
/// paint; the image costs one textured rectangle.
///
/// The owner keeps one for as long as the plan and the theme stay the same,
/// and [dispose]s it when either changes or the widget goes away. A new size
/// or pixel ratio records it again; nothing else does.
class GlasshouseStaticPicture {
  new({required this.scene, required this.palette});

  final GlasshouseScene scene;
  final GlasshousePalette palette;

  ui.Picture? _picture;
  ui.Image? _image;
  Size? _size;
  double? _pixelRatio;
  bool _disposed = false;

  /// How many times the picture has been recorded, for tests.
  int get recordings => _recordings;
  int _recordings = 0;

  /// The house fitted in [size] at [pixelRatio] device pixels per logical
  /// pixel, recorded and rasterized on the first call for that size and
  /// ratio.
  ui.Image imageFor(Size size, double pixelRatio) {
    assert(!_disposed, 'The static picture of the Glasshouse was disposed');
    final kept = _image;
    if (kept != null && _size == size && _pixelRatio == pixelRatio) {
      return kept;
    }
    _release();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);
    paint(canvas, size);
    final picture = _picture = recorder.endRecording();
    _recordings++;
    _size = size;
    _pixelRatio = pixelRatio;
    return _image = picture.toImageSync(
      (size.width * pixelRatio).ceil(),
      (size.height * pixelRatio).ceil(),
    );
  }

  /// Releases the picture and its image.
  void dispose() {
    _disposed = true;
    _release();
  }

  void _release() {
    _image?.dispose();
    _picture?.dispose();
    _image = null;
    _picture = null;
  }

  /// Draws the house fitted in [size] on [canvas]: what [imageFor]
  /// records.
  @visibleForTesting
  void paint(Canvas canvas, Size size) {
    final slab = scene.slab;
    final leftWall = scene.leftWall;
    final backWall = scene.backWall;
    if (size.isEmpty || slab == null || leftWall == null || backWall == null) {
      return;
    }
    final projection = scene.projectionFor(size, margin: AppSizes.houseEdge);
    final scale = projection.scale;
    final edge = Paint()
      ..color = palette.edge
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = AppSizes.houseEdge * scale;

    _glow(canvas, projection);

    void face(List<Offset> corners, Paint fill) {
      final path = Path()..addPolygon(corners, true);
      canvas
        ..drawPath(path, fill)
        ..drawPath(path, edge);
    }

    void box(IsometricBox box, Color top, {Color? slabTop}) {
      final [front, side, upper] = box.faces(projection);
      face(front, Paint()..color = palette.front(top));
      face(side, Paint()..color = palette.side(top));
      face(upper, Paint()..color = slabTop ?? top);
    }

    box(slab, palette.structure, slabTop: palette.slab);

    Paint glass(List<Offset> corners) {
      final bounds = (Path()..addPolygon(corners, false)).getBounds();
      return Paint()
        ..shader = ui.Gradient.linear(bounds.topCenter, bounds.bottomCenter, [
          palette.wallTop,
          palette.wallBottom,
        ]);
    }

    // The left wall shows its side face to the room, the back wall its
    // front face; the other faces are its ends.
    final [leftEnd, leftInner, leftTop] = leftWall.faces(projection);
    face(leftEnd, Paint()..color = palette.front(palette.structure));
    face(leftInner, glass(leftInner));
    face(leftTop, Paint()..color = palette.structure);
    final [backInner, backEnd, backTop] = backWall.faces(projection);
    face(backInner, glass(backInner));
    face(backEnd, Paint()..color = palette.side(palette.structure));
    face(backTop, Paint()..color = palette.structure);

    for (final window in scene.windows) {
      face(
        window.corners(projection),
        Paint()..color = window.sky ? palette.sky : palette.window,
      );
    }

    canvas
      ..save()
      ..transform(projection.floorTransform);
    final floorEdge = Paint()
      ..color = palette.edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.houseEdge;
    final floorFill = Paint()..color = palette.floor;
    for (final floor in [?scene.hall, ...scene.floors]) {
      final rounded = RRect.fromRectAndRadius(
        floor,
        const Radius.circular(GlasshouseScene.floorRadius),
      );
      canvas
        ..drawRRect(rounded, floorFill)
        ..drawRRect(rounded, floorEdge);
    }
    if (scene.runner case final runner?) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          runner,
          const Radius.circular(GlasshouseScene.runnerRadius),
        ),
        Paint()..color = palette.runner,
      );
    }
    canvas.restore();

    for (final standing in scene.boxes) {
      final top = switch (standing.furniture) {
        final kind? => palette.furniture[kind]!,
        null => palette.structure,
      };
      box(standing.box, top);
    }
  }

  /// The glow under the house: an oval whose colour fades out towards its
  /// edge and past it,
  /// drawn as a radial gradient on a circle stretched to the oval.
  void _glow(Canvas canvas, IsometricProjection projection) {
    final oval = scene.glow;
    final scale = projection.scale;
    final centre = projection.origin + oval.center * scale;
    const reach = GlasshouseScene.glowReach;
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..scale(oval.width / 2 * scale, oval.height / 2 * scale)
      ..drawCircle(
        Offset.zero,
        reach,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            reach,
            [palette.glow, palette.glow, palette.glow.withValues(alpha: 0)],
            [0, GlasshouseScene.glowCore, 1],
          ),
      )
      ..restore();
  }
}
