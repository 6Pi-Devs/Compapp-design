import 'dart:convert';
import 'dart:io';

import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

    expect(AppRadius.values.keys.toSet(), names(radius));
    for (final name in names(radius).difference({'pebble'})) {
      expect(
        AppRadius.values[name],
        _px(valueOf(radius, name)),
        reason: 'radius.$name',
      );
    }
    expect(AppRadius.values['pebble'], valueOf(radius, 'pebble'));
    expect(AppRadius.pebble(40), BorderRadius.circular(12));
  });

  test('elevation matches AppShadows and AppSizes.hairline', () {
    final elevation = section('elevation');
    final flat = valueOf(elevation, 'flat')! as Json;
    final value = valueOf(elevation, 'sheet')! as Json;
    final opacity = extensionsOf(elevation, 'sheet')['opacity']! as num;

    expect(names(elevation), {'flat', 'sheet'});
    expect(AppShadows.values.keys.toSet(), {'sheet'});
    expect(AppSizes.values['elevation.flat.width'], _px(flat['width']));
    expect(flat['color'], '{color.line}');

    final shadow = AppShadows.sheet.single;
    expect(AppShadows.sheet, hasLength(1));
    expect(shadow.offset, Offset(_px(value['offsetX']), _px(value['offsetY'])));
    expect(shadow.blurRadius, _px(value['blur']));
    expect(shadow.spreadRadius, _px(value['spread']));
    expect(shadow.color.withValues(alpha: 1), _hex(value['color']! as String));
    expect(shadow.color.a, closeTo(opacity, 1 / 255));
    expect(value['color'], valueOf(section('color'), 'ink'));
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
        AppMotion.floatDistance,
        _px(extensionsOf(motion, 'float')['distance']),
      );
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
