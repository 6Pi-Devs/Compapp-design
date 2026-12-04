import 'package:compapp_design/src/foundation/glasshouse_life.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/animation.dart';

/// One dweller of the animated layer at one moment: where it stands and how
/// far it has come in or gone out.
class GlasshouseLifeSprite {
  const new({
    required this.dweller,
    required this.spot,
    this.sinceArrival,
    this.sinceDeparture,
  });

  final GlasshouseDweller dweller;

  /// Where it stands now: its spot, or on the way there from where it stood
  /// before the others of its room moved up.
  final Offset spot;

  /// How long ago it arrived, while it is still arriving; null once it is in.
  final Duration? sinceArrival;

  /// How long ago it left, while it is still leaving; null while it stays.
  final Duration? sinceDeparture;

  /// How present it is, from 0 (gone) to 1 (in): the transition of [length]
  /// along [curve] when it arrives, and the same transition played back when
  /// it leaves.
  double presence(Duration length, Curve curve) {
    if (sinceDeparture case final since?) {
      return curve.transform(1 - _progress(since, length));
    }
    if (sinceArrival case final since?) {
      return curve.transform(_progress(since, length));
    }
    return 1;
  }

  static double _progress(Duration since, Duration length) =>
      length == Duration.zero
      ? 1
      : (since.inMicroseconds / length.inMicroseconds).clamp(0.0, 1.0);
}

/// Who arrives, leaves and moves in the animated layer of the Glasshouse,
/// against a clock it does not own: it only remembers when each change
/// happened, so the painter can tell where everything is at any moment.
///
/// What is in the house when it starts is simply there. Afterwards a new
/// dweller arrives, a dweller that is gone leaves from where it stood, one
/// that changes rooms leaves the old room and arrives in the new one, and
/// one that only moves up in its room (someone joined or left it) slides to
/// its new spot. A change is settled after [length]: `motion.presence`, the
/// longest of the presence transitions, or the reduced fade under reduce
/// motion, where a move is a jump.
class GlasshouseLifeMotion {
  new(GlasshouseLife life) : _life = life {
    for (final dweller in life.dwellers) {
      _tracks[dweller.key] = _Track(dweller);
    }
  }

  /// How long a change takes before it is settled, with motion.
  static const Duration defaultLength = AppMotion.presence;

  /// How long an arrival, a departure or a move takes before it is settled:
  /// [defaultLength], or the reduced fade under reduce motion.
  Duration length = defaultLength;

  GlasshouseLife _life;
  final Map<String, _Track> _tracks = {};
  final List<_Track> _leaving = [];

  GlasshouseLife get life => _life;

  /// Counts the changes [update] took in, so a painter knows to repaint
  /// even when nothing is left to animate.
  int get revision => _revision;
  int _revision = 0;

  /// Moves to [next] at [now]. Under [reduced] motion a dweller that only
  /// moves up jumps to its new spot.
  void update(GlasshouseLife next, Duration now, {required bool reduced}) {
    if (next == _life) return;
    _life = next;
    _revision++;
    final kept = <String, _Track>{};
    for (final dweller in next.dwellers) {
      final track = _tracks.remove(dweller.key);
      if (track == null) {
        kept[dweller.key] = _Track(dweller, arrivedAt: now);
      } else if (!track.dweller.sameRoomAs(dweller)) {
        _leaving.add(track.leave(now));
        kept[dweller.key] = _Track(dweller, arrivedAt: now);
      } else {
        kept[dweller.key] = track.moveTo(dweller, now, reduced: reduced);
      }
    }
    for (final gone in _tracks.values) {
      _leaving.add(gone.leave(now));
    }
    _tracks
      ..clear()
      ..addAll(kept);
  }

  /// Everything to draw at [now], leaving dwellers first, and forgets the
  /// changes that are settled.
  List<GlasshouseLifeSprite> spritesAt(Duration now) {
    _leaving.removeWhere((track) => now - track.leftAt! >= length);
    return [
      for (final track in _leaving) track.at(now, length),
      for (final track in _tracks.values) track.at(now, length),
    ];
  }

  /// Everyone who may still be drawn: the dwellers still leaving, then the
  /// life the motion is at.
  List<GlasshouseDweller> get dwellers => [
    for (final track in _leaving) track.dweller,
    for (final track in _tracks.values) track.dweller,
  ];

  /// Whether no arrival, departure or move is still under way at [now].
  bool settledAt(Duration now) {
    bool done(Duration? since) => since == null || now - since >= length;
    return _leaving.every((track) => done(track.leftAt)) &&
        _tracks.values.every(
          (track) => done(track.arrivedAt) && done(track.movedAt),
        );
  }
}

class _Track {
  const new(
    this.dweller, {
    this.arrivedAt,
    this.leftAt,
    this.movedAt,
    this.from,
  });

  final GlasshouseDweller dweller;
  final Duration? arrivedAt;
  final Duration? leftAt;
  final Duration? movedAt;
  final Offset? from;

  _Track leave(Duration now) => _Track(
    dweller,
    leftAt: now,
    movedAt: movedAt,
    from: from,
    arrivedAt: arrivedAt,
  );

  _Track moveTo(GlasshouseDweller next, Duration now, {required bool reduced}) {
    if (next.spot == dweller.spot || reduced) {
      return _Track(next, arrivedAt: arrivedAt);
    }
    return _Track(next, arrivedAt: arrivedAt, movedAt: now, from: _spotAt(now));
  }

  /// Where it stands at [now], sliding from [from] over `motion.presence`.
  Offset _spotAt(Duration now) {
    final start = from;
    final at = movedAt;
    if (start == null || at == null) return dweller.spot;
    final t = ((now - at).inMicroseconds / AppMotion.presence.inMicroseconds)
        .clamp(0.0, 1.0);
    return Offset.lerp(
      start,
      dweller.spot,
      AppMotion.presenceCurve.transform(t),
    )!;
  }

  GlasshouseLifeSprite at(Duration now, Duration length) {
    Duration? since(Duration? at) {
      if (at == null) return null;
      final elapsed = now - at;
      return elapsed >= length ? null : elapsed;
    }

    return GlasshouseLifeSprite(
      dweller: dweller,
      spot: _spotAt(now),
      sinceArrival: since(arrivedAt),
      sinceDeparture: leftAt == null ? null : now - leftAt!,
    );
  }
}
