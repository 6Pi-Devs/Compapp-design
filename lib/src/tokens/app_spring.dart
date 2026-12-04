import 'package:compapp_design/src/tokens/reduced_motion.dart';
import 'package:flutter/physics.dart';

/// A spring token: a [SpringDescription] of mass 1 built from a stiffness and
/// a damping ratio, with the [reduced] motion that replaces it when the system
/// asks to reduce motion.
///
/// Run it through `SpringMotion` (internal) so the reduced branch is written
/// once. It overshoots when [dampingRatio] is below 1, so the controller that
/// runs it must be unbounded on the side it overshoots.
final class AppSpring extends SpringDescription {
  new({
    required super.stiffness,
    required this.dampingRatio,
    required this.reduced,
  }) : super.withDampingRatio(mass: 1, ratio: dampingRatio);

  final double dampingRatio;
  final ReducedMotion reduced;

  @override
  String toString() =>
      'AppSpring(stiffness: $stiffness, dampingRatio: $dampingRatio, '
      'reduced: $reduced)';
}
