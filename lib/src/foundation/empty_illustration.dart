import 'package:compapp_design/src/foundation/furniture_piece.dart';
import 'package:compapp_design/src/foundation/glasshouse_furniture.dart';
import 'package:compapp_design/src/foundation/illustration_box.dart';
import 'package:compapp_design/src/foundation/illustration_mark.dart';
import 'package:compapp_design/src/foundation/illustration_tone.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:compapp_design/src/models/app_empty_illustration.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The scene of an empty state illustration, as plain data: its boxes in
/// plan units of the artboards, listed back to front, the order they are
/// drawn in.
///
/// The washing machine and the oven of [items] are those of the Items ·
/// empty artboard; the other scenes follow them, with the furniture of
/// the Glasshouse ([GlasshouseFurniture]) for the rooms.
@immutable
class EmptyIllustration {
  const new(this.boxes);

  /// The scene of [illustration].
  factory of(AppEmptyIllustration illustration) => switch (illustration) {
    AppEmptyIllustration.items => items,
    AppEmptyIllustration.tasks => tasks,
    AppEmptyIllustration.calendar => calendar,
    AppEmptyIllustration.activity => activity,
    AppEmptyIllustration.rooms => rooms,
  };

  final List<IllustrationBox> boxes;

  /// How far the glow under the scene reaches past the footprint of its
  /// boxes, across and down the screen, at scale 1.
  static const Offset glowSpread = Offset(24, 8);

  /// A washing machine with its porthole and an oven with its window, as on
  /// the Items · empty artboard.
  static const items = EmptyIllustration([
    IllustrationBox(
      IsometricBox(plan: Rect.fromLTWH(0, 0, 44, 44), height: 52),
      marks: [
        IllustrationMark.round(
          Rect.fromLTWH(9, 13, 26, 26),
          IllustrationTone.sky,
        ),
      ],
    ),
    IllustrationBox(
      IsometricBox(plan: Rect.fromLTWH(64, 0, 44, 44), height: 52),
      marks: [
        IllustrationMark.panel(
          Rect.fromLTRB(6, 10, 38, 32),
          IllustrationTone.peach,
        ),
      ],
    ),
  ]);

  /// A board of chores, two ticked and one to do, and a bucket.
  static const tasks = EmptyIllustration([
    IllustrationBox(
      IsometricBox(plan: Rect.fromLTWH(0, 0, 56, 8), height: 62),
      marks: [
        IllustrationMark.panel(
          Rect.fromLTRB(6, 46, 14, 54),
          IllustrationTone.mint,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(18, 48, 50, 52),
          IllustrationTone.iris,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(6, 30, 14, 38),
          IllustrationTone.mint,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(18, 32, 50, 36),
          IllustrationTone.iris,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(6, 14, 14, 22),
          IllustrationTone.butter,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(18, 16, 50, 20),
          IllustrationTone.iris,
        ),
      ],
    ),
    IllustrationBox(
      IsometricBox(plan: Rect.fromLTWH(70, 0, 26, 26), height: 22),
      marks: [
        IllustrationMark.panel(
          Rect.fromLTRB(3, 12, 23, 17),
          IllustrationTone.sky,
        ),
      ],
    ),
  ]);

  /// A desk calendar, its month header over two weeks with today in mint,
  /// and a block with a clock.
  static const calendar = EmptyIllustration([
    IllustrationBox(
      IsometricBox(plan: Rect.fromLTWH(0, 0, 60, 14), height: 54),
      marks: [
        IllustrationMark.panel(
          Rect.fromLTRB(5, 40, 55, 49),
          IllustrationTone.peach,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(6, 24, 18, 34),
          IllustrationTone.iris,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(24, 24, 36, 34),
          IllustrationTone.mint,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(42, 24, 54, 34),
          IllustrationTone.iris,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(6, 9, 18, 19),
          IllustrationTone.iris,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(24, 9, 36, 19),
          IllustrationTone.iris,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(42, 9, 54, 19),
          IllustrationTone.iris,
        ),
      ],
    ),
    IllustrationBox(
      IsometricBox(plan: Rect.fromLTWH(76, 2, 24, 24), height: 24),
      marks: [
        IllustrationMark.round(
          Rect.fromLTWH(5, 5, 14, 14),
          IllustrationTone.butter,
        ),
      ],
    ),
  ]);

  /// A board of three messages and a letterbox.
  static const activity = EmptyIllustration([
    IllustrationBox(
      IsometricBox(plan: Rect.fromLTWH(0, 0, 56, 8), height: 62),
      marks: [
        IllustrationMark.panel(
          Rect.fromLTRB(5, 44, 37, 54),
          IllustrationTone.sky,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(19, 28, 51, 38),
          IllustrationTone.peach,
        ),
        IllustrationMark.panel(
          Rect.fromLTRB(5, 12, 37, 22),
          IllustrationTone.mint,
        ),
      ],
    ),
    IllustrationBox(
      IsometricBox(plan: Rect.fromLTWH(72, 2, 26, 26), height: 32),
      marks: [
        IllustrationMark.panel(
          Rect.fromLTRB(5, 20, 21, 25),
          IllustrationTone.butter,
        ),
      ],
    ),
  ]);

  /// The floor of a bedroom and of a study, each with the furniture the
  /// Glasshouse gives its kind.
  static final rooms = EmptyIllustration([
    for (final floor in _roomFloors.keys)
      IllustrationBox(IsometricBox(plan: floor, height: _floorHeight)),
    for (final MapEntry(key: floor, value: pieces) in _roomFloors.entries)
      for (final piece in pieces)
        IllustrationBox(_onFloor(piece.placedIn(floor)), furniture: piece.kind),
  ]);

  /// The floors of [rooms], back to front, and what stands on each.
  static final Map<Rect, List<FurniturePiece>> _roomFloors = {
    const Rect.fromLTWH(0, 0, 40, 54): GlasshouseFurniture.bedroom,
    const Rect.fromLTWH(46, 0, 48, 54): GlasshouseFurniture.other,
  };

  /// How thick the floor of a room is.
  static const double _floorHeight = 3;

  static IsometricBox _onFloor(IsometricBox box) => IsometricBox(
    plan: box.plan,
    base: box.base + _floorHeight,
    height: box.height,
  );

  /// The footprint of every box on the screen, under a projection of scale
  /// 1 whose origin is zero.
  Rect get footprint {
    const unit = IsometricProjection();
    Rect? around;
    for (final IllustrationBox(:box) in boxes) {
      for (final corner in [
        box.plan.topLeft,
        box.plan.topRight,
        box.plan.bottomRight,
        box.plan.bottomLeft,
      ]) {
        final point = unit.project(corner);
        around = (around ?? Rect.fromPoints(point, point)).expandToInclude(
          Rect.fromPoints(point, point),
        );
      }
    }
    return around ?? Rect.zero;
  }

  /// The glow under the scene: an oval around its [footprint], at scale 1.
  Rect get glow => Rect.fromCenter(
    center: footprint.center,
    width: footprint.width + 2 * glowSpread.dx,
    height: footprint.height + 2 * glowSpread.dy,
  );

  /// Everything the scene draws under a projection of scale 1 whose origin
  /// is zero: its faces and its glow.
  Rect get bounds {
    const unit = IsometricProjection();
    var bounds = glow;
    for (final IllustrationBox(:box) in boxes) {
      for (final face in box.faces(unit)) {
        for (final point in face) {
          bounds = bounds.expandToInclude(Rect.fromPoints(point, point));
        }
      }
    }
    return bounds;
  }
}
