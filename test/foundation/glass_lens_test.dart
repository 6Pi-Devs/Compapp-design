import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/glass_lens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the lens program', () {
    late ui.FragmentProgram program;

    setUpAll(() async {
      program = await ui.FragmentProgram.fromAsset('shaders/glass_lens.frag');
    });

    test('is the asset the package bundles', () {
      expect(
        GlassLens.asset,
        'packages/compapp_design/shaders/glass_lens.frag',
      );
    });

    test('takes the size, the pane, then the band and the strength', () {
      final shader = GlassLens.shader(
        program,
        pane: const ui.Rect.fromLTWH(1, 2, 3, 4),
        pixelRatio: 2,
      );

      // vec2 size, vec4 pane, float band, float strength: a ninth float is out
      // of range.
      expect(() => shader.setFloat(7, 1), returnsNormally);
      expect(() => shader.setFloat(8, 1), throwsA(isA<RangeError>()));
    });
  });

  group('the rect of a pane', () {
    test('is its origin and size in device pixels', () {
      final rect = GlassLens.paneRect(
        const ui.Offset(10, 20),
        const ui.Size(30, 40),
        2.5,
      );

      expect(rect, const ui.Rect.fromLTWH(25, 50, 75, 100));
    });
  });
}
