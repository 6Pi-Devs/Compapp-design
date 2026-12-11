import 'dart:ui' as ui;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/foundation/glass_tier_override.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';

const _radius = BorderRadius.all(Radius.circular(AppRadius.tile));

final ui.ImageFilter _tier2 = ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3);

Future<void> _pump(
  WidgetTester tester, {
  required bool supported,
  ui.ImageFilter? tier2,
  bool? reduceTransparency,
  bool? highContrast,
}) {
  return tester.pumpWidget(
    AppAccessibilityScope(
      reduceTransparency: reduceTransparency,
      highContrast: highContrast,
      child: host(
        GlassTierOverride(
          supported: supported,
          tier2: tier2,
          child: const SizedBox(
            height: 120,
            child: GlassSurface(
              borderRadius: _radius,
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );
}

ui.ImageFilter? _backdropFilter(WidgetTester tester) =>
    tester.widget<BackdropFilter>(find.byType(BackdropFilter)).filter;

void main() {
  group('the tier of Glass', () {
    testWidgets('is tier 2 where the shader filter is supported and loaded', (
      tester,
    ) async {
      await _pump(tester, supported: true, tier2: _tier2);

      expect(_backdropFilter(tester), same(_tier2));
    });

    testWidgets('is tier 1 while the lens is still loading', (tester) async {
      await _pump(tester, supported: true);

      expect(_backdropFilter(tester), same(GlassSurface.filter));
    });

    testWidgets('is tier 1 where the shader filter is not supported', (
      tester,
    ) async {
      await _pump(tester, supported: false, tier2: _tier2);

      expect(_backdropFilter(tester), same(GlassSurface.filter));
    });

    testWidgets('moves to tier 2 when the lens has loaded', (tester) async {
      await _pump(tester, supported: true);
      expect(_backdropFilter(tester), same(GlassSurface.filter));

      await _pump(tester, supported: true, tier2: _tier2);

      expect(_backdropFilter(tester), same(_tier2));
    });

    testWidgets('is tier 1 without an override on an engine without Impeller', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            height: 120,
            child: GlassSurface(
              borderRadius: _radius,
              child: SizedBox.expand(),
            ),
          ),
        ),
      );

      expect(ui.ImageFilter.isShaderFilterSupported, isFalse);
      expect(_backdropFilter(tester), same(GlassSurface.filter));
    });

    for (final (name, reduceTransparency, highContrast) in [
      ('reduce transparency', true, null),
      ('high contrast', null, true),
    ]) {
      testWidgets('is Clay under $name even where tier 2 is loaded', (
        tester,
      ) async {
        await _pump(
          tester,
          supported: true,
          tier2: _tier2,
          reduceTransparency: reduceTransparency,
          highContrast: highContrast,
        );

        expect(find.byType(BackdropFilter), findsNothing);
      });
    }

    testWidgets(
      'shares the one tier 2 filter between the surfaces of a group',
      (tester) async {
        await tester.pumpWidget(
          host(
            GlassTierOverride(
              supported: true,
              tier2: _tier2,
              child: const AppGlassGroup(
                child: Column(
                  children: [
                    SizedBox(
                      height: 60,
                      child: GlassSurface(
                        borderRadius: _radius,
                        child: SizedBox.expand(),
                      ),
                    ),
                    SizedBox(
                      height: 60,
                      child: GlassSurface(
                        borderRadius: _radius,
                        child: SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final filters = tester
            .widgetList<BackdropFilter>(find.byType(BackdropFilter))
            .map((filter) => filter.filter)
            .toList();
        expect(filters, hasLength(2));
        expect(filters.first, same(filters.last));
      },
    );
  });
}
