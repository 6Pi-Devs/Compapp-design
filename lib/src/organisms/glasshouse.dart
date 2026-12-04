import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/glasshouse_life.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_atlas.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_motion.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_painter.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_painter.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_picture.dart';
import 'package:compapp_design/src/models/glasshouse_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// The home as a glass model, seen in isometric: the lead of the Dashboard.
///
/// The plan comes from the kinds and the order of the rooms of [view] (see
/// `GlasshouseView` for the order the app must keep). Each room is a floor
/// with the furniture of its kind, inside glass walls on a slab, as on the
/// Dashboard artboard; room names are left to the room chips.
///
/// It is drawn in two layers, each in its own `RepaintBoundary`:
///
/// - The static layer is recorded once into a picture, rasterized once into
///   an image and drawn as that image, and recorded again only when the
///   plan, the size, the pixel ratio or the theme changes.
/// - The animated layer above it draws who is in and what runs: each
///   occupant is an orb with their initials over a pool of their light (the
///   `occupants` of a room are spread, never stacked), each running item a
///   beacon with its glyph and the ring of its progress (ember when it is
///   overdue), and a room that `glow`s lights its windows. Orbs and beacons
///   float and pools breathe; someone arriving scales in and their pool fades
///   in, and leaving plays it back. Its pictures are drawn once into an
///   atlas image, so a frame is a single draw. One ticker drives it, and only
///   while something moves: it repaints without a rebuild and never repaints
///   the static layer. The ticker follows [TickerMode] and stops while the
///   app is hidden. Under reduce motion nothing floats or breathes and
///   arrivals and departures are a short fade, so the ticker runs only
///   during those.
///
/// Selection, the callout and the room chips (Compapp-design#74) come next;
/// until then a crowded home is drawn whole.
///
/// The house is decorative for assistive technology and excluded from
/// semantics: the room chips are its semantic twin. It takes the width it is
/// given and keeps the aspect ratio of the house; a home with no rooms draws
/// nothing.
class Glasshouse extends StatefulWidget {
  const new({required this.view, super.key});

  /// The rooms of the home, in creation order, and the selected one.
  final GlasshouseView view;

  @override
  State<Glasshouse> createState() => _GlasshouseState();
}

class _GlasshouseState extends State<Glasshouse>
    with SingleTickerProviderStateMixin {
  late GlasshousePlan _plan = GlasshousePlan.pack(widget.view.rooms);
  late GlasshouseScene _scene = GlasshouseScene.of(_plan);
  GlasshouseStaticPicture? _static;

  late final GlasshouseLifeMotion _motion = GlasshouseLifeMotion(
    GlasshouseLife.of(_plan, _scene, widget.view.rooms),
  );

  /// The time of the animated layer: where the ticker stopped last, plus
  /// how long it has run since it started again.
  final ValueNotifier<Duration> _clock = ValueNotifier(Duration.zero);
  Duration _clockAtStart = Duration.zero;
  late final Ticker _ticker = createTicker(_tick);
  final GlasshouseLifeAtlas _atlas = GlasshouseLifeAtlas();
  late GlasshouseLifePalette _lifePalette;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = Theme.of(context);
    final palette = GlasshousePalette.of(theme.colorScheme, context.appColors);
    if (_static?.palette != palette) _record(palette);
    _lifePalette = GlasshouseLifePalette.of(
      theme.colorScheme,
      context.appColors,
    );
    _reduced = AccessibilityPreferences.reduceMotionOf(context);
    _motion.length = _reduced
        ? AppMotion.presenceOrbReduced.duration
        : AppMotion.presence;
    _syncTicker();
  }

  @override
  void didUpdateWidget(Glasshouse oldWidget) {
    super.didUpdateWidget(oldWidget);
    final plan = GlasshousePlan.pack(widget.view.rooms);
    if (plan != _plan) {
      _plan = plan;
      _scene = GlasshouseScene.of(plan);
      _record(_static!.palette);
    }
    _motion.update(
      GlasshouseLife.of(_plan, _scene, widget.view.rooms),
      _clock.value,
      reduced: _reduced,
    );
    _syncTicker();
  }

  /// Whether the animated layer moves: something idles, or a change is
  /// still under way.
  bool get _moving =>
      (!_reduced && _motion.life.idles) || !_motion.settledAt(_clock.value);

  /// Runs the ticker while the animated layer moves, and only then.
  void _syncTicker() {
    if (_moving) {
      if (_ticker.isActive) return;
      _clockAtStart = _clock.value;
      _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _tick(Duration elapsed) {
    _clock.value = _clockAtStart + elapsed;
    if (!_moving) _ticker.stop();
  }

  /// Starts a new static picture for the current scene in [palette].
  void _record(GlasshousePalette palette) {
    _static?.dispose();
    _static = GlasshouseStaticPicture(scene: _scene, palette: palette);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    _atlas.dispose();
    _static?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_scene.isEmpty) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: _scene.aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: GlasshouseStaticPainter(
                  _static!,
                  pixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
              ),
            ),
            RepaintBoundary(
              child: CustomPaint(
                painter: GlasshouseLifePainter(
                  plan: _plan,
                  scene: _scene,
                  motion: _motion,
                  clock: _clock,
                  palette: _lifePalette,
                  atlas: _atlas,
                  pixelRatio: MediaQuery.devicePixelRatioOf(context),
                  reduced: _reduced,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
