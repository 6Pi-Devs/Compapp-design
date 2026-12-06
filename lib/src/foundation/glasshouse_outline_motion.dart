import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/animation.dart';

/// The floor outline of the selected room of the Glasshouse over time,
/// against a clock it does not own, like `GlasshouseLifeMotion`: it only
/// remembers when the selection changed, so the painter can tell how visible
/// each outline is at any moment.
///
/// The outline of a newly selected room fades in over [length] along
/// [curve] (`motion.room-outline`, 250 ms ease, or its reduced 150 ms fade),
/// and the outline of the room selected before fades out the same way, from
/// wherever it was. The room selected when it starts is simply outlined.
class GlasshouseOutlineMotion {
  new(String? selected) : _selected = selected {
    if (selected != null) {
      _fades[selected] = const _Fade(from: 1, to: 1, start: Duration.zero);
    }
  }

  /// How long a fade lasts.
  Duration length = AppMotion.roomOutline;

  /// The easing of a fade.
  Curve curve = AppMotion.roomOutlineCurve;

  String? _selected;
  final Map<String, _Fade> _fades = {};

  /// The selected room, or null.
  String? get selected => _selected;

  /// Selects [roomId] (null clears the selection) at [now]: its outline
  /// fades in and every other fades out.
  void select(String? roomId, Duration now) {
    if (roomId == _selected) return;
    _selected = roomId;
    final ids = {..._fades.keys, ?roomId};
    for (final id in ids) {
      final alpha = _alphaOf(id, now);
      final target = id == roomId ? 1.0 : 0.0;
      if (alpha == 0 && target == 0) {
        _fades.remove(id);
      } else {
        _fades[id] = _Fade(from: alpha, to: target, start: now);
      }
    }
  }

  /// Each outline drawn at [now], by room id, with its opacity from 0 to 1.
  Iterable<(String, double)> outlinesAt(Duration now) sync* {
    for (final id in _fades.keys) {
      final alpha = _alphaOf(id, now);
      if (alpha > 0) yield (id, alpha);
    }
  }

  /// Whether every fade has finished by [now].
  bool settledAt(Duration now) => _fades.values.every(
    (fade) => fade.from == fade.to || now - fade.start >= length,
  );

  double _alphaOf(String id, Duration now) {
    final fade = _fades[id];
    if (fade == null) return 0;
    final progress = length == Duration.zero
        ? 1.0
        : ((now - fade.start).inMicroseconds / length.inMicroseconds).clamp(
            0.0,
            1.0,
          );
    return fade.from + (fade.to - fade.from) * curve.transform(progress);
  }
}

/// One outline fading from [from] to [to] since [start].
class _Fade {
  const new({required this.from, required this.to, required this.start});

  final double from;
  final double to;
  final Duration start;
}
