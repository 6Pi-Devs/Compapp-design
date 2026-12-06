import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/foundation/illustration_mark.dart';
import 'package:compapp_design/src/foundation/isometric_box.dart';
import 'package:flutter/foundation.dart';

/// One box of an empty state illustration.
///
/// Without [furniture] it is something that is missing: light faces with a
/// dashed iris outline, as on the Items · empty artboard, and [marks] on its
/// front face. With [furniture] it is a piece of the Glasshouse, painted
/// solid in that kind's colours, as the house paints it.
@immutable
class IllustrationBox {
  const new(this.box, {this.marks = const [], this.furniture});

  final IsometricBox box;

  /// Details drawn on the front face, in order.
  final List<IllustrationMark> marks;

  final FurnitureKind? furniture;
}
