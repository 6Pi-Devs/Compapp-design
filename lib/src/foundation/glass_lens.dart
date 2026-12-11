import 'dart:async';
import 'dart:ui' as ui;

import 'package:compapp_design/src/tokens/app_materials.dart';
import 'package:flutter/foundation.dart';

/// The lens of Glass tier 2: a fragment shader that bends the backdrop along
/// the edges of a pane. Its program loads once, on first need, and never
/// again; until it has loaded, and for good if it fails, Glass stays tier 1.
abstract final class GlassLens {
  static const String asset = 'packages/compapp_design/shaders/glass_lens.frag';

  /// The floats `ImageFilter.shader` reserves: the engine writes the size of
  /// the filter input there (`uniform vec2 u_size`).
  static const int _bandUniform = 2;
  static const int _strengthUniform = 3;

  static final ValueNotifier<ui.FragmentProgram?> _program = ValueNotifier(
    null,
  );
  static final Map<(ui.ImageFilter, double), ui.ImageFilter> _filters = {};
  static bool _started = false;

  /// The lens program, null until it has loaded. Reading it starts the load,
  /// so call it only where tier 2 can run.
  static ValueListenable<ui.FragmentProgram?> get program {
    if (!_started) {
      _started = true;
      unawaited(_load());
    }
    return _program;
  }

  /// The shader of [program] with the lens tokens in device pixels at
  /// [pixelRatio].
  static ui.FragmentShader shader(
    ui.FragmentProgram program, {
    required double pixelRatio,
  }) {
    return program.fragmentShader()
      ..setFloat(_bandUniform, AppMaterials.glassLensBand * pixelRatio)
      ..setFloat(_strengthUniform, AppMaterials.glassLensStrength * pixelRatio);
  }

  /// The lens applied over [tier1], built once per [pixelRatio] so every
  /// surface of a group carries the same filter.
  static ui.ImageFilter filterOver(
    ui.ImageFilter tier1,
    ui.FragmentProgram program, {
    required double pixelRatio,
  }) {
    return _filters[(tier1, pixelRatio)] ??= ui.ImageFilter.compose(
      outer: ui.ImageFilter.shader(shader(program, pixelRatio: pixelRatio)),
      inner: tier1,
    );
  }

  static Future<void> _load() async {
    try {
      _program.value = await ui.FragmentProgram.fromAsset(asset);
      // A missing asset throws an Error and an uncompilable program an
      // Exception: both must leave Glass on tier 1, so catch any object.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      // Stays on tier 1.
    }
  }
}
