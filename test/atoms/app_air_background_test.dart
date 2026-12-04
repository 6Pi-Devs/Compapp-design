import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contrast.dart';
import '../helpers/painted_color.dart';
import '../helpers/painted_pixels.dart';

const _boundaryKey = Key('air-boundary');
const _phone = Size(390, 844);
const _tablet = Size(768, 1024);

Future<void> _pump(
  WidgetTester tester, {
  Size size = _phone,
  ThemeData? theme,
  bool? highContrast,
  bool? reduceTransparency,
  Widget? child,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    AppAccessibilityScope(
      highContrast: highContrast,
      reduceTransparency: reduceTransparency,
      child: MaterialApp(
        theme: theme ?? CompappTheme.light,
        home: RepaintBoundary(
          key: _boundaryKey,
          child: AppAirBackground(child: child),
        ),
      ),
    ),
  );
}

Future<Color> _pixel(WidgetTester tester, Offset point) =>
    paintedColorAt(tester, _boundaryKey, point);

/// A neighbouring pool may reach the center of another with a trace of its
/// light, so the match allows a few levels per channel.
const double _tolerance = 4 / 255;

void _expectColor(Color actual, Color expected) {
  for (final (a, e) in [
    (actual.r, expected.r),
    (actual.g, expected.g),
    (actual.b, expected.b),
  ]) {
    expect((a - e).abs(), lessThanOrEqualTo(_tolerance), reason: '$actual');
  }
}

/// Every distinct color painted in the boundary.
Future<Set<Color>> _paintedColors(WidgetTester tester) async =>
    (await paintedPixels(tester, _boundaryKey)).toSet();

void main() {
  group('the mesh', () {
    testWidgets('fills its parent', (tester) async {
      await _pump(tester);

      expect(tester.getSize(find.byType(AppAirBackground)), _phone);
    });

    testWidgets('lights each pool at its center, as on the artboards', (
      tester,
    ) async {
      await _pump(tester);
      final colors = CompappTheme.light.extension<AppColors>()!;

      _expectColor(await _pixel(tester, const Offset(80, 80)), colors.airPeach);
      _expectColor(
        await _pixel(tester, const Offset(340, 330)),
        colors.airLilac,
      );
      _expectColor(await _pixel(tester, const Offset(50, 680)), colors.airSky);
      _expectColor(
        await _pixel(tester, const Offset(320, 764)),
        colors.airButter,
      );
    });

    testWidgets('shows the air colour where no pool reaches', (tester) async {
      await _pump(tester);

      _expectColor(
        await _pixel(tester, const Offset(389, 0)),
        CompappTheme.light.colorScheme.surface,
      );
    });

    testWidgets('uses the night ground and lights in the dark theme', (
      tester,
    ) async {
      await _pump(tester, theme: CompappTheme.dark);
      final colors = CompappTheme.dark.extension<AppColors>()!;

      _expectColor(await _pixel(tester, const Offset(80, 80)), colors.airPeach);
      _expectColor(
        await _pixel(tester, const Offset(389, 0)),
        CompappTheme.dark.colorScheme.surface,
      );
    });

    testWidgets('is drawn in its own repaint boundary', (tester) async {
      await _pump(tester);

      expect(
        find.descendant(
          of: find.byType(AppAirBackground),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is RepaintBoundary && widget.child is CustomPaint,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('paints the child on top, filling the same box', (
      tester,
    ) async {
      const childKey = Key('air.child');
      await _pump(
        tester,
        child: const ColoredBox(key: childKey, color: Color(0xFF00FF00)),
      );

      expect(tester.getSize(find.byKey(childKey)), _phone);
      _expectColor(
        await _pixel(tester, const Offset(80, 80)),
        const Color(0xFF00FF00),
      );
    });
  });

  group('text on the air', () {
    for (final (name, theme) in [
      ('light', CompappTheme.light),
      ('dark', CompappTheme.dark),
    ]) {
      for (final size in const [_phone, _tablet]) {
        testWidgets(
          'ink and ink-muted keep 4.5:1 on every painted pixel, $name, $size',
          (tester) async {
            await _pump(tester, size: size, theme: theme);
            final colors = await _paintedColors(tester);
            final scheme = theme.colorScheme;

            for (final (text, ink) in [
              ('ink', scheme.onSurface),
              ('ink-muted', scheme.onSurfaceVariant),
            ]) {
              final worst = colors
                  .map((backdrop) => contrastRatio(ink, backdrop))
                  .reduce((a, b) => a < b ? a : b);
              expect(worst, greaterThanOrEqualTo(4.5), reason: text);
            }
          },
        );
      }
    }
  });

  group('the fallback', () {
    for (final (setting, highContrast, reduceTransparency) in const [
      ('high contrast', true, null),
      ('reduce transparency', false, true),
    ]) {
      testWidgets('is the plain air colour with $setting', (tester) async {
        await _pump(
          tester,
          highContrast: highContrast,
          reduceTransparency: reduceTransparency,
        );

        expect(await _paintedColors(tester), {
          CompappTheme.light.colorScheme.surface,
        });
        expect(
          find.descendant(
            of: find.byType(AppAirBackground),
            matching: find.byType(CustomPaint),
          ),
          findsNothing,
        );
      });
    }

    testWidgets('follows high contrast from MediaQuery without a scope', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(theme: CompappTheme.light, home: const AppAirBackground()),
      );

      expect(
        find.descendant(
          of: find.byType(AppAirBackground),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
    });
  });

  group('semantics', () {
    testWidgets('the air is excluded and the child keeps its own', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, child: const Center(child: Text('Good evening')));

      expect(find.bySemanticsLabel('Good evening'), findsOneWidget);
      final root = tester.getSemantics(find.byType(AppAirBackground));
      final labels = <String>[];
      void visit(SemanticsNode node) {
        if (node.label.isNotEmpty) labels.add(node.label);
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(root);
      expect(labels, ['Good evening']);
      handle.dispose();
    });
  });
}
