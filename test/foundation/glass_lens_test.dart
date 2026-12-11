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

    test('takes the size, then the band and the strength of the lens', () {
      final shader = GlassLens.shader(program, pixelRatio: 2);

      // vec2 size, float band, float strength: a fifth float is out of range.
      expect(() => shader.setFloat(3, 1), returnsNormally);
      expect(() => shader.setFloat(4, 1), throwsA(isA<RangeError>()));
    });
  });
}
