import 'dart:math' as math;
import 'dart:typed_data';

import 'package:compapp_design/src/foundation/circle_packing_item.dart';
import 'package:compapp_design/src/foundation/packed_circle.dart';

/// Packs 1 to [maxItems] circles of different sizes in a box by relaxation:
/// each [step] moves the circles apart and towards the centre of the box, and
/// the walls keep each one fully inside. It is pure Dart with no clock: the
/// caller drives it (a ticker calls [step] until [settled] and then stops),
/// or takes the finished layout at once with [layout].
///
/// It is deterministic. The start position of a circle depends only on the
/// [seed], its id and the box, so the same input always ends in the same
/// layout, and [layout] runs the very same steps as the animated path, so both
/// end in the identical layout.
///
/// A settled layout has no two circles overlapping by more than
/// [overlapTolerance] and every circle inside the box, provided the input is
/// feasible: the circles must fit, with their total area comfortably below the
/// area of the box (under about a third of it) and none wider than the box.
/// Sizes and tolerances are in logical pixels. Settling is bounded: after
/// [maxSteps] steps the packing is settled whatever its state. A feasible input
/// whose circles are still wedged between the walls there is parted in that
/// last step by moving them along one axis; only an infeasible one stays
/// overlapped.
class CirclePacking {
  /// Starts a packing of [items] in a box of [width] by [height], from
  /// positions seeded by [seed]. The ids must be unique, the diameters and the
  /// box positive, and there must be 1 to [maxItems] items (asserted).
  new({
    required List<CirclePackingItem> items,
    required this.width,
    required this.height,
    this.seed = defaultSeed,
  }) : assert(width > 0 && height > 0, 'The box must have an area') {
    _assignItems(items);
  }

  /// The most circles a packing holds.
  static const maxItems = 5;

  /// The steps after which a packing is settled, however it stands. At 60
  /// steps per second it is 5 seconds.
  static const maxSteps = 300;

  /// The largest overlap of two circles in a settled layout.
  static const overlapTolerance = 0.05;

  /// The seed used when none is given.
  static const defaultSeed = 0x5eed;

  static const _restSpeed = 0.02;
  static const _damping = 0.6;
  static const _pull = 0.1;
  static const _iterations = 4;
  static const _polishPasses = 24;
  static const _lastPolishPasses = 300;
  static const _relaxation = 0.8;
  static const _minStartGap = 1.0;
  static const _startTries = 8;
  static const _goldenAngle = 2.399963229728653;

  final double width;
  final double height;
  final int seed;

  final _x = Float64List(maxItems);
  final _y = Float64List(maxItems);
  final _previousX = Float64List(maxItems);
  final _previousY = Float64List(maxItems);
  final _radius = Float64List(maxItems);
  final _shiftX = Float64List(maxItems);
  final _shiftY = Float64List(maxItems);
  var _ids = const <String>[];
  var _settled = false;
  var _stepCount = 0;

  /// Whether the layout is at rest: [step] does nothing and the caller can
  /// stop its ticker.
  bool get settled => _settled;

  /// The steps taken since the packing was created or last woken by [update].
  int get stepCount => _stepCount;

  /// The circles now, in the order of the items.
  List<PackedCircle> get circles => List.unmodifiable([
    for (var i = 0; i < _ids.length; i++)
      PackedCircle(_ids[i], _x[i], _y[i], _radius[i] * 2),
  ]);

  /// The layout of [items] once settled, from the same steps the animated path
  /// takes.
  static List<PackedCircle> layout({
    required List<CirclePackingItem> items,
    required double width,
    required double height,
    int seed = defaultSeed,
  }) {
    final packing = CirclePacking(
      items: items,
      width: width,
      height: height,
      seed: seed,
    );
    while (!packing.settled) {
      packing.step();
    }
    return packing.circles;
  }

  /// Changes the circles to [items] and wakes the packing. A circle whose id
  /// is in both keeps its position (and takes its new diameter), one that is
  /// gone vanishes and a new id starts at a position seeded by its id.
  void update(List<CirclePackingItem> items) {
    _assignItems(items);
  }

  /// Advances the relaxation by one step and returns whether it did: a settled
  /// packing sleeps, so the call costs nothing and returns false.
  bool step() {
    if (_settled) return false;
    _stepCount++;
    final centerX = width / 2;
    final centerY = height / 2;
    for (var i = 0; i < _ids.length; i++) {
      final vx = (_x[i] - _previousX[i]) * _damping;
      final vy = (_y[i] - _previousY[i]) * _damping;
      _previousX[i] = _x[i];
      _previousY[i] = _y[i];
      _x[i] += vx + (centerX - _x[i]) * _pull;
      _y[i] += vy + (centerY - _y[i]) * _pull;
    }
    for (var pass = 0; pass < _iterations; pass++) {
      _separate();
      _contain();
    }
    final atRest = _isAtRest();
    final last = _stepCount >= maxSteps;
    if (atRest || last) {
      // No step follows the last one, so it polishes until nothing overlaps.
      final passes = last ? _lastPolishPasses : _polishPasses;
      for (var pass = 0; pass < passes && !_isPacked(); pass++) {
        _separate();
        _contain();
      }
      if (last && !_isPacked()) _unwedge();
    }
    _settled = last || (atRest && _isPacked());
    return true;
  }

  /// The passes push wedged circles into the walls and barely part them, so
  /// this solves one axis exactly: the vertical one, else the horizontal one.
  void _unwedge() {
    if (!_part(along: _y, across: _x, extent: height)) {
      _part(along: _x, across: _y, extent: width);
    }
  }

  /// Parts the circles along one axis, keeping their order on it and their
  /// place on the other: each is pushed past those before it, then pulled back
  /// inside the far wall. Moves nothing and returns false if they do not fit.
  bool _part({
    required Float64List along,
    required Float64List across,
    required double extent,
  }) {
    final order = [for (var i = 0; i < _ids.length; i++) i]
      ..sort(
        (a, b) => along[a] == along[b] ? a - b : along[a].compareTo(along[b]),
      );
    final moved = Float64List.fromList(along);
    for (var k = 1; k < order.length; k++) {
      final i = order[k];
      for (final j in order.take(k)) {
        final gap = _gapAlong(i, j, across);
        if (gap > 0) moved[i] = math.max(moved[i], moved[j] + gap);
      }
    }
    for (var k = order.length - 1; k >= 0; k--) {
      final i = order[k];
      moved[i] = math.min(moved[i], extent - _radius[i]);
      for (final j in order.skip(k + 1)) {
        final gap = _gapAlong(i, j, across);
        if (gap > 0) moved[i] = math.min(moved[i], moved[j] - gap);
      }
      if (moved[i] < _radius[i] - 1e-9) return false;
    }
    along.setAll(0, moved);
    return true;
  }

  /// How far apart two circles must be on one axis not to overlap, given where
  /// they are on the other: zero if they clear each other there already.
  double _gapAlong(int i, int j, Float64List across) {
    final reach = _radius[i] + _radius[j];
    final offset = across[i] - across[j];
    return math.sqrt(math.max(0, reach * reach - offset * offset));
  }

  void _separate() {
    for (var i = 0; i < _ids.length; i++) {
      _shiftX[i] = 0;
      _shiftY[i] = 0;
    }
    for (var i = 0; i < _ids.length; i++) {
      for (var j = i + 1; j < _ids.length; j++) {
        var dx = _x[j] - _x[i];
        var dy = _y[j] - _y[i];
        var distance = math.sqrt(dx * dx + dy * dy);
        final overlap = _radius[i] + _radius[j] - distance;
        if (overlap <= 0) continue;
        if (distance < 1e-9) {
          final angle = (i * maxItems + j + 1) * _goldenAngle;
          dx = math.cos(angle);
          dy = math.sin(angle);
          distance = 1;
        }
        // The smaller circle gives way more, in proportion to its area.
        final areaI = _radius[i] * _radius[i];
        final areaJ = _radius[j] * _radius[j];
        final shareI = areaJ / (areaI + areaJ);
        final pushX = dx / distance * overlap;
        final pushY = dy / distance * overlap;
        _shiftX[i] -= pushX * shareI;
        _shiftY[i] -= pushY * shareI;
        _shiftX[j] += pushX * (1 - shareI);
        _shiftY[j] += pushY * (1 - shareI);
      }
    }
    for (var i = 0; i < _ids.length; i++) {
      _x[i] += _shiftX[i] * _relaxation;
      _y[i] += _shiftY[i] * _relaxation;
    }
  }

  void _contain() {
    for (var i = 0; i < _ids.length; i++) {
      _x[i] = _clampInside(_x[i], _radius[i], width);
      _y[i] = _clampInside(_y[i], _radius[i], height);
    }
  }

  double _clampInside(double value, double radius, double extent) {
    final low = radius;
    final high = extent - radius;
    if (high < low) return extent / 2;
    return value < low ? low : (value > high ? high : value);
  }

  bool _isAtRest() {
    for (var i = 0; i < _ids.length; i++) {
      final dx = _x[i] - _previousX[i];
      final dy = _y[i] - _previousY[i];
      if (dx * dx + dy * dy > _restSpeed * _restSpeed) return false;
    }
    return true;
  }

  bool _isPacked() {
    for (var i = 0; i < _ids.length; i++) {
      for (var j = i + 1; j < _ids.length; j++) {
        final dx = _x[j] - _x[i];
        final dy = _y[j] - _y[i];
        final distance = math.sqrt(dx * dx + dy * dy);
        if (_radius[i] + _radius[j] - distance > overlapTolerance) {
          return false;
        }
      }
    }
    return true;
  }

  void _assignItems(List<CirclePackingItem> items) {
    assert(
      items.isNotEmpty && items.length <= maxItems,
      'A packing holds 1 to $maxItems circles, got ${items.length}',
    );
    assert(
      items.map((item) => item.id).toSet().length == items.length,
      'The ids of the circles must be unique',
    );
    assert(
      items.every((item) => item.diameter > 0),
      'A circle needs a positive diameter',
    );
    final oldIds = _ids;
    final oldX = Float64List.fromList(_x);
    final oldY = Float64List.fromList(_y);
    _ids = List.unmodifiable([for (final item in items) item.id]);
    for (var i = 0; i < items.length; i++) {
      _radius[i] = items[i].diameter / 2;
      final old = oldIds.indexOf(items[i].id);
      if (old >= 0) {
        _x[i] = oldX[old];
        _y[i] = oldY[old];
      } else {
        _seedPosition(i);
      }
    }
    _contain();
    for (var i = 0; i < items.length; i++) {
      _previousX[i] = _x[i];
      _previousY[i] = _y[i];
    }
    _settled = false;
    _stepCount = 0;
  }

  /// Puts circle [index] at a position drawn from a generator seeded by [seed]
  /// and its id, redrawn while it starts on top of an earlier circle.
  void _seedPosition(int index) {
    final random = _SeededRandom(seed, _ids[index]);
    final rangeX = math.max<double>(0, width - 2 * _radius[index]);
    final rangeY = math.max<double>(0, height - 2 * _radius[index]);
    for (var attempt = 0; attempt < _startTries; attempt++) {
      _x[index] = _radius[index] + random.next() * rangeX;
      _y[index] = _radius[index] + random.next() * rangeY;
      if (!_startsOnTop(index)) return;
    }
  }

  bool _startsOnTop(int index) {
    for (var i = 0; i < index; i++) {
      final dx = _x[i] - _x[index];
      final dy = _y[i] - _y[index];
      if (dx * dx + dy * dy < _minStartGap * _minStartGap) return true;
    }
    return false;
  }
}

/// A 32 bit linear congruential generator, seeded from a seed and a string.
/// The products stay below 2^53, so it gives the same numbers on every
/// platform, the web included.
class _SeededRandom {
  new(int seed, String id) : _state = (_hash(id) ^ seed) & _mask {
    next();
    next();
  }

  static const _mask = 0xffffffff;

  int _state;

  /// The next number in [0, 1).
  double next() {
    _state = (_state * 1664525 + 1013904223) & _mask;
    return (_state >>> 8) / 0x1000000;
  }

  static int _hash(String text) {
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash = ((hash ^ unit) * 16777619) & _mask;
    }
    return hash;
  }
}
