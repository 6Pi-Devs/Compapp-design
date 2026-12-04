import 'dart:math' as math;

import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The house the loader draws as a wireframe, in plan units of the
/// artboards: boxes under the floor, the rooms on it, boxes over them, a
/// scan band that sweeps the floor and a glow under it all.
///
/// The geometry is data, so a later Glasshouse plan can reuse the boxes and
/// the projection with its own rooms.
@immutable
class WireframeHouse {
  const new({
    required this.under,
    required this.floors,
    required this.over,
    required this.scanArea,
    required this.scanBandWidth,
    required this.shadow,
    this.floorRadius = 0,
  });

  /// Drawn before the floors, back to front: the slab and the back walls.
  final List<IsometricBox> under;

  /// The rooms on the floor, in plan units, rounded by [floorRadius].
  final List<Rect> floors;

  /// Drawn over the floors, back to front: partitions and the front curbs.
  final List<IsometricBox> over;

  /// Where the scan band sweeps, in plan units: it runs across from the left
  /// edge to the right edge of this rect.
  final Rect scanArea;

  /// Width of the scan band across [scanArea], in plan units.
  final double scanBandWidth;

  final double floorRadius;

  /// The glow under the house, an oval in screen units of a projection of
  /// scale 1, relative to where the plan origin lands.
  final Rect shadow;

  /// How far the glow reaches past its oval, in blur sigmas: two keep all but
  /// a few percent of an already faint glow inside the bounds.
  static const double _shadowReach = 2;

  /// Everything the house draws under a projection of scale 1 whose origin is
  /// zero: its faces, its floors and its glow with its blur.
  Rect get bounds {
    const unit = IsometricProjection();
    var bounds = shadow.inflate(AppSizes.houseShadowBlur * _shadowReach);
    void add(Offset point) =>
        bounds = bounds.expandToInclude(Rect.fromPoints(point, point));
    for (final box in [...under, ...over]) {
      for (final face in box.faces(unit)) {
        face.forEach(add);
      }
    }
    for (final floor in floors) {
      for (final corner in [
        floor.topLeft,
        floor.topRight,
        floor.bottomRight,
        floor.bottomLeft,
      ]) {
        add(unit.project(corner));
      }
    }
    return bounds;
  }

  /// Width over height of [bounds].
  double get aspectRatio => bounds.width / bounds.height;

  /// The projection that fits [bounds] in [size], centred, leaving [margin]
  /// on every side (half a stroke, so the outline is not cut).
  IsometricProjection projectionFor(Size size, {double margin = 0}) {
    final box = bounds;
    final room = Size(size.width - 2 * margin, size.height - 2 * margin);
    final scale = math.min(room.width / box.width, room.height / box.height);
    final drawn = box.size * scale;
    final corner = Offset(
      (size.width - drawn.width) / 2,
      (size.height - drawn.height) / 2,
    );
    return IsometricProjection(
      origin: corner - box.topLeft * scale,
      scale: scale,
    );
  }

  /// The house of the "Dashboard · loading" artboard: a 210 by 190 plan of
  /// four rooms, a hall and three rooms on a slab, with two back walls,
  /// low partitions with doorways and a curb along the front edges.
  static const preset = WireframeHouse(
    under: [
      IsometricBox(plan: Rect.fromLTRB(-5, -5, 215, 195), base: -8, height: 8),
      IsometricBox(plan: Rect.fromLTRB(0, -3, 210, 0), height: 34),
      IsometricBox(plan: Rect.fromLTRB(-3, -3, 0, 190), height: 34),
    ],
    floors: [
      Rect.fromLTWH(1.5, 1.5, 52, 77),
      Rect.fromLTWH(56.5, 1.5, 52, 77),
      Rect.fromLTWH(111.5, 1.5, 47, 77),
      Rect.fromLTWH(161.5, 1.5, 47, 77),
      Rect.fromLTWH(1.5, 81.5, 207, 21),
      Rect.fromLTWH(1.5, 105.5, 77, 83),
      Rect.fromLTWH(81.5, 105.5, 67, 83),
      Rect.fromLTWH(151.5, 105.5, 57, 83),
    ],
    over: [
      IsometricBox(plan: Rect.fromLTRB(0, 79, 18, 81.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(53.75, 0, 56.25, 79), height: 13),
      IsometricBox(plan: Rect.fromLTRB(0, 103, 30, 105.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(32, 79, 73, 81.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(108.75, 0, 111.25, 79), height: 13),
      IsometricBox(plan: Rect.fromLTRB(50, 103, 100, 105.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(87, 79, 123, 81.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(158.75, 0, 161.25, 79), height: 13),
      IsometricBox(plan: Rect.fromLTRB(79, 105.5, 81.5, 149.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(137, 79, 170, 81.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(125, 103, 160, 105.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(184, 79, 210, 81.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(176, 103, 210, 105.5), height: 13),
      IsometricBox(plan: Rect.fromLTRB(149, 105.5, 151.5, 190), height: 13),
      IsometricBox(plan: Rect.fromLTRB(0, 190, 213, 193), height: 4),
      IsometricBox(plan: Rect.fromLTRB(210, -3, 213, 190), height: 4),
    ],
    scanArea: Rect.fromLTRB(2, 2, 208, 188),
    scanBandWidth: 30,
    shadow: Rect.fromLTRB(-156.3, 40, 173.7, 212),
    floorRadius: 3,
  );
}
