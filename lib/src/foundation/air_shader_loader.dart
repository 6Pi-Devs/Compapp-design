import 'dart:ui' show FragmentProgram;

import 'package:flutter/foundation.dart';

/// Loads the program of the drifting Air ground (`shaders/air.frag`) once
/// for the whole app. A program that fails to load is null and is not kept,
/// so the next caller tries again; until then the Air stays the still mesh.
abstract final class AirShaderLoader {
  static const asset = 'packages/compapp_design/shaders/air.frag';

  static Future<FragmentProgram?> Function() _loader = _fromAsset;
  static Future<FragmentProgram?>? _program;

  static Future<FragmentProgram?> _fromAsset() =>
      FragmentProgram.fromAsset(asset);

  static Future<FragmentProgram?> load() => _program ??= _guarded(_loader);

  static Future<FragmentProgram?> _guarded(
    Future<FragmentProgram?> Function() loader,
  ) async {
    FragmentProgram? program;
    try {
      program = await loader();
    } on Object {
      // The still mesh is the designed fallback of a program that cannot
      // load (no shader support, a missing asset), so the failure is a value.
      program = null;
    }
    if (program == null && identical(loader, _loader)) _program = null;
    return program;
  }

  /// Replaces how the program is loaded, null restoring the asset, and
  /// forgets the program loaded so far.
  @visibleForTesting
  static void useLoaderForTesting(Future<FragmentProgram?> Function()? loader) {
    _loader = loader ?? _fromAsset;
    _program = null;
  }
}
