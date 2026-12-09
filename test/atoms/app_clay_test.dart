import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';
import '../helpers/painted_color.dart';

const _content = SizedBox(height: 80, child: Center(child: Text('Email')));

Future<void> _pump(
  WidgetTester tester, {
  AppClayShape shape = AppClayShape.tile,
  bool sunken = false,
  bool? highContrast,
  ThemeData? theme,
  Widget child = _content,
}) {
  return tester.pumpWidget(
    AppAccessibilityScope(
      highContrast: highContrast,
      child: host(
        AppClay(shape: shape, sunken: sunken, child: child),
        theme: theme,
      ),
    ),
  );
}

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(AppClay),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

void main() {
  group('raised', () {
    testWidgets('is clay with a line hairline and the clay shadow', (
      tester,
    ) async {
      await _pump(tester);
      final scheme = CompappTheme.light.colorScheme;
      final decoration = _decoration(tester);

      expect(decoration.color, scheme.surfaceContainerLowest);
      expect(decoration.border, Border.all(color: scheme.outlineVariant));
      expect(decoration.boxShadow, AppShadows.clay);
      expect(decoration.border!.top.width, AppSizes.hairline);
    });

    testWidgets('paints the clay behind its child', (tester) async {
      await _pump(tester);

      expect(
        await paintedColorAt(tester, hostBoundaryKey, const Offset(40, 40)),
        CompappTheme.light.colorScheme.surfaceContainerLowest,
      );
    });

    testWidgets('is night-raise in the dark theme', (tester) async {
      await _pump(tester, theme: CompappTheme.dark);

      expect(_decoration(tester).color, const Color(0xFF1A1236));
    });
  });

  testWidgets('sunken is clay-sunken with no hairline and no shadow', (
    tester,
  ) async {
    await _pump(tester, sunken: true);
    final decoration = _decoration(tester);

    expect(
      decoration.color,
      CompappTheme.light.colorScheme.surfaceContainerHigh,
    );
    expect(decoration.border, isNull);
    expect(decoration.boxShadow, isNull);
  });

  for (final (name, radius) in [
    ('row', AppRadius.row),
    ('tile', AppRadius.tile),
    ('sheet', AppRadius.sheet),
  ]) {
    testWidgets('the $name shape has the $name radius', (tester) async {
      await _pump(tester, shape: AppClayShape.values.byName(name));

      expect(_decoration(tester).borderRadius, BorderRadius.circular(radius));
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AppClay),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(
        material.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      );
      expect(material.clipBehavior, Clip.antiAlias);
    });
  }

  group('high contrast', () {
    for (final sunken in [false, true]) {
      testWidgets(
        'gives ${sunken ? 'sunken' : 'raised'} clay an ink-muted hairline',
        (tester) async {
          await _pump(tester, sunken: sunken, highContrast: true);

          expect(
            _decoration(tester).border,
            Border.all(color: CompappTheme.light.colorScheme.outline),
          );
        },
      );
    }
  });

  testWidgets('shows the ink of a button inside on the clay', (tester) async {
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
    final clay = tester.renderObject(find.byType(AppClay));
    var hostedByClay = false;
    for (RenderObject? node = inkHost as RenderObject; node != null;) {
      if (node == clay) hostedByClay = true;
      node = node.parent;
    }
    expect(hostedByClay, isTrue, reason: 'the ink paints on the clay');
    await gesture.up();
  });

  testWidgets('adds no semantics and keeps the child', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    expect(semanticsLabels(tester), ['Email']);
    handle.dispose();
  });
}
