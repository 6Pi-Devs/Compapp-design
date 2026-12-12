import 'dart:convert';
import 'dart:io';

import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_materials.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_opacity.dart';
import 'package:compapp_design/src/tokens/app_palette.dart';
import 'package:compapp_design/src/tokens/app_progress.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_state_layers.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:compapp_design/src/tokens/reduced_motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

typedef Json = Map<String, dynamic>;

/// Compares every JSON token with the `values` map of its Dart class, in both
/// directions: a token on one side only fails the test.
void main() {
  final tokens =
      jsonDecode(File('tokens/compapp.tokens.json').readAsStringSync()) as Json;

  Json section(String name) => tokens[name] as Json;
  Json child(Json node, String name) => node[name] as Json;
  Object? valueOf(Json node, String name) => child(node, name)[r'$value'];
  Json extensionsOf(Json node, String name) =>
      child(node, name)[r'$extensions'] as Json;
  Json? extensionsOfOrNull(Json node, String name) =>
      child(node, name)[r'$extensions'] as Json?;
  bool hasNight(Json node, String name) =>
      (extensionsOfOrNull(node, name)?['mode'] as Json?)?['dark'] != null;
  Set<String> names(Json node) =>
      node.keys.where((key) => !key.startsWith(r'$')).toSet();

  test('the file only holds the groups the Dart tokens know', () {
    expect(tokens.keys, [
      'color',
      'light',
      'font',
      'space',
      'radius',
      'elevation',
      'motion',
      'spring',
      'target',
      'size',
      'state-layer',
      'progress',
      'decor',
      'opacity',
      'material',
    ]);
  });

  group('color', () {
    final colors = section('color');

    for (final (mode, palette, extras) in [
      ('light', AppPalette.light, AppColors.light),
      ('dark', AppPalette.dark, AppColors.dark),
    ]) {
      test('$mode values match AppPalette and AppColors', () {
        final dart = {...palette.values, ...extras.values};

        expect(dart.keys.toSet(), names(colors));
        for (final name in names(colors)) {
          final hex = mode == 'light'
              ? valueOf(colors, name)
              : (extensionsOf(colors, name)['mode'] as Json)['dark'];
          expect(dart[name], _hex(hex! as String), reason: 'color.$name');
        }
      });
    }

    test('member lights match in name, order and value, in both themes', () {
      final lights = section('light');

      expect(AppColors.lightNames, names(lights).toList());
      for (final colors in [AppColors.light, AppColors.dark]) {
        expect(colors.lights, hasLength(AppColors.lightNames.length));
        for (final (i, name) in AppColors.lightNames.indexed) {
          expect(
            colors.lights[i],
            _hex(valueOf(lights, name)! as String),
            reason: 'light.$name',
          );
        }
      }
    });
  });

  test('typography matches AppTypography', () {
    final font = section('font');
    final tabular = (font[r'$extensions'] as Json)['tabularFigures'] as bool;

    expect(AppTypography.values.keys.toSet(), names(font));
    for (final name in names(font)) {
      final value = valueOf(font, name)! as Json;
      final style = AppTypography.values[name]!;
      final size = _px(value['fontSize']);
      final reason = 'font.$name';

      expect(
        style.fontFamily,
        'packages/compapp_design/${value['fontFamily']}',
        reason: reason,
      );
      expect(style.fontWeight?.value, value['fontWeight'], reason: reason);
      expect(style.fontSize, size, reason: reason);
      expect(
        style.height! * size,
        closeTo(_px(value['lineHeight']), 1e-9),
        reason: reason,
      );
      expect(
        style.letterSpacing,
        value.containsKey('letterSpacing') ? _px(value['letterSpacing']) : 0,
        reason: reason,
      );
      expect(style.fontVariations ?? const [], isEmpty, reason: reason);
      expect(
        style.fontFeatures?.contains(const FontFeature.tabularFigures()) ??
            false,
        tabular,
        reason: reason,
      );
    }
  });

  test('spacing matches AppSpacing', () {
    final space = section('space');

    expect(AppSpacing.values.keys.toSet(), names(space));
    for (final name in names(space)) {
      expect(
        AppSpacing.values[name],
        _px(valueOf(space, name)),
        reason: 'space.$name',
      );
    }
  });

  test('radius matches AppRadius', () {
    final radius = section('radius');
    const fractions = {'orb', 'pebble'};

    expect(AppRadius.values.keys.toSet(), names(radius));
    for (final name in names(radius).difference(fractions)) {
      expect(
        AppRadius.values[name],
        _px(valueOf(radius, name)),
        reason: 'radius.$name',
      );
    }
    for (final name in fractions) {
      expect(AppRadius.values[name], valueOf(radius, name), reason: name);
    }
    expect(AppRadius.pebble(40), BorderRadius.circular(12));
    expect(AppRadius.orb(40), BorderRadius.circular(20));
  });

  group('elevation', () {
    final elevation = section('elevation');
    final colors = section('color');

    /// The layers of a shadow token, a single shadow read as a list of one,
    /// each with its opacity and colour token from `$extensions`.
    ///
    /// With [night] the colour and opacity of each layer are the ones of
    /// `$extensions.mode.dark`, and the colour token is none.
    List<(Json, num, Object?)> layersOf(String name, {bool night = false}) {
      final value = valueOf(elevation, name);
      final extensions = extensionsOf(elevation, name);
      final layers = value is List ? value.cast<Json>() : [value! as Json];
      final opacities = value is List
          ? extensions['opacity']! as List
          : [extensions['opacity']];
      final tokens = value is List
          ? extensions['colorToken']! as List
          : [extensions['colorToken']];
      expect(opacities, hasLength(layers.length), reason: name);
      expect(tokens, hasLength(layers.length), reason: name);
      if (!night) {
        return [
          for (final (i, layer) in layers.indexed)
            (layer, opacities[i] as num, tokens[i]),
        ];
      }
      final dark = (extensions['mode']! as Json)['dark']! as Json;
      final colors = dark['color']! as List;
      final nightOpacities = dark['opacity']! as List;
      expect(colors, hasLength(layers.length), reason: '$name night');
      expect(nightOpacities, hasLength(layers.length), reason: '$name night');
      return [
        for (final (i, layer) in layers.indexed)
          ({...layer, 'color': colors[i]}, nightOpacities[i] as num, null),
      ];
    }

    void expectLayer(BoxShadow shadow, Json layer, num opacity, String reason) {
      expect(
        shadow.offset,
        Offset(_px(layer['offsetX']), _px(layer['offsetY'])),
        reason: reason,
      );
      expect(shadow.blurRadius, _px(layer['blur']), reason: reason);
      expect(shadow.spreadRadius, _px(layer['spread']), reason: reason);
      expect(shadow.color.a, closeTo(opacity, 1 / 255), reason: reason);
      if (layer['color'] != '{light.*}') {
        expect(
          shadow.color.withValues(alpha: 1),
          _hex(layer['color']! as String),
          reason: reason,
        );
      }
    }

    test('the group holds the borders and the shadows', () {
      expect(names(elevation), {
        'flat',
        'sheet',
        'clay',
        'glass',
        'glass-border',
        'light',
        'light-fill',
        'nav-active',
      });
    });

    test('flat matches AppSizes.hairline', () {
      final flat = valueOf(elevation, 'flat')! as Json;

      expect(AppSizes.values['elevation.flat.width'], _px(flat['width']));
      expect(flat['color'], '{color.line}');
    });

    test('glass-border matches AppShadows.glassBorder', () {
      final border = valueOf(elevation, 'glass-border')! as Json;
      final opacity =
          extensionsOf(elevation, 'glass-border')['opacity']! as num;
      const side = AppShadows.glassBorder;

      expect(side.width, _px(border['width']));
      expect(side.style, BorderStyle.solid);
      expect(border['style'], 'solid');
      expect(side.color.withValues(alpha: 1), _hex(border['color']! as String));
      expect(side.color.a, closeTo(opacity, 1 / 255));
    });

    test('glass-border at night matches AppShadows.glassBorderNight', () {
      final night =
          (extensionsOf(elevation, 'glass-border')['mode']! as Json)['dark']!
              as Json;
      const side = AppShadows.glassBorderNight;

      expect(side.width, AppShadows.glassBorder.width);
      expect(side.color.withValues(alpha: 1), _hex(night['color']! as String));
      expect(side.color.a, closeTo(night['opacity']! as num, 1 / 255));
      expect(AppShadows.glassBorderFor(Brightness.dark), side);
      expect(
        AppShadows.glassBorderFor(Brightness.light),
        AppShadows.glassBorder,
      );
    });

    for (final night in [false, true]) {
      final shadowsOf = night ? AppShadows.nightValues : AppShadows.values;

      test('shadows with a fixed colour match AppShadows, night: $night', () {
        final json = <String, List<(Json, num, Object?)>>{};
        for (final name in names(
          elevation,
        ).difference({'flat', 'glass-border', 'light', 'light-fill'})) {
          if (night && !hasNight(elevation, name)) continue;
          final layers = layersOf(name, night: night);
          json[name] = [
            for (final layer in layers)
              if (layer.$1['inset'] != true) layer,
          ];
          final inset = [
            for (final layer in layers)
              if (layer.$1['inset'] == true) layer,
          ];
          if (inset.isNotEmpty) json['$name.inset'] = inset;
        }

        expect(shadowsOf.keys.toSet(), json.keys.toSet());
        for (final MapEntry(:key, value: layers) in json.entries) {
          final shadows = shadowsOf[key]!;
          expect(shadows, hasLength(layers.length), reason: key);
          for (final (i, (layer, opacity, token)) in layers.indexed) {
            expectLayer(shadows[i], layer, opacity, '$key[$i]');
            if (token != null) {
              expect(
                layer['color'],
                valueOf(colors, (token as String).substring('color.'.length)),
                reason: '$key[$i] colour token',
              );
            }
          }
        }
      });
    }

    test('the night set is chosen by brightness', () {
      expect(AppShadows.sheetFor(Brightness.dark), AppShadows.sheetNight);
      expect(AppShadows.clayFor(Brightness.dark), AppShadows.clayNight);
      expect(AppShadows.glassFor(Brightness.dark), AppShadows.glassNight);
      expect(
        AppShadows.glassInsetFor(Brightness.dark),
        AppShadows.glassInsetNight,
      );
      expect(AppShadows.sheetFor(Brightness.light), AppShadows.sheet);
      expect(AppShadows.clayFor(Brightness.light), AppShadows.clay);
      expect(AppShadows.glassFor(Brightness.light), AppShadows.glass);
      expect(AppShadows.glassInsetFor(Brightness.light), AppShadows.glassInset);
    });
    test('light matches AppShadows.light for every member light', () {
      final layers = layersOf('light');
      final lights = section('light');

      expect(layers.first.$1['color'], '{light.*}');
      expect(layers.first.$3, 'light.*');
      expect([
        for (final layer in layers) layer.$1['inset'],
      ], everyElement(isNull));
      for (final name in names(lights)) {
        final color = _hex(valueOf(lights, name)! as String);
        final shadows = AppShadows.light(color);

        expect(shadows, hasLength(layers.length));
        for (final (i, (layer, opacity, _)) in layers.indexed) {
          expectLayer(shadows[i], layer, opacity, 'light.$name[$i]');
        }
        expect(shadows.first.color.withValues(alpha: 1), color);
      }
      expect(AppShadows.lightGlowOpacity, layers.first.$2);
    });

    test('light at night matches AppShadows.lightNight for every light', () {
      final layers = layersOf('light', night: true);
      final lights = section('light');

      expect(layers.first.$1['color'], '{light.*}');
      expect(layers.last.$1['color'], '#FFFFFF');
      for (final name in names(lights)) {
        final color = _hex(valueOf(lights, name)! as String);
        final shadows = AppShadows.lightNight(color);

        expect(shadows, hasLength(layers.length));
        for (final (i, (layer, opacity, _)) in layers.indexed) {
          expectLayer(shadows[i], layer, opacity, 'light night.$name[$i]');
        }
      }
      expect(AppShadows.lightRingNight.a, closeTo(layers.last.$2, 1 / 255));
      expect(
        AppShadows.lightFor(const Color(0xFF5B36F0), Brightness.dark),
        isNot(AppShadows.lightFor(const Color(0xFF5B36F0), Brightness.light)),
      );
      expect(
        AppShadows.lightRingFor(Brightness.light),
        AppShadows.lightHighlight,
      );
      expect(
        AppShadows.lightRingFor(Brightness.dark),
        AppShadows.lightRingNight,
      );
    });

    test('light-fill matches AppShadows.lightFill for every member light', () {
      final stops = valueOf(elevation, 'light-fill')! as List;
      final extensions = extensionsOf(elevation, 'light-fill');
      final center = extensions['center']! as Json;
      final lights = section('light');

      expect(extensions['shape'], 'circle');
      expect(extensions['size'], 'farthest-corner');
      expect(
        AppShadows.lightHighlightAt,
        Offset(
          (center['x']! as num).toDouble(),
          (center['y']! as num).toDouble(),
        ),
      );
      for (final name in names(lights)) {
        final color = _hex(valueOf(lights, name)! as String);
        final fill = AppShadows.lightFill(color);

        expect(fill.colors, hasLength(stops.length), reason: name);
        expect(fill.stops, [
          for (final stop in stops) ((stop as Json)['position']! as num),
        ], reason: name);
        for (final (i, stop) in stops.indexed) {
          final hex = (stop as Json)['color']! as String;
          expect(
            fill.colors[i],
            hex == '{light.*}' ? color : _hex(hex),
            reason: 'light-fill.$name[$i]',
          );
        }
        expect(fill.center, const Alignment(-0.36, -0.48), reason: name);
        expect(fill.radius, closeTo(1.005, 0.001), reason: 'farthest corner');
      }
      expect(AppShadows.lightCore, (stops[1] as Json)['position']);
    });
  });

  group('motion', () {
    final motion = section('motion');
    const curves = {
      'easeOut': Curves.easeOut,
      'easeInOut': Curves.easeInOut,
      'easeOutCubic': Curves.easeOutCubic,
      'easeInCubic': Curves.easeInCubic,
      'ease': Curves.ease,
      'decelerate': Curves.decelerate,
      'linear': Curves.linear,
    };

    test('durations, curves and reduced equivalents match AppMotion', () {
      expect(AppMotion.values.keys.toSet(), names(motion));
      expect(AppMotion.curves.keys.toSet(), names(motion));
      expect(AppMotion.reduced.keys.toSet(), names(motion));
      for (final name in names(motion)) {
        final extensions = extensionsOf(motion, name);
        expect(
          AppMotion.values[name],
          _ms(valueOf(motion, name)),
          reason: 'motion.$name',
        );
        expect(
          _curveKey(AppMotion.curves[name]!),
          _curveKey(_curve(extensions['curve']! as String, curves)),
          reason: 'motion.$name curve',
        );
        expect(
          AppMotion.reduced[name],
          _reduced(extensions['reduced']),
          reason: 'motion.$name reduced',
        );
      }
    });

    test('loops repeat, and ranges and amplitudes match AppMotion', () {
      const loops = {
        'in-use',
        'spin',
        'liquid-wave',
        'wiggle',
        'float',
        'air-drift',
        'sheen',
        'loading-dash',
        'loading-scan',
        'shimmer',
      };
      for (final name in names(motion)) {
        expect(
          extensionsOf(motion, name)['repeat'] ?? false,
          loops.contains(name),
          reason: 'motion.$name repeat',
        );
      }
      expect(extensionsOf(motion, 'loading-scan')['alternate'], isTrue);
      expect(
        AppMotion.liquidWaveMax,
        _ms(extensionsOf(motion, 'liquid-wave')['max']),
      );
      expect(AppMotion.floatMax, _ms(extensionsOf(motion, 'float')['max']));
      expect(
        AppMotion.airDriftMax,
        _ms(extensionsOf(motion, 'air-drift')['max']),
      );
      expect(
        AppMotion.airDriftFrame,
        _ms(extensionsOf(motion, 'air-drift')['frame']),
      );
      expect(
        AppMotion.floatDistance,
        _px(extensionsOf(motion, 'float')['distance']),
      );
      expect(AppMotion.sheenSweep, extensionsOf(motion, 'sheen')['sweep']);
      final wiggle = extensionsOf(motion, 'wiggle');
      expect(AppMotion.wiggleEvery, _ms(wiggle['every']));
      expect(AppMotion.wiggleTimes, wiggle['times']);
      expect(
        AppMotion.wiggleAngle,
        double.parse((wiggle['angle']! as String).replaceAll('deg', '')),
      );
    });
  });

  test('springs match AppMotion.springs', () {
    final springs = section('spring');

    expect(AppMotion.springs.keys.toSet(), names(springs));
    for (final name in names(springs)) {
      final value = valueOf(springs, name)! as Json;
      final spring = AppMotion.springs[name]!;
      final ratio = (value['dampingRatio'] as num).toDouble();
      final stiffness = (value['stiffness'] as num).toDouble();
      final mass = (value['mass'] as num).toDouble();
      expect(spring.mass, mass, reason: 'spring.$name mass');
      expect(spring.stiffness, stiffness, reason: 'spring.$name stiffness');
      expect(spring.dampingRatio, ratio, reason: 'spring.$name ratio');
      expect(
        spring.damping,
        closeTo(
          SpringDescription.withDampingRatio(
            mass: mass,
            stiffness: stiffness,
            ratio: ratio,
          ).damping,
          1e-9,
        ),
        reason: 'spring.$name damping',
      );
      expect(
        spring.reduced,
        _reduced(extensionsOf(springs, name)['reduced']),
        reason: 'spring.$name reduced',
      );
    }
    final press = extensionsOf(springs, 'press');
    expect(AppMotion.pressScale, press['scale']);
    expect(AppMotion.pressReducedOpacity, press['reduced-opacity']);
    expect(AppMotion.popFromScale, extensionsOf(springs, 'pop')['from-scale']);
  });

  test('a fade of reducedFade is the common reduced equivalent', () {
    expect(
      AppMotion.presenceReduced,
      const ReducedMotion.fade(AppMotion.reducedFade),
    );
    expect(AppMotion.reducedFade, const Duration(milliseconds: 150));
  });

  test('target and sizes match AppSizes', () {
    final target = section('target');
    final sizes = Map.of(AppSizes.values);

    expect(names(target), {'min'});
    expect(sizes.remove('target.min'), _px(valueOf(target, 'min')));
    expect(
      sizes.remove('target.min.drawn'),
      _px(extensionsOf(target, 'min')['drawn']),
    );
    expect(sizes.remove('elevation.flat.width'), isNotNull);

    final size = section('size');
    final sized = {
      for (final key in sizes.keys.toList())
        if (key.startsWith('size.')) key.substring(5): sizes.remove(key),
    };
    expect(sized.keys.toSet(), names(size));
    for (final name in names(size)) {
      expect(sized[name], _px(valueOf(size, name)), reason: 'size.$name');
    }
    expect(sizes, isEmpty, reason: 'AppSizes values without a JSON token');
  });

  test('state layers match AppStateLayers', () {
    final layers = section('state-layer');

    expect(AppStateLayers.values.keys.toSet(), names(layers));
    for (final name in names(layers)) {
      expect(
        AppStateLayers.values[name],
        valueOf(layers, name),
        reason: 'state-layer.$name',
      );
    }
  });

  test('decor matches AppDecor', () {
    final decor = section('decor');

    expect(AppDecor.values.keys.toSet(), names(decor));
    for (final name in names(decor)) {
      expect(
        AppDecor.values[name],
        valueOf(decor, name),
        reason: 'decor.$name',
      );
    }
  });

  test('material matches AppMaterials', () {
    final material = section('material');

    expect(AppMaterials.values.keys.toSet(), names(material));
    expect(
      AppMaterials.values['glass-blur'],
      _px(valueOf(material, 'glass-blur')),
    );
    expect(
      AppMaterials.values['glass-saturation'],
      valueOf(material, 'glass-saturation'),
    );
    expect(
      AppMaterials.values['glass-lens-band'],
      _px(valueOf(material, 'glass-lens-band')),
    );
    expect(
      AppMaterials.values['glass-lens-strength'],
      _px(valueOf(material, 'glass-lens-strength')),
    );
  });

  test('opacity matches AppOpacity', () {
    final opacity = section('opacity');

    expect(AppOpacity.values.keys.toSet(), names(opacity));
    for (final name in names(opacity)) {
      expect(
        AppOpacity.values[name],
        valueOf(opacity, name),
        reason: 'opacity.$name',
      );
    }
  });

  test('progress matches AppProgress', () {
    final progress = section('progress');

    expect(AppProgress.values.keys.toSet(), names(progress));
    for (final name in names(progress)) {
      expect(
        AppProgress.values[name],
        valueOf(progress, name),
        reason: 'progress.$name',
      );
    }

    final aged = {
      for (final name in names(progress))
        if (extensionsOfOrNull(progress, name)?['maxAgeDays'] != null)
          name: extensionsOfOrNull(progress, name)!['maxAgeDays'],
    };
    expect(AppProgress.freshnessMaxAgeDays, aged);
  });
}

/// `#RRGGBB`, or `#RRGGBBAA` for a colour with an alpha (`color.glass`).
Color _hex(String hex) {
  final rgb = int.parse(hex.substring(1, 7), radix: 16);
  final alpha = hex.length == 9 ? int.parse(hex.substring(7), radix: 16) : 255;
  return Color(alpha << 24 | rgb);
}

double _px(Object? value) =>
    double.parse((value! as String).replaceAll('px', ''));

ReducedMotion _reduced(Object? value) =>
    value == 'none' ? ReducedMotion.none : ReducedMotion.fade(_ms(value));

/// A `Cubic` compares by its control points, other curves by identity.
Object _curveKey(Curve curve) =>
    curve is Cubic ? (curve.a, curve.b, curve.c, curve.d) : curve;

/// A curve by its JSON name, or a `cubic-bezier(a, b, c, d)`.
Curve _curve(String value, Map<String, Curve> named) {
  final bezier = RegExp(r'^cubic-bezier\((.*)\)$').firstMatch(value);
  if (bezier == null) return named[value]!;
  final [a, b, c, d] = bezier
      .group(1)!
      .split(',')
      .map((part) => double.parse(part.trim()))
      .toList();
  return Cubic(a, b, c, d);
}

Duration _ms(Object? value) =>
    Duration(milliseconds: int.parse((value! as String).replaceAll('ms', '')));
