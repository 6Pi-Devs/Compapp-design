import 'package:compapp_design/src/foundation/illustration_tone.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A detail drawn flat on the front face of a box of an empty state
/// illustration: the porthole of a washing machine, the window of an oven,
/// a line of a board. It is filled with its [tone] and outlined in iris.
@immutable
class IllustrationMark {
  /// A rectangle, such as the window of an oven.
  const new panel(this.bounds, this.tone) : round = false;

  /// An oval inscribed in [bounds], such as a porthole.
  const new round(this.bounds, this.tone) : round = true;

  /// Where the mark lies on the front face, in plan units: x along the face
  /// from its left end and y up from its foot, so `top` is the lower edge.
  final Rect bounds;

  final IllustrationTone tone;

  /// Whether the mark is an oval instead of a rectangle.
  final bool round;
}
