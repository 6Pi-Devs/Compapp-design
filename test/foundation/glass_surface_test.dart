import 'dart:io';

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host.dart';
import '../helpers/painted_color.dart';

const _glassKey = Key('glass');
const _height = 160.0;
const _inset = 40.0;
const _radius = BorderRadius.all(Radius.circular(AppRadius.tile));

/// A glass surface over a backdrop split in two at the middle: [left] and
/// [right].
Future<void> _pump(
  WidgetTester tester, {
  Color left = const Color(0xFF000000),
  Color right = const Color(0xFFFFFFFF),
  bool? reduceTransparency,
  bool? highContrast,
  ThemeData? theme,
}) {
  return tester.pumpWidget(
    AppAccessibilityScope(
      reduceTransparency: reduceTransparency,
      highContrast: highContrast,
      child: host(
        theme: theme,
        SizedBox(
          height: _height,
          child: Stack(
            children: [
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: ColoredBox(color: left)),
                    Expanded(child: ColoredBox(color: right)),
                  ],
                ),
              ),
              const Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(_inset),
                  child: GlassSurface(
                    key: _glassKey,
                    borderRadius: _radius,
                    child: SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<Color> _paintedAt(WidgetTester tester, Offset point) =>
    paintedColorAt(tester, hostBoundaryKey, point);

/// [color] through the saturation matrix of Glass, then under [tint].
Color _expectedGlass(Color color, Color tint) {
  final m = GlassSurface.saturation(AppMaterials.glassSaturation);
  double channel(int row) =>
      (m[row * 5] * color.r +
              m[row * 5 + 1] * color.g +
              m[row * 5 + 2] * color.b)
          .clamp(0, 1);
  final saturated = Color.from(
    alpha: 1,
    red: channel(0),
    green: channel(1),
    blue: channel(2),
  );
  return Color.alphaBlend(tint, saturated);
}

Matcher _closeToColor(Color expected) => isA<Color>().having(
  (color) => [
    (color.r - expected.r).abs(),
    (color.g - expected.g).abs(),
    (color.b - expected.b).abs(),
  ].every((delta) => delta <= 2 / 255),
  'within 2/255 of $expected',
  isTrue,
);

void main() {
  group('the filter', () {
    test('saturation 1 is the identity', () {
      expect(
        GlassSurface.saturation(1),
        [
          1, 0, 0, 0, 0, //
          0, 1, 0, 0, 0, //
          0, 0, 1, 0, 0, //
          0, 0, 0, 1, 0, //
        ].map((value) => closeTo(value, 1e-9)).toList(),
      );
    });

    test('saturation keeps greys grey: every row sums to one', () {
      final m = GlassSurface.saturation(AppMaterials.glassSaturation);
      for (var row = 0; row < 3; row++) {
        expect(
          m[row * 5] + m[row * 5 + 1] + m[row * 5 + 2],
          closeTo(1, 1e-9),
          reason: 'row $row',
        );
      }
    });

    test('saturation 1.7 is the CSS saturate(1.7) matrix', () {
      final m = GlassSurface.saturation(1.7);
      expect(m[0], closeTo(0.213 + 0.787 * 1.7, 1e-9));
      expect(m[6], closeTo(0.715 + 0.285 * 1.7, 1e-9));
      expect(m[12], closeTo(0.072 + 0.928 * 1.7, 1e-9));
    });

    testWidgets('is the one shared filter, blur sigma at most 22', (
      tester,
    ) async {
      await _pump(tester);

      final filter = tester.widget<BackdropFilter>(find.byType(BackdropFilter));
      expect(filter.filter, same(GlassSurface.filter));
      expect(AppMaterials.glassBlur, lessThanOrEqualTo(22));
    });
  });

  group('glass', () {
    testWidgets('blurs the backdrop: the edge between two fills is soft', (
      tester,
    ) async {
      await _pump(tester);
      final middle = hostWidth / 2;

      final justRight = await _paintedAt(tester, Offset(middle + 4, 80));
      final farRight = await _paintedAt(tester, Offset(middle + 100, 80));

      expect(farRight, _expectedGlass(Colors.white, AppColors.light.glass));
      expect(
        justRight.r,
        lessThan(0.9),
        reason: 'the black half bleeds into the white one under the glass',
      );
    });

    testWidgets('leaves the backdrop sharp outside the glass', (tester) async {
      await _pump(tester);

      expect(
        await _paintedAt(tester, const Offset(hostWidth / 2 + 4, 10)),
        const Color(0xFFFFFFFF),
      );
    });

    testWidgets('saturates the blurred backdrop, then tints it white', (
      tester,
    ) async {
      final lilac = AppColors.light.airLilac;
      await _pump(tester, left: lilac, right: lilac);

      expect(
        await _paintedAt(tester, const Offset(hostWidth / 2, 80)),
        _closeToColor(_expectedGlass(lilac, AppColors.light.glass)),
      );
    });

    testWidgets('is white at 10% at night', (tester) async {
      await _pump(
        tester,
        left: Colors.black,
        right: Colors.black,
        theme: CompappTheme.dark,
      );

      expect(
        await _paintedAt(tester, const Offset(hostWidth / 2, 80)),
        _closeToColor(Color.alphaBlend(AppColors.dark.glass, Colors.black)),
      );
    });

    testWidgets('keeps its shadow out of the glass', (tester) async {
      await _pump(tester, left: Colors.white);

      expect(
        await _paintedAt(
          tester,
          const Offset(hostWidth / 2, _height - _inset - 4),
        ),
        const Color(0xFFFFFFFF),
        reason: 'no violet under the glass near its bottom edge',
      );
    });

    testWidgets('lights its top edge and darkens its bottom edge', (
      tester,
    ) async {
      final lilac = AppColors.light.airLilac;
      await _pump(tester, left: lilac, right: lilac);
      final middle = _expectedGlass(lilac, AppColors.light.glass);

      final top = await _paintedAt(
        tester,
        const Offset(hostWidth / 2, _inset + 1),
      );
      final bottom = await _paintedAt(
        tester,
        const Offset(hostWidth / 2, _height - _inset - 2),
      );

      expect(top.computeLuminance(), greaterThan(middle.computeLuminance()));
      expect(bottom.computeLuminance(), lessThan(middle.computeLuminance()));
    });

    testWidgets('clips to its corners and paints no box decoration', (
      tester,
    ) async {
      await _pump(tester);

      final clip = tester.widget<ClipRRect>(
        find
            .descendant(
              of: find.byKey(_glassKey),
              matching: find.byType(ClipRRect),
            )
            .first,
      );
      expect(clip.borderRadius, _radius);
      expect(
        find.descendant(
          of: find.byKey(_glassKey),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
        reason: 'Glass paints itself; Clay is its fallback only',
      );
    });
  });

  group('falls back to Clay', () {
    for (final (name, reduceTransparency, highContrast) in [
      ('with reduce transparency', true, null),
      ('with high contrast', null, true),
      ('with high contrast even if transparency is kept', false, true),
    ]) {
      testWidgets(name, (tester) async {
        await _pump(
          tester,
          reduceTransparency: reduceTransparency,
          highContrast: highContrast,
        );

        expect(find.byType(BackdropFilter), findsNothing);
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byKey(_glassKey),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration;
        final context = tester.element(find.byKey(_glassKey));
        expect(decoration, ClayDecoration.of(context, borderRadius: _radius));
        expect(
          await _paintedAt(tester, const Offset(hostWidth / 4, 80)),
          CompappTheme.light.colorScheme.surfaceContainerLowest,
          reason: 'opaque: the black half does not show through',
        );
      });
    }

    testWidgets('not with reduce transparency off and no high contrast', (
      tester,
    ) async {
      await _pump(tester, reduceTransparency: false, highContrast: false);

      expect(find.byType(BackdropFilter), findsOneWidget);
    });
  });

  testWidgets('without a group reads the backdrop on its own', (tester) async {
    await _pump(tester);

    expect(
      tester
          .renderObject<RenderBackdropFilter>(find.byType(BackdropFilter))
          .backdropKey,
      isNull,
    );
  });

  test('is the only code that builds a BackdropFilter', () {
    final offenders = [
      ...Directory('lib/src')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => !file.path.endsWith('glass_surface.dart'))
          .where(
            (file) =>
                RegExp(r'BackdropFilter[(.]').hasMatch(file.readAsStringSync()),
          )
          .map((file) => file.path),
    ];

    expect(offenders, isEmpty);
  });
}
