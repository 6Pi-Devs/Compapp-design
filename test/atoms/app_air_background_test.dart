import 'dart:ui' show FragmentProgram;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/air_lights.dart';
import 'package:compapp_design/src/foundation/air_mesh_painter.dart';
import 'package:compapp_design/src/foundation/air_shader_loader.dart';
import 'package:compapp_design/src/foundation/air_shader_painter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
  bool? reduceMotion,
  bool ticking = true,
  AppDaypart? daypart,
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
      reduceMotion: reduceMotion,
      child: MaterialApp(
        theme: theme ?? CompappTheme.light,
        home: TickerMode(
          enabled: ticking,
          child: RepaintBoundary(
            key: _boundaryKey,
            child: AppAirBackground(daypart: daypart, child: child),
          ),
        ),
      ),
    ),
  );
}

/// The painter of the air, the still mesh or the drifting shader.
CustomPainter? _painter(WidgetTester tester) => tester
    .widget<CustomPaint>(
      find.descendant(
        of: find.byType(AppAirBackground),
        matching: find.byType(CustomPaint),
      ),
    )
    .painter;

/// The real program, loaded from the asset of this package, where it has no
/// `packages/compapp_design/` prefix.
late final FragmentProgram _program;

/// Hands the air the real program, as the loader of the app would.
void _useShader() => AirShaderLoader.useLoaderForTesting(() async => _program);

bool _drifting(WidgetTester tester) =>
    tester.binding.transientCallbackCount > 0;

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
  setUpAll(() async {
    _program = await FragmentProgram.fromAsset('shaders/air.frag');
  });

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
        AppColors.light.air,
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
        AppColors.dark.air,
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
      for (final daypart in [null, ...AppDaypart.values]) {
        for (final size in const [_phone, _tablet]) {
          testWidgets('ink and ink-muted keep 4.5:1 on every painted pixel, '
              '$name, ${daypart?.name ?? 'untinted'}, $size', (tester) async {
            await _pump(tester, size: size, theme: theme, daypart: daypart);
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
          });
        }
      }
    }
  });

  group('the daypart', () {
    for (final daypart in AppDaypart.values) {
      testWidgets('leans each light towards the ${daypart.name} tint', (
        tester,
      ) async {
        await _pump(tester, daypart: daypart);
        final lights = AirLights.of(AppColors.light, daypart);

        _expectColor(await _pixel(tester, const Offset(80, 80)), lights.peach);
        _expectColor(
          await _pixel(tester, const Offset(340, 330)),
          lights.lilac,
        );
        expect(lights.peach, isNot(AppColors.light.airPeach));
        _expectColor(
          await _pixel(tester, const Offset(389, 0)),
          AppColors.light.air,
        );
      });
    }
  });

  group('the drift', () {
    tearDown(() => AirShaderLoader.useLoaderForTesting(null));

    testWidgets('draws the shader once it loads, ticking', (tester) async {
      _useShader();
      await _pump(tester);
      await tester.pump();

      expect(_painter(tester), isA<AirShaderPainter>());
      expect(_drifting(tester), isTrue);
    });

    testWidgets('paints the lights at their places at time zero', (
      tester,
    ) async {
      _useShader();
      await _pump(tester);
      await tester.pump();

      final colors = CompappTheme.light.extension<AppColors>()!;
      for (final (point, light) in [
        (const Offset(80, 80), colors.airPeach),
        (const Offset(340, 330), colors.airLilac),
      ]) {
        final pixel = await _pixel(tester, point);
        for (final (a, e) in [
          (pixel.r, light.r),
          (pixel.g, light.g),
          (pixel.b, light.b),
        ]) {
          expect(
            (a - e).abs(),
            lessThanOrEqualTo(AirShaderPainter.grain + _tolerance),
          );
        }
      }
    });

    testWidgets('advances its time at most once per drift frame', (
      tester,
    ) async {
      _useShader();
      await _pump(tester);
      await tester.pump();
      final time = (_painter(tester)! as AirShaderPainter).time;
      final seen = <Duration>[time.value];

      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (time.value != seen.last) seen.add(time.value);
      }

      expect(seen.length, greaterThan(3));
      for (var i = 1; i < seen.length; i++) {
        expect(
          seen[i] - seen[i - 1],
          greaterThanOrEqualTo(AppMotion.airDriftFrame),
        );
      }
    });

    testWidgets('moves the pools as time goes by', (tester) async {
      _useShader();
      await _pump(tester);
      await tester.pump();
      final before = await _pixel(tester, const Offset(195, 200));

      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 100));

      expect(await _pixel(tester, const Offset(195, 200)), isNot(before));
    });

    testWidgets('stops ticking under a disabled TickerMode', (tester) async {
      _useShader();
      await _pump(tester, ticking: false);
      await tester.pump();

      expect(_drifting(tester), isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('stops when reduce motion turns on while it drifts', (
      tester,
    ) async {
      _useShader();
      await _pump(tester);
      await tester.pump();
      expect(_drifting(tester), isTrue);

      await _pump(tester, reduceMotion: true);

      expect(_drifting(tester), isFalse);
      expect(_painter(tester), isA<AirMeshPainter>());
    });
  });

  group('reduce motion', () {
    tearDown(() => AirShaderLoader.useLoaderForTesting(null));

    testWidgets('is the still mesh, with no ticker and no shader load', (
      tester,
    ) async {
      var loads = 0;
      AirShaderLoader.useLoaderForTesting(() async {
        loads++;
        return _program;
      });
      await _pump(tester, reduceMotion: true);
      await tester.pump(const Duration(seconds: 1));

      expect(_painter(tester), isA<AirMeshPainter>());
      expect(_drifting(tester), isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(loads, 0);
    });
  });

  group('a shader that does not load', () {
    tearDown(() => AirShaderLoader.useLoaderForTesting(null));

    for (final (name, loader)
        in <(String, Future<FragmentProgram?> Function())>[
          ('returns null', () async => null),
          ('throws', () async => throw Exception('no shader support')),
        ]) {
      testWidgets('keeps the still mesh when the loader $name', (tester) async {
        AirShaderLoader.useLoaderForTesting(loader);
        await _pump(tester);
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(_painter(tester), isA<AirMeshPainter>());
        expect(_drifting(tester), isFalse);
        _expectColor(
          await _pixel(tester, const Offset(80, 80)),
          AppColors.light.airPeach,
        );
      });
    }

    testWidgets('is tried again by the next air', (tester) async {
      var loads = 0;
      AirShaderLoader.useLoaderForTesting(() async {
        loads++;
        return null;
      });
      await _pump(tester);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      await _pump(tester);
      await tester.pump();

      expect(loads, 2);
    });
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

        expect(await _paintedColors(tester), {AppColors.light.air});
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
