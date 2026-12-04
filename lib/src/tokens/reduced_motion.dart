import 'package:flutter/foundation.dart';

/// What a motion token becomes when the system asks to reduce motion: a fade
/// over [duration], or [none], where a transition jumps to its end and a loop
/// stays at rest.
///
/// What fades is the component's choice (usually the opacity of what would
/// have moved); the token only says for how long.
@immutable
final class ReducedMotion {
  const new fade(this.duration);

  const new _none() : duration = Duration.zero;

  /// No motion: a transition jumps to its end, a loop stays at rest.
  static const none = ReducedMotion._none();

  /// Length of the fade, or [Duration.zero] for [none].
  final Duration duration;

  bool get isNone => duration == Duration.zero;

  @override
  bool operator ==(Object other) =>
      other is ReducedMotion && other.duration == duration;

  @override
  int get hashCode => duration.hashCode;

  @override
  String toString() => isNone
      ? 'ReducedMotion.none'
      : 'ReducedMotion.fade(${duration.inMilliseconds}ms)';
}
