import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';
import '../helpers/painted_color.dart';

const _side = 72.0;

/// The sampled pixel is a few levels off the exact stop: the gradient moves
/// across the pixel the sample lands on.
const double _tolerance = 6 / 255;

Future<void> _pump(
  WidgetTester tester, {
  required Color color,
  AppLightShape shape = AppLightShape.orb,
  Widget? child,
  ThemeData? theme,
}) {
  return tester.pumpWidget(
    host(
      Center(
        child: SizedBox.square(
          dimension: _side,
          child: AppLight(color: color, shape: shape, child: child),
        ),
      ),
      theme: theme,
    ),
  );
}

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find.descendant(
                of: find.byType(AppLight),
                matching: find.byType(DecoratedBox),
              ),
            )
            .decoration
        as BoxDecoration;

void main() {
  final lights = AppColors.light.lights;

  for (final (i, color) in lights.indexed) {
    testWidgets('member light $i is a lit orb with its glow and ring', (
      tester,
    ) async {
      await _pump(tester, color: color);
      final decoration = _decoration(tester);

      expect(decoration.shape, BoxShape.circle);
      expect(decoration.gradient, AppShadows.lightFill(color));
      expect(decoration.boxShadow, AppShadows.light(color));
    });
  }

  testWidgets('the tile shape is a box with the tile radius', (tester) async {
    await _pump(tester, color: lights.first, shape: AppLightShape.tile);
    final decoration = _decoration(tester);

    expect(decoration.shape, BoxShape.rectangle);
    expect(decoration.borderRadius, BorderRadius.circular(AppRadius.tile));
  });

  testWidgets('fills its parent without a child', (tester) async {
    await _pump(tester, color: lights.first);

    expect(tester.getSize(find.byType(AppLight)), const Size.square(_side));
  });

  testWidgets('is white at the highlight and the light at the rim', (
    tester,
  ) async {
    final color = lights.first;
    await _pump(tester, color: color);
    final origin =
        tester.getTopLeft(find.byType(AppLight)) -
        tester.getTopLeft(find.byKey(hostBoundaryKey));

    final highlight = await paintedColorAt(
      tester,
      hostBoundaryKey,
      origin + const Offset(_side * 0.32, _side * 0.26),
    );
    final rim = await paintedColorAt(
      tester,
      hostBoundaryKey,
      origin + const Offset(_side * 0.7, _side * 0.7),
    );

    for (final (painted, expected) in [
      (highlight, AppShadows.lightHighlight),
      (rim, color),
    ]) {
      expect((painted.r - expected.r).abs(), lessThanOrEqualTo(_tolerance));
      expect((painted.g - expected.g).abs(), lessThanOrEqualTo(_tolerance));
      expect((painted.b - expected.b).abs(), lessThanOrEqualTo(_tolerance));
    }
  });

  testWidgets('keeps its light at night and dims the ring', (tester) async {
    final color = AppColors.dark.lights.first;
    await _pump(tester, color: color, theme: CompappTheme.dark);

    expect(_decoration(tester).gradient, AppShadows.lightFill(color));
    expect(_decoration(tester).boxShadow, AppShadows.lightNight(color));
    expect(color, lights.first);
  });

  testWidgets('adds no semantics and keeps the child', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, color: lights.first, child: const Text('A'));

    expect(semanticsLabels(tester), ['A']);
    handle.dispose();
  });
}
