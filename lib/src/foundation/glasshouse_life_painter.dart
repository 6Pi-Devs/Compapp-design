import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/glasshouse_life.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_atlas.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_motion.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_outline_motion.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Draws the animated layer of the Glasshouse above the static one, at the
/// moment [clock] holds: the outline of the selected room, the light pools
/// on the floors, the lit windows, then the orbs and the beacons back to
/// front.
///
/// Every picture comes from the [atlas], so a frame is one `drawAtlas`: a
/// transform per picture places, floats and scales it, and a colour per
/// picture fades it. It repaints when [clock] ticks, without a rebuild,
/// inside its own `RepaintBoundary`, so the static image under it is never
/// painted again.
///
/// - An orb floats by `motion.float-distance` over its own loop of
///   `motion.float` to `motion.float-max` (staggered by join order), and its
///   pool breathes from `decor.house-pool-breathe` to full over the same
///   loop. A beacon floats the same way.
/// - Arriving, an orb or a beacon scales in over `motion.presence-orb` and a
///   pool and lit windows fade in over `motion.presence`; leaving plays them
///   back.
/// - Under [reduced] motion nothing floats or breathes, and arrivals and
///   departures are fades of `motion.presence-orb-reduced`, with no scale.
class GlasshouseLifePainter extends CustomPainter {
  new({
    required this.plan,
    required this.scene,
    required this.motion,
    required this.outline,
    required this.clock,
    required this.palette,
    required this.atlas,
    required this.pixelRatio,
    required this.reduced,
  }) : revision = motion.revision,
       super(repaint: clock);

  final GlasshousePlan plan;
  final GlasshouseScene scene;
  final GlasshouseLifeMotion motion;
  final GlasshouseOutlineMotion outline;
  final ValueListenable<Duration> clock;
  final GlasshouseLifePalette palette;
  final GlasshouseLifeAtlas atlas;

  /// Device pixels per logical pixel, the resolution of the atlas.
  final double pixelRatio;
  final bool reduced;

  /// The [GlasshouseLifeMotion.revision] this painter was made for.
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || scene.isEmpty) return;
    final projection = scene.projectionFor(size, margin: AppSizes.houseEdge);
    final now = clock.value;
    _paintOutlines(canvas, projection, now);
    final sprites = motion.spritesAt(now);
    if (sprites.isEmpty) return;
    final (image, cells) = atlas.of(
      motion.dwellers,
      plan: plan,
      pixels: projection.scale * pixelRatio,
      palette: palette,
    );

    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final colors = <Color>[];
    void add(
      GlasshouseLifeSprite sprite,
      GlasshousePart part, {
      required double scale,
      required double alpha,
      double lift = 0,
    }) {
      final cell = cells[(sprite.dweller, part)];
      if (cell == null || scale <= 0 || alpha <= 0) return;
      final point = GlasshouseLifeAtlas.anchorOf((
        sprite.dweller,
        part,
      ), sprite.spot);
      final target =
          projection.origin + (point - Offset(0, lift)) * projection.scale;
      transforms.add(
        RSTransform.fromComponents(
          rotation: 0,
          scale: scale / pixelRatio,
          anchorX: cell.anchor.dx,
          anchorY: cell.anchor.dy,
          translateX: target.dx,
          translateY: target.dy,
        ),
      );
      rects.add(cell.source);
      colors.add(Color.fromRGBO(255, 255, 255, alpha.clamp(0.0, 1.0)));
    }

    for (final sprite in sprites) {
      if (sprite.dweller case GlasshouseOrb(:final member)) {
        final breath = reduced
            ? 1.0
            : ui.lerpDouble(
                AppDecor.housePoolBreathe,
                1,
                _idle(now, periodOf(member.joinOrder)),
              )!;
        add(
          sprite,
          GlasshousePart.pool,
          scale: 1,
          alpha: _fade(sprite) * breath,
        );
      }
    }
    for (final sprite in sprites) {
      if (sprite.dweller is GlasshouseGlow) {
        add(sprite, GlasshousePart.windows, scale: 1, alpha: _fade(sprite));
      }
    }
    final standing = [
      for (final sprite in sprites)
        if (sprite.dweller is! GlasshouseGlow) sprite,
    ]..sort((a, b) => (a.spot.dx + a.spot.dy).compareTo(b.spot.dx + b.spot.dy));
    for (final sprite in standing) {
      final arrival = _arrival(sprite);
      final (part, stagger) = switch (sprite.dweller) {
        GlasshouseOrb(:final member) => (GlasshousePart.orb, member.joinOrder),
        GlasshouseBeaconSpot(:final index) => (GlasshousePart.beacon, index),
        GlasshouseGlow() => (GlasshousePart.windows, 0),
      };
      add(
        sprite,
        part,
        scale: reduced ? 1 : arrival,
        alpha: reduced ? arrival : 1,
        lift: _idle(now, periodOf(stagger)) * AppMotion.floatDistance,
      );
    }
    if (transforms.isEmpty) return;
    canvas.drawAtlas(
      image,
      transforms,
      rects,
      colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  /// The outline of each room [outline] shows at [now], on its floor.
  void _paintOutlines(
    Canvas canvas,
    IsometricProjection projection,
    Duration now,
  ) {
    final outlines = [
      for (final (roomId, alpha) in outline.outlinesAt(now))
        if (plan.placementOf(roomId) case final placement?)
          (placement.floor, alpha),
    ];
    if (outlines.isEmpty) return;
    canvas
      ..save()
      ..transform(projection.floorTransform);
    for (final (floor, alpha) in outlines) {
      final rounded = RRect.fromRectAndRadius(
        floor,
        const Radius.circular(GlasshouseScene.floorRadius),
      );
      canvas
        ..drawRRect(
          rounded,
          Paint()
            ..color = palette.outlineFill.withValues(
              alpha: palette.outlineFill.a * alpha,
            ),
        )
        ..drawRRect(
          rounded,
          Paint()
            ..color = palette.outline.withValues(
              alpha: palette.outline.a * alpha,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = AppSizes.houseOutline,
        );
    }
    canvas.restore();
  }

  /// How present a pool or lit windows are.
  double _fade(GlasshouseLifeSprite sprite) => reduced
      ? sprite.presence(AppMotion.presenceReduced.duration, Curves.linear)
      : sprite.presence(AppMotion.presence, AppMotion.presenceCurve);

  /// How present an orb or a beacon is: its scale, or its opacity under
  /// reduce motion.
  double _arrival(GlasshouseLifeSprite sprite) => reduced
      ? sprite.presence(AppMotion.presenceOrbReduced.duration, Curves.linear)
      : sprite.presence(AppMotion.presenceOrb, AppMotion.presenceOrbCurve);

  /// Where an idle loop of [period] is at [now], from 0 at rest to 1 at its
  /// height and back, eased; 0 under reduce motion.
  double _idle(Duration now, Duration period) {
    if (reduced) return 0;
    final phase =
        (now.inMicroseconds % period.inMicroseconds) / period.inMicroseconds;
    final there = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
    return AppMotion.floatCurve.transform(there);
  }

  /// The loop of the [stagger]th member or beacon: from `motion.float` to
  /// `motion.float-max`, one of four steps.
  static Duration periodOf(int stagger) {
    const steps = 4;
    final share = (stagger % steps) / (steps - 1);
    return AppMotion.float + (AppMotion.floatMax - AppMotion.float) * share;
  }

  @override
  bool shouldRepaint(GlasshouseLifePainter oldDelegate) =>
      oldDelegate.plan != plan ||
      oldDelegate.scene != scene ||
      oldDelegate.motion != motion ||
      oldDelegate.outline != outline ||
      oldDelegate.revision != revision ||
      oldDelegate.clock != clock ||
      oldDelegate.palette != palette ||
      oldDelegate.atlas != atlas ||
      oldDelegate.pixelRatio != pixelRatio ||
      oldDelegate.reduced != reduced;
}
