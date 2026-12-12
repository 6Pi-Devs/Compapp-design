import 'dart:ui' as ui;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/foundation/glass_tier_override.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';

const _radius = BorderRadius.all(Radius.circular(AppRadius.tile));

final ui.ImageFilter _tier2 = ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3);

ui.ImageFilter _lens(ui.Rect pane) => _tier2;

Future<void> _pump(
  WidgetTester tester, {
  required bool supported,
  GlassLensFilter? tier2,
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

// A surface is measured after the frame that paints it, and rebuilt for it.
Future<void> _settle(WidgetTester tester) => tester.pump();

bool _grouped(WidgetTester tester, Finder surface) =>
    tester
        .renderObject<RenderBackdropFilter>(
          find.descendant(of: surface, matching: find.byType(BackdropFilter)),
        )
        .backdropKey !=
    null;

void main() {
  group('the tier of Glass', () {
    testWidgets('is tier 2 where the shader filter is supported and loaded', (
      tester,
    ) async {
      await _pump(tester, supported: true, tier2: _lens);
      await _settle(tester);

      expect(_backdropFilter(tester), same(_tier2));
    });

    testWidgets('is tier 1 until the surface has been measured', (
      tester,
    ) async {
      await _pump(tester, supported: true, tier2: _lens);

      expect(_backdropFilter(tester), same(GlassSurface.filter));
    });

    testWidgets('is tier 1 while the lens is still loading', (tester) async {
      await _pump(tester, supported: true);
      await _settle(tester);

      expect(_backdropFilter(tester), same(GlassSurface.filter));
    });

    testWidgets('is tier 1 where the shader filter is not supported', (
      tester,
    ) async {
      await _pump(tester, supported: false, tier2: _lens);
      await _settle(tester);

      expect(_backdropFilter(tester), same(GlassSurface.filter));
    });

    testWidgets('moves to tier 2 when the lens has loaded', (tester) async {
      await _pump(tester, supported: true);
      await _settle(tester);
      expect(_backdropFilter(tester), same(GlassSurface.filter));

      await _pump(tester, supported: true, tier2: _lens);
      await _settle(tester);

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
          tier2: _lens,
          reduceTransparency: reduceTransparency,
          highContrast: highContrast,
        );

        expect(find.byType(BackdropFilter), findsNothing);
      });
    }

    testWidgets('is not grouped on tier 2 and grouped on tier 1', (
      tester,
    ) async {
      Future<void> pumpGroup(GlassLensFilter? tier2) => tester.pumpWidget(
        host(
          GlassTierOverride(
            supported: true,
            tier2: tier2,
            child: const AppGlassGroup(
              child: SizedBox(
                height: 60,
                child: GlassSurface(
                  borderRadius: _radius,
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      );

      await pumpGroup(null);
      await _settle(tester);
      expect(_grouped(tester, find.byType(GlassSurface)), isTrue);

      await pumpGroup(_lens);
      await _settle(tester);
      expect(_backdropFilter(tester), same(_tier2));
      expect(_grouped(tester, find.byType(GlassSurface)), isFalse);
    });

    testWidgets('gives each surface of a group the rect of its own pane', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      final panes = <ui.Rect>[];
      ui.ImageFilter lens(ui.Rect pane) {
        panes.add(pane);
        return _tier2;
      }

      await tester.pumpWidget(
        host(
          GlassTierOverride(
            supported: true,
            tier2: lens,
            child: const AppGlassGroup(
              child: Column(
                children: [
                  SizedBox(
                    key: ValueKey('top'),
                    height: 60,
                    child: GlassSurface(
                      borderRadius: _radius,
                      child: SizedBox.expand(),
                    ),
                  ),
                  SizedBox(
                    key: ValueKey('bottom'),
                    height: 80,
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
      await _settle(tester);

      final top = tester.getRect(find.byKey(const ValueKey('top')));
      final bottom = tester.getRect(find.byKey(const ValueKey('bottom')));
      expect(top.top, isNot(bottom.top));
      expect(
        panes,
        containsAll([
          ui.Rect.fromLTWH(
            top.left * 2,
            top.top * 2,
            top.width * 2,
            top.height * 2,
          ),
          ui.Rect.fromLTWH(
            bottom.left * 2,
            bottom.top * 2,
            bottom.width * 2,
            bottom.height * 2,
          ),
        ]),
      );
    });

    testWidgets('follows the pane when it moves', (tester) async {
      final panes = <ui.Rect>[];
      ui.ImageFilter lens(ui.Rect pane) {
        panes.add(pane);
        return _tier2;
      }

      Future<void> pumpAt(double top) => tester.pumpWidget(
        host(
          GlassTierOverride(
            supported: true,
            tier2: lens,
            child: Padding(
              padding: EdgeInsets.only(top: top),
              child: const SizedBox(
                height: 60,
                child: GlassSurface(
                  borderRadius: _radius,
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      );

      await pumpAt(0);
      await _settle(tester);
      final before = panes.last;
      await pumpAt(40);
      await _settle(tester);

      expect(panes.last.top, before.top + 40 * tester.view.devicePixelRatio);
    });

    testWidgets('follows a move that does not repaint the surface', (
      tester,
    ) async {
      final panes = <ui.Rect>[];
      ui.ImageFilter lens(ui.Rect pane) {
        panes.add(pane);
        return _tier2;
      }

      final offset = ValueNotifier<double>(0);
      addTearDown(offset.dispose);
      await tester.pumpWidget(
        host(
          GlassTierOverride(
            supported: true,
            tier2: lens,
            child: ValueListenableBuilder<double>(
              valueListenable: offset,
              child: const RepaintBoundary(
                child: SizedBox(
                  height: 60,
                  child: GlassSurface(
                    borderRadius: _radius,
                    child: SizedBox.expand(),
                  ),
                ),
              ),
              builder: (context, dy, child) =>
                  Transform.translate(offset: Offset(0, dy), child: child),
            ),
          ),
        ),
      );
      await _settle(tester);
      final before = panes.last;

      offset.value = 40;
      await tester.pump();
      await _settle(tester);

      expect(panes.last.top, before.top + 40 * tester.view.devicePixelRatio);
    });

    testWidgets('measures a pane under a scale at its scaled size', (
      tester,
    ) async {
      final panes = <ui.Rect>[];
      ui.ImageFilter lens(ui.Rect pane) {
        panes.add(pane);
        return _tier2;
      }

      await tester.pumpWidget(
        host(
          GlassTierOverride(
            supported: true,
            tier2: lens,
            child: Center(
              child: Transform.scale(
                scale: 0.5,
                child: const SizedBox(
                  width: 200,
                  height: 100,
                  child: GlassSurface(
                    borderRadius: _radius,
                    child: SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await _settle(tester);

      final shown = tester.getRect(find.byType(GlassSurface));
      final ratio = tester.view.devicePixelRatio;
      expect(shown.width, 100);
      expect(panes.last.width, shown.width * ratio);
      expect(panes.last.height, shown.height * ratio);
    });
  });
}
