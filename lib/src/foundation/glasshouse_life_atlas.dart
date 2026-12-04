import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/glasshouse_life.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/glyph_path.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/glasshouse_beacon.dart';
import 'package:compapp_design/src/models/member_view.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A part of the animated layer that has a picture of its own: the light
/// pool and the orb of a member, the beacon of a running item, the lit
/// windows of a room.
enum GlasshousePart {
  pool,
  windows,
  orb,
  beacon;

  /// The parts [dweller] is drawn with.
  static List<GlasshousePart> of(GlasshouseDweller dweller) =>
      switch (dweller) {
        GlasshouseOrb() => const [pool, orb],
        GlasshouseBeaconSpot() => const [beacon],
        GlasshouseGlow() => const [windows],
      };
}

/// One picture of the atlas: a part of a dweller.
typedef GlasshousePiece = (GlasshouseDweller dweller, GlasshousePart part);

/// Where one picture sits in the atlas: its [source] rect in atlas pixels,
/// and the [anchor] inside it (in the same pixels) that goes on the point of
/// the picture in the house ([GlasshouseLifeAtlas.anchorOf]).
@immutable
class GlasshouseAtlasCell {
  const new({required this.source, required this.anchor});

  final Rect source;
  final Offset anchor;
}

/// The pictures of the animated layer of the Glasshouse, drawn once and
/// rasterized into one atlas image, so a frame draws the whole layer with a
/// single `drawAtlas`: each pool, orb, beacon and set of lit windows is a
/// cell of the image, moved, scaled and faded per frame by its transform and
/// its colour.
///
/// Drawn part by part on every frame, the layer cost about 35 µs of raster
/// per draw call on Impeller, two dozen calls for three people and two
/// items; the atlas is one call, whoever is home.
///
/// Every cell is drawn at full presence and at the size the house shows it,
/// with no blur and no `saveLayer`; a pool is clipped to its room. The owner
/// keeps one atlas for as long as the dwellers, the size and the palette stay
/// the same, and [dispose]s it.
class GlasshouseLifeAtlas {
  ui.Image? _image;
  Map<GlasshousePiece, GlasshouseAtlasCell> _cells = const {};
  List<GlasshouseDweller> _dwellers = const [];
  Object? _key;
  bool _disposed = false;

  /// How many times the atlas has been drawn, for tests.
  @visibleForTesting
  int get bakes => _bakes;
  int _bakes = 0;

  /// The atlas of [dwellers] of [plan] at [pixels] device pixels per house
  /// unit in [palette], drawn on the first call for them and kept until one
  /// of them changes.
  (ui.Image, Map<GlasshousePiece, GlasshouseAtlasCell>) of(
    List<GlasshouseDweller> dwellers, {
    required GlasshousePlan plan,
    required double pixels,
    required GlasshouseLifePalette palette,
  }) {
    assert(!_disposed, 'The atlas of the Glasshouse was disposed');
    final key = (plan, pixels, palette);
    final kept = _image;
    if (kept != null && key == _key && listEquals(dwellers, _dwellers)) {
      return (kept, _cells);
    }
    _image?.dispose();
    final cells = <GlasshousePiece, GlasshouseAtlasCell>{};
    final texts = <TextPainter>[];
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    var x = 0.0;
    var y = 0.0;
    var row = 0.0;
    var width = 1.0;
    for (final dweller in dwellers) {
      for (final part in GlasshousePart.of(dweller)) {
        final piece = (dweller, part);
        if (cells.containsKey(piece)) continue;
        final bounds = boundsOf(piece);
        final size = Size(
          (bounds.width * pixels).ceilToDouble() + 2 * gutter,
          (bounds.height * pixels).ceilToDouble() + 2 * gutter,
        );
        if (x > 0 && x + size.width > maxWidth) {
          x = 0;
          y += row;
          row = 0;
        }
        final anchor = const Offset(gutter, gutter) - bounds.topLeft * pixels;
        cells[piece] = GlasshouseAtlasCell(
          source: Offset(x, y) & size,
          anchor: anchor,
        );
        canvas
          ..save()
          ..translate(x + anchor.dx, y + anchor.dy);
        texts.addAll(
          paintPiece(
            canvas,
            piece,
            plan: plan,
            pixels: pixels,
            palette: palette,
          ),
        );
        canvas.restore();
        x += size.width;
        row = math.max(row, size.height);
        width = math.max(width, x);
      }
    }
    final picture = recorder.endRecording();
    _image = picture.toImageSync(width.ceil(), math.max(1, (y + row).ceil()));
    picture.dispose();
    for (final text in texts) {
      text.dispose();
    }
    _cells = Map.unmodifiable(cells);
    _dwellers = List.unmodifiable(dwellers);
    _key = key;
    _bakes++;
    return (_image!, _cells);
  }

  /// Releases the image.
  void dispose() {
    _disposed = true;
    _image?.dispose();
    _image = null;
  }

  /// Pixels of empty space around each cell, so filtering never bleeds a
  /// neighbour in.
  static const double gutter = 2;

  /// How wide the atlas grows before it starts a new row of cells.
  static const double maxWidth = 2048;

  /// The point of [piece] in the house under a projection of scale 1 whose
  /// origin is zero, for a dweller standing at [spot]: the centre of an orb
  /// or a beacon over it, the spot itself for a pool, the top left of the
  /// windows of a room.
  static Offset anchorOf(GlasshousePiece piece, Offset spot) {
    const unit = IsometricProjection();
    return switch (piece) {
      (_, GlasshousePart.pool) => unit.project(spot),
      (_, GlasshousePart.orb) => unit.project(
        spot,
        height: GlasshouseLife.orbLift,
      ),
      (_, GlasshousePart.beacon) => unit.project(
        spot,
        height: GlasshouseLife.beaconLift,
      ),
      (final GlasshouseGlow glow, GlasshousePart.windows) => _windowBounds(
        glow,
      ).topLeft,
      (_, GlasshousePart.windows) => Offset.zero,
    };
  }

  /// What [piece] covers around its anchor, in house units at scale 1.
  @visibleForTesting
  static Rect boundsOf(GlasshousePiece piece) {
    const radius = GlasshouseLife.poolRadius;
    return switch (piece) {
      (_, GlasshousePart.orb || GlasshousePart.beacon) => Rect.fromCircle(
        center: Offset.zero,
        radius: GlasshouseLife.orbGlow,
      ),
      // The floor square around the pool, projected: x - y and (x + y) / 2.
      (_, GlasshousePart.pool) => const Rect.fromLTRB(
        -2 * IsometricProjection.xAxis * radius,
        -2 * IsometricProjection.yAxis * radius,
        2 * IsometricProjection.xAxis * radius,
        2 * IsometricProjection.yAxis * radius,
      ),
      (final GlasshouseGlow glow, GlasshousePart.windows) => () {
        final bounds = _windowBounds(glow);
        return bounds.shift(-bounds.topLeft);
      }(),
      (_, GlasshousePart.windows) => Rect.zero,
    };
  }

  static Rect _windowBounds(GlasshouseGlow glow) {
    const unit = IsometricProjection();
    Rect? bounds;
    for (final window in glow.windows) {
      for (final corner in window.corners(unit)) {
        final point = Rect.fromPoints(corner, corner);
        bounds = bounds?.expandToInclude(point) ?? point;
      }
    }
    return bounds ?? Rect.zero;
  }

  /// Draws [piece] around the origin of [canvas], at full presence, at
  /// [pixels] device pixels per house unit. Returns the text it laid out,
  /// for the caller to dispose once the picture is rasterized.
  @visibleForTesting
  static List<TextPainter> paintPiece(
    Canvas canvas,
    GlasshousePiece piece, {
    required GlasshousePlan plan,
    required double pixels,
    required GlasshouseLifePalette palette,
  }) {
    canvas.scale(pixels);
    switch (piece) {
      case (final GlasshouseOrb orb, GlasshousePart.pool):
        _pool(canvas, orb, plan, palette);
      case (final GlasshouseOrb orb, GlasshousePart.orb):
        return [_orb(canvas, orb.member, pixels, palette)];
      case (final GlasshouseBeaconSpot spot, GlasshousePart.beacon):
        _beacon(canvas, spot.beacon, palette);
      case (final GlasshouseGlow glow, GlasshousePart.windows):
        _windows(canvas, glow, palette);
      case _:
        break;
    }
    return const [];
  }

  /// A pool of the member's light on the floor, clipped to their room: a
  /// radial gradient in plan units, sheared onto the floor.
  static void _pool(
    Canvas canvas,
    GlasshouseOrb orb,
    GlasshousePlan plan,
    GlasshouseLifePalette palette,
  ) {
    final floor = plan.placementOf(orb.roomId)?.floor;
    if (floor == null) return;
    final light = palette.lightOf(orb.member);
    const radius = GlasshouseLife.poolRadius;
    canvas
      ..transform(const IsometricProjection().floorTransform)
      ..clipRRect(
        RRect.fromRectAndRadius(
          floor.shift(-orb.spot),
          const Radius.circular(GlasshouseScene.floorRadius),
        ),
      )
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, radius, [
            light.withValues(alpha: light.a * AppDecor.housePool),
            light.withValues(alpha: 0),
          ]),
      );
  }

  static void _windows(
    Canvas canvas,
    GlasshouseGlow glow,
    GlasshouseLifePalette palette,
  ) {
    const unit = IsometricProjection();
    final paint = Paint()..color = palette.window;
    canvas.translate(-_windowBounds(glow).left, -_windowBounds(glow).top);
    for (final window in glow.windows) {
      canvas.drawPath(Path()..addPolygon(window.corners(unit), true), paint);
    }
  }

  static TextPainter _orb(
    Canvas canvas,
    MemberView member,
    double pixels,
    GlasshouseLifePalette palette,
  ) {
    final light = palette.lightOf(member);
    const radius = GlasshouseLife.orbRadius;
    _glow(canvas, light, radius);
    canvas
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = AppShadows.lightFill(
            light,
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
      )
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..color = palette.ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = GlasshouseLife.orbRing,
      );
    // Laid out at the size it lands on the screen, so the glyphs are hinted
    // for it, and drawn with the scale of the canvas undone.
    final text = TextPainter(
      text: TextSpan(
        text: member.initials,
        style: AppTypography.pebbleXsPair.copyWith(
          fontSize: AppTypography.pebbleXsPair.fontSize! * pixels,
          color: palette.onLight,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    canvas.scale(1 / pixels);
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    return text;
  }

  static void _beacon(
    Canvas canvas,
    GlasshouseBeacon beacon,
    GlasshouseLifePalette palette,
  ) {
    final overdue = beacon.overdue;
    final light = overdue ? palette.ember : palette.lightOf(beacon.user);
    const radius = GlasshouseLife.beaconRadius;
    const ring = GlasshouseLife.beaconRing;
    if (overdue) _glow(canvas, light, radius + ring);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ring
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(Offset.zero, radius, Paint()..color = palette.beacon)
      ..drawCircle(Offset.zero, radius, stroke..color = palette.track);
    final sweep = overdue ? 1.0 : beacon.progress;
    if (sweep != null && sweep > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius),
        -math.pi / 2,
        2 * math.pi * sweep,
        false,
        stroke..color = light,
      );
    }
    const glyph = GlasshouseLife.beaconGlyph;
    canvas
      ..translate(-glyph / 2, -glyph / 2)
      ..scale(glyph / AppIcons.gridSize)
      ..drawPath(
        GlyphPath.of(beacon.item.icon),
        Paint()
          ..color = palette.glyph
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppIcons.strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  /// A glow of [color] around the origin: solid to [core], fading out to
  /// `GlasshouseLife.orbGlow`, at `decor.house-orb-glow`.
  static void _glow(Canvas canvas, Color color, double core) {
    final glow = color.withValues(alpha: color.a * AppDecor.houseOrbGlow);
    const reach = GlasshouseLife.orbGlow;
    canvas.drawCircle(
      Offset.zero,
      reach,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          reach,
          [glow, glow, glow.withValues(alpha: 0)],
          [0, core / reach, 1],
        ),
    );
  }
}
