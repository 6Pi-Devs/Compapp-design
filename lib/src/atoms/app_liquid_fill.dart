import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/liquid_fill_painter.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:flutter/widgets.dart';

/// The liquid of a running item: it fills its box from the bottom up to
/// [level], under a slow wave, clipped to the corners of a tile
/// (`radius.tile`).
///
/// When it appears the liquid rises from empty to [level]
/// (`AppMotion.liquidRise`), then idles as a wave (`AppMotion.liquidWave` or
/// `liquidWaveMax`, by [staggerIndex]). A new [level] glides there the same
/// way. When [running] turns false it drains (`AppMotion.liquidDrain`) and
/// its tickers stop. The level is a prop: the widget holds no clock.
///
/// Under reduce motion the level is set at once, the surface is flat and the
/// drain is a fade (`AppMotion.liquidDrainReduced`). Its tickers follow
/// [TickerMode], so a liquid off screen (another tab, a route below) or in a
/// paused app does not tick, and one that appears with tickers off shows its
/// level without rising. Only the liquid repaints while it moves
/// (`RepaintBoundary`).
///
/// It fills its parent's constraints, so it sits under the content of a tile
/// (`Positioned.fill` in a `Stack`). It is decorative and adds no semantics:
/// the tile always says the time and its words.
class AppLiquidFill extends StatefulWidget {
  const new({
    required this.level,
    required this.color,
    this.running = true,
    this.staggerIndex = 0,
    super.key,
  });

  /// How full the box is, from 0 (empty) to 1 (full): the remaining time
  /// over the usual duration. Values outside are clamped.
  final double level;

  /// The colour of the liquid, such as iris-deep (`AppColors.irisDeep`) on an
  /// iris tile for the person's own item, or a soft tint on Clay for someone
  /// else's.
  final Color color;

  /// False drains the liquid: it falls to empty and stops.
  final bool running;

  /// Position of the liquid among its neighbours: even indexes loop over
  /// `AppMotion.liquidWave` and odd ones over `liquidWaveMax`, so two liquids
  /// side by side do not move in step.
  final int staggerIndex;

  @override
  State<AppLiquidFill> createState() => _AppLiquidFillState();
}

class _AppLiquidFillState extends State<AppLiquidFill>
    with TickerProviderStateMixin {
  late final AnimationController _level = AnimationController(vsync: this)
    ..addStatusListener((_) => _syncWave());

  /// Opacity of the liquid: below 1 only while it fades out under reduce
  /// motion. Once faded it is empty again, ready to rise.
  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  )..addStatusListener(_onFade);

  /// The phase the painter reads: the wave while it runs, else 0.
  final ProxyAnimation _phase = ProxyAnimation();

  AnimationController? _wave;
  bool _appeared = false;
  bool _reduced = false;

  double get _target => widget.running ? widget.level.clamp(0.0, 1.0) : 0;

  Duration get _wavePeriod => widget.staggerIndex.isEven
      ? AppMotion.liquidWave
      : AppMotion.liquidWaveMax;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AccessibilityPreferences.reduceMotionOf(context);
    final ticking = TickerMode.valuesOf(context).enabled;
    if (!_appeared) {
      _appeared = true;
      if (_reduced || !ticking || !widget.running) {
        _level.value = _target;
      } else {
        _rise();
      }
    } else if (_reduced && _level.isAnimating) {
      _settle();
    }
    _syncWave();
  }

  @override
  void didUpdateWidget(AppLiquidFill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.running && !widget.running) {
      _drain();
    } else if (!oldWidget.running && widget.running) {
      if (_fade.value < 1) _level.value = 0;
      _fade.value = 1;
      _reduced ? _settle() : _rise();
    } else if (oldWidget.level != widget.level && widget.running) {
      _reduced ? _settle() : _rise();
    }
    if (_wave case final wave? when wave.duration != _wavePeriod) {
      wave
        ..duration = _wavePeriod
        ..repeat();
    }
    _syncWave();
  }

  void _rise() {
    _level.animateTo(
      _target,
      duration: AppMotion.liquidRise,
      curve: AppMotion.liquidRiseCurve,
    );
  }

  void _settle() => _level.value = _target;

  void _drain() {
    if (_reduced) {
      _level.stop();
      _fade.animateBack(0, duration: AppMotion.liquidDrainReduced.duration);
    } else {
      _level.animateTo(
        0,
        duration: AppMotion.liquidDrain,
        curve: AppMotion.liquidDrainCurve,
      );
    }
  }

  void _onFade(AnimationStatus status) {
    if (status.isDismissed && !widget.running) {
      _level.value = 0;
      _fade.value = 1;
    }
  }

  /// Runs the wave while there is a liquid to move and motion is not
  /// reduced, and disposes of its ticker otherwise.
  void _syncWave() {
    final waving = !_reduced && (_level.isAnimating || _level.value > 0);
    if (!waving) {
      _phase.parent = kAlwaysDismissedAnimation;
      _wave?.dispose();
      _wave = null;
      return;
    }
    final wave = _wave ??= AnimationController(
      vsync: this,
      duration: _wavePeriod,
    );
    _phase.parent = wave;
    if (!wave.isAnimating) wave.repeat();
  }

  @override
  void dispose() {
    _wave?.dispose();
    _fade.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _fade,
        child: SizedBox.expand(
          child: CustomPaint(
            painter: LiquidFillPainter(
              level: _level,
              phase: _phase,
              color: widget.color,
              borderRadius: const BorderRadius.all(
                Radius.circular(AppRadius.tile),
              ),
              amplitude: _reduced ? 0 : AppSizes.liquidWaveAmplitude,
            ),
          ),
        ),
      ),
    );
  }
}
