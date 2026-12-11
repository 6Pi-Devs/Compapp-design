import 'dart:math' as math;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/air_lights.dart';
import 'package:compapp_design/src/tokens/app_palette.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// The "Text contrast, computed" table of the Glasshouse system page, computed
/// from the tokens: every text pair reaches 4.5:1 against the worst backdrop
/// it can sit on. Air is the ground and its four mesh lights; Glass is the
/// glass tint composited over each of them.
void main() {
  const minimum = 4.5;

  group('Clay boundary', _clayBoundary);

  group('dayparts', _dayparts);

  group('light', () {
    const p = AppPalette.light;
    const c = AppColors.light;
    final air = _air(p, c);
    final glass = _glass(p, c);

    final pairs = <String, (Color, List<Color>)>{
      'ink on Air': (p.ink, air),
      'ink-muted on Air': (p.inkMuted, air),
      'ink on Glass': (p.ink, glass),
      'ink-muted on Glass': (p.inkMuted, glass),
      'iris-deep on Glass (links)': (c.irisDeep, glass),
      'ember-ink on Glass': (c.emberInk, glass),
      'danger on Glass': (p.danger, glass),
      'ink-muted on clay': (p.inkMuted, [p.clay]),
      'ink-muted on clay-sunken': (p.inkMuted, [p.claySunken]),
      'white on iris': (p.onIris, [p.iris]),
      'on-iris-muted on iris': (c.onIrisMuted, [p.iris]),
      'white on iris-deep (liquid)': (p.onIris, [c.irisDeep]),
      'on-iris-muted on iris-deep (liquid)': (c.onIrisMuted, [c.irisDeep]),
      'ink on the liquid tint of a light': (p.ink, _tints(p, c)),
      'iris-deep on iris-soft': (c.irisDeep, [p.irisSoft]),
      'ember-ink on ember-soft': (c.emberInk, [c.emberSoft]),
      'ember-ink on the bubble edge': (c.emberInk, [_bubbleEdge]),
      'mint-ink on mint-soft': (c.mintInk, [c.mintSoft]),
      'ink on mint': (c.onLight, [c.mint]),
      'ink on ember': (c.onLight, [c.ember]),
      'ink on member lights': (c.onLight, c.lights),
      'ink on the code card': (p.ink, _codeCard(p, c)),
      'ink on the code plate': (p.ink, _codePlate(p, c)),
      'iris-deep on the code card (regenerate)': (c.irisDeep, _codeCard(p, c)),
    };

    for (final MapEntry(key: name, value: (text, backdrops)) in pairs.entries) {
      test('$name reaches 4.5:1', () {
        expect(_worst(text, backdrops), greaterThanOrEqualTo(minimum));
      });
    }

    test('ink on member lights is ink, as the page asks', () {
      expect(c.onLight, p.ink);
    });

    test('iris on Air reaches 3:1, for the display numeral only', () {
      final ratio = _worst(p.iris, air);

      expect(ratio, greaterThanOrEqualTo(3));
      expect(ratio, lessThan(minimum), reason: 'the page says 3.9:1');
    });

    test('glass is white at 52%', () {
      expect(c.glass.withValues(alpha: 1), const Color(0xFFFFFFFF));
      expect(c.glass.a, closeTo(0.52, 1 / 255));
    });
  });

  group('night', () {
    const p = AppPalette.dark;
    const c = AppColors.dark;
    final glass = _glass(p, c);

    final pairs = <String, (Color, List<Color>)>{
      'on-night on night glass': (p.ink, glass),
      'on-night-muted on night glass': (p.inkMuted, glass),
      'on-night on Air': (p.ink, _air(p, c)),
      'on-night-muted on Air': (p.inkMuted, _air(p, c)),
      'ink on iris-bright (night action)': (p.onIris, [p.iris]),
      'on-night on night-raise (clay)': (p.ink, [p.clay]),
      'on-night-muted on night-raise (clay)': (p.inkMuted, [p.clay]),
      'on-night-muted on clay-sunken': (p.inkMuted, [p.claySunken]),
      'ink on iris-deep (night liquid)': (p.onIris, [c.irisDeep]),
      'on-iris-muted on iris-bright and iris-deep': (
        c.onIrisMuted,
        [p.iris, c.irisDeep],
      ),
      'on-night on the liquid tint of a light': (p.ink, _tints(p, c)),
      'iris-deep on night glass (links)': (c.irisDeep, glass),
      'iris-deep on iris-soft (night)': (c.irisDeep, [p.irisSoft]),
      'iris-deep on clay-sunken (night)': (c.irisDeep, [p.claySunken]),
      'ember-ink on night glass': (c.emberInk, glass),
      'ember-ink on ember-soft (night)': (c.emberInk, [c.emberSoft]),
      'mint-ink on night glass': (c.mintInk, glass),
      'mint-ink on mint-soft (night)': (c.mintInk, [c.mintSoft]),
      'danger on night glass': (p.danger, glass),
      'danger on night-raise (clay)': (p.danger, [p.clay]),
      'danger on clay-sunken (night)': (p.danger, [p.claySunken]),
      'ink on mint (night)': (c.onLight, [c.mint]),
      'ink on ember (night)': (c.onLight, [c.ember]),
      'ink on member lights (night)': (c.onLight, c.lights),
      'on-night on the code card': (p.ink, _codeCard(p, c)),
      'on-night on the code plate': (p.ink, _codePlate(p, c)),
      'iris-deep on the code card (night regenerate)': (
        c.irisDeep,
        _codeCard(p, c),
      ),
    };

    for (final MapEntry(key: name, value: (text, backdrops)) in pairs.entries) {
      test('$name reaches 4.5:1', () {
        expect(_worst(text, backdrops), greaterThanOrEqualTo(minimum));
      });
    }

    test('the night set is the one of the page', () {
      expect(c.air, const Color(0xFF0E0920), reason: 'night');
      expect(p.clay, const Color(0xFF1A1236), reason: 'night-raise');
      expect(p.ink, const Color(0xFFF4EFFF), reason: 'on-night');
      expect(p.inkMuted, const Color(0xFFB8ACDC), reason: 'on-night-muted');
      expect(p.iris, const Color(0xFFA692FF), reason: 'iris-bright');
      expect(p.onIris, AppPalette.light.ink, reason: 'ink on iris-bright');
    });

    test('the reviewed night values are final', () {
      expect(c.airPeach, const Color(0xFF3A1C2A));
      expect(c.airLilac, const Color(0xFF2A1D5E));
      expect(c.airSky, const Color(0xFF13284A));
      expect(c.airButter, const Color(0xFF332810));
      expect(p.claySunken, const Color(0xFF140C2C));
      expect(p.line, const Color(0xFF3A2F66));
      expect(c.irisDeep, const Color(0xFFC9BDFF));
      expect(p.irisSoft, const Color(0xFF2E2170));
      expect(c.onIrisMuted, const Color(0xFF2E1F70));
      expect(c.emberInk, const Color(0xFFFFAB87));
      expect(c.emberSoft, const Color(0xFF4A1E10));
      expect(c.mintInk, const Color(0xFF7BE8C6));
      expect(c.mintSoft, const Color(0xFF0E3B2F));
      expect(c.foilSky, const Color(0xFF163552));
      expect(c.foilButter, const Color(0xFF3B2F0C));
      expect(c.foilPlate, const Color(0xB31A1236));
      expect(c.foilSheen, const Color(0x1FFFFFFF));
      expect(p.danger, const Color(0xFFFF8FAA));
      expect(p.dangerSoft, const Color(0xFF4D1428));
    });

    test('glass is white at 10%', () {
      expect(c.glass.withValues(alpha: 1), const Color(0xFFFFFFFF));
      expect(c.glass.a, closeTo(0.10, 1 / 255));
    });
  });
}

/// The hairline of Clay with high contrast (ink-muted, `colorScheme.outline`)
/// keeps 3:1 (WCAG 1.4.11) against the page around it, Air and its lights,
/// and against both fills of Clay, so a sunken well on Clay keeps its edge.
void _clayBoundary() {
  for (final (name, p, c) in [
    ('light', AppPalette.light, AppColors.light),
    ('night', AppPalette.dark, AppColors.dark),
  ]) {
    test('the high contrast Clay hairline keeps 3:1, $name', () {
      expect(
        _worst(p.inkMuted, [..._air(p, c), p.clay, p.claySunken]),
        greaterThanOrEqualTo(3),
      );
    });
  }
}

/// Ink and ink-muted keep 4.5:1 on Air tinted for every daypart, in both
/// themes: the ground and each light leaning towards the tint by
/// `decor.air-tint`, bare and under Glass. The lean is an sRGB lerp, which is
/// not linear in luminance, so each tinted light is checked, not the tints.
void _dayparts() {
  for (final (name, p, c) in [
    ('light', AppPalette.light, AppColors.light),
    ('night', AppPalette.dark, AppColors.dark),
  ]) {
    for (final daypart in AppDaypart.values) {
      final air = [c.air, ...AirLights.of(c, daypart).all];
      final glass = [
        for (final backdrop in air) Color.alphaBlend(c.glass, backdrop),
      ];
      for (final (text, ink) in [('ink', p.ink), ('ink-muted', p.inkMuted)]) {
        test('$text on ${daypart.name} Air and Glass reaches 4.5:1, $name', () {
          expect(_worst(ink, [...air, ...glass]), greaterThanOrEqualTo(4.5));
        });
      }
    }
  }
}

/// Edge of a waiting task bubble (the page's "bubble edge"). Not a token yet:
/// it arrives with the task bubbles.
const _bubbleEdge = Color(0xFFFFCDB3);

/// The gradient stops of the code card foil: iris-soft, foil-sky,
/// ember-soft, foil-butter and mint-soft.
List<Color> _foil(AppPalette p, AppColors c) => [
  p.irisSoft,
  c.foilSky,
  c.emberSoft,
  c.foilButter,
  c.mintSoft,
];

/// Every ground the title, the hint and the regenerate action of the code card
/// can sit on: [_samples] points between each pair of neighbouring foil stops,
/// as the gradient blends them, each bare and under the sheen band at
/// [_samples] strengths from clear to its heart. A blend between two stops can
/// be darker or lighter than both, so the stops alone are not enough.
List<Color> _codeCard(AppPalette p, AppColors c) {
  final foil = _foil(p, c);
  return [
    for (var stop = 0; stop < foil.length - 1; stop++)
      for (var i = 0; i <= _samples; i++)
        for (var j = 0; j <= _samples; j++)
          Color.alphaBlend(
            c.foilSheen.withValues(alpha: c.foilSheen.a * j / _samples),
            Color.lerp(foil[stop], foil[stop + 1], i / _samples)!,
          ),
  ];
}

/// How many steps [_codeCard] samples between two stops and between a clear
/// and a full sheen.
const _samples = 20;

/// The plate under the code, over every ground of [_codeCard].
List<Color> _codePlate(AppPalette p, AppColors c) => [
  for (final ground in _codeCard(p, c)) Color.alphaBlend(c.foilPlate, ground),
];

List<Color> _air(AppPalette p, AppColors c) => [
  c.air,
  c.airPeach,
  c.airLilac,
  c.airSky,
  c.airButter,
];

List<Color> _glass(AppPalette p, AppColors c) => [
  for (final backdrop in _air(p, c)) Color.alphaBlend(c.glass, backdrop),
];

double _worst(Color text, List<Color> backdrops) =>
    backdrops.map((backdrop) => _contrast(text, backdrop)).reduce(math.min);

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The liquid of someone else's item: each member light, and iris for an item
/// with no holder, at `decor.liquid-tint` over clay.
List<Color> _tints(AppPalette p, AppColors c) => [
  for (final light in [...c.lights, p.iris])
    Color.lerp(p.clay, light, AppDecor.liquidTint)!,
];
