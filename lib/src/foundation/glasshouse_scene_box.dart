import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:flutter/foundation.dart';

/// A box that stands on the floor of the Glasshouse: a piece of [furniture],
/// or part of the house itself (a partition or a curb) when [furniture] is
/// null.
@immutable
class GlasshouseSceneBox {
  const new(this.box, {this.furniture});

  final IsometricBox box;
  final FurnitureKind? furniture;

  @override
  bool operator ==(Object other) =>
      other is GlasshouseSceneBox &&
      other.box.plan == box.plan &&
      other.box.base == box.base &&
      other.box.height == box.height &&
      other.furniture == furniture;

  @override
  int get hashCode => Object.hash(box.plan, box.base, box.height, furniture);

  @override
  String toString() =>
      'GlasshouseSceneBox(${furniture?.name ?? 'house'}, ${box.plan}, '
      'base ${box.base}, height ${box.height})';
}
