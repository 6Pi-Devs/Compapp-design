import 'dart:async';
import 'dart:ui' show FragmentShader;

import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/air_lights.dart';
import 'package:compapp_design/src/foundation/air_mesh_painter.dart';
import 'package:compapp_design/src/foundation/air_shader_loader.dart';
import 'package:compapp_design/src/foundation/air_shader_painter.dart';
import 'package:compapp_design/src/models/app_daypart.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Air, the ground of every screen: the air colour (`AppColors.air`)
/// with four soft pools of light, peach top left, lilac right, sky lower left
/// and butter bottom right, leaning towards the tint of [daypart]. It fills
/// its parent and paints [child], if any, on top.
///
/// The pools drift slowly (`motion.air-drift`) in one full-screen shader
/// draw inside a `RepaintBoundary`, whose time advances at most once per
/// `AppMotion.airDriftFrame` (about 15 fps) and only while tickers run
/// ([TickerMode]), so a hidden route or a paused app draws nothing. Until the
/// shader loads, or if it cannot, and under reduce motion, the pools stand
/// still as radial gradients. With reduce transparency or high contrast it
/// is the plain air colour. It is decorative and excluded from semantics;
/// [child] keeps its own.
class AppAirBackground extends StatefulWidget {
  const new({this.daypart, this.child, super.key});

  /// The part of the day the lights lean towards, from the app's clock. Null
  /// keeps them untinted.
  final AppDaypart? daypart;

  /// What sits on the air, such as a page. Only ink and ink-muted text may
  /// sit on it directly.
  final Widget? child;

  @override
  State<AppAirBackground> createState() => _AppAirBackgroundState();
}

class _AppAirBackgroundState extends State<AppAirBackground>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<Duration> _time = ValueNotifier(Duration.zero);
  late final Ticker _ticker = createTicker(_tick);

  FragmentShader? _shader;
  bool _loading = false;
  bool _plain = false;
  bool _reduced = false;
  bool _ticking = false;

  /// Drift time shown before the ticker last started: a restarted ticker
  /// counts from zero again.
  Duration _before = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _plain =
        AccessibilityPreferences.highContrastOf(context) ||
        AccessibilityPreferences.reduceTransparencyOf(context);
    _reduced = AccessibilityPreferences.reduceMotionOf(context);
    _ticking = TickerMode.valuesOf(context).enabled;
    if (!_plain && !_reduced) unawaited(_load());
    _syncTicker();
  }

  Future<void> _load() async {
    if (_shader != null || _loading) return;
    _loading = true;
    final program = await AirShaderLoader.load();
    _loading = false;
    if (!mounted || program == null) return;
    setState(() => _shader = program.fragmentShader());
    _syncTicker();
  }

  void _syncTicker() {
    final drifting = _shader != null && !_plain && !_reduced && _ticking;
    if (drifting && !_ticker.isActive) {
      _before = _time.value;
      _ticker.start();
    } else if (!drifting && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _tick(Duration elapsed) {
    final time = _before + elapsed;
    if (time - _time.value >= AppMotion.airDriftFrame) _time.value = time;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lights = AirLights.of(colors, widget.daypart);
    final shader = _shader;

    final air = _plain
        ? ColoredBox(color: colors.air)
        : RepaintBoundary(
            child: CustomPaint(
              painter: shader == null || _reduced
                  ? AirMeshPainter(ground: colors.air, lights: lights)
                  : AirShaderPainter(
                      shader: shader,
                      time: _time,
                      ground: colors.air,
                      lights: lights,
                    ),
            ),
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(child: air),
        ?widget.child,
      ],
    );
  }
}
