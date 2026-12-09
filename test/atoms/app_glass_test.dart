import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';

Future<void> _pump(
  WidgetTester tester, {
  AppGlassShape shape = AppGlassShape.tile,
  Widget child = const SizedBox(height: 80, child: Text('Kitchen')),
}) => tester.pumpWidget(host(AppGlass(shape: shape, child: child)));

void main() {
  test('the default shape is a callout tile', () {
    expect(const AppGlass(child: SizedBox()).shape, AppGlassShape.tile);
  });

  for (final (shape, radius) in [
    (AppGlassShape.pill, AppRadius.pill),
    (AppGlassShape.tile, AppRadius.tile),
    (AppGlassShape.sheet, AppRadius.sheet),
  ]) {
    testWidgets('the ${shape.name} shape has the ${shape.name} radius', (
      tester,
    ) async {
      await _pump(tester, shape: shape);

      expect(
        tester.widget<GlassSurface>(find.byType(GlassSurface)).borderRadius,
        BorderRadius.circular(radius),
      );
    });
  }

  testWidgets('is painted by the one glass surface', (tester) async {
    await _pump(tester);

    expect(find.byType(GlassSurface), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('shows the ink of a button inside on the glass', (tester) async {
    await _pump(
      tester,
      child: SizedBox(
        height: 80,
        child: InkWell(onTap: () {}, child: const SizedBox.expand()),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(InkWell)),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final inkHost = Material.of(tester.element(find.byType(InkWell)));
    final glass = tester.renderObject(find.byType(AppGlass));
    var hostedByGlass = false;
    for (RenderObject? node = inkHost as RenderObject; node != null;) {
      if (node == glass) hostedByGlass = true;
      node = node.parent;
    }
    expect(hostedByGlass, isTrue, reason: 'the ink paints on the glass');
    await gesture.up();
  });

  testWidgets('adds no semantics and keeps the child', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    expect(semanticsLabels(tester), ['Kitchen']);
    handle.dispose();
  });
}
