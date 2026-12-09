import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/tokens/app_palette.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (name, theme, p, e) in [
    ('light', CompappTheme.light, AppPalette.light, AppColors.light),
    ('dark', CompappTheme.dark, AppPalette.dark, AppColors.dark),
  ]) {
    test('every ColorScheme slot equals its documented token ($name)', () {
      final s = theme.colorScheme;
      final expected = <String, (Color, Color)>{
        'surface': (s.surface, p.clay),
        'onSurface': (s.onSurface, p.ink),
        'onSurfaceVariant': (s.onSurfaceVariant, p.inkMuted),
        'outline': (s.outline, p.inkMuted),
        'outlineVariant': (s.outlineVariant, p.line),
        'surfaceContainerLowest': (s.surfaceContainerLowest, p.clay),
        'surfaceContainerLow': (s.surfaceContainerLow, p.clay),
        'surfaceContainer': (s.surfaceContainer, p.claySunken),
        'surfaceContainerHigh': (s.surfaceContainerHigh, p.claySunken),
        'surfaceContainerHighest': (s.surfaceContainerHighest, p.claySunken),
        'surfaceDim': (s.surfaceDim, p.claySunken),
        'surfaceBright': (s.surfaceBright, p.clay),
        'primary': (s.primary, p.iris),
        'onPrimary': (s.onPrimary, p.onIris),
        'primaryContainer': (s.primaryContainer, p.irisSoft),
        'onPrimaryContainer': (s.onPrimaryContainer, p.ink),
        'secondary': (s.secondary, e.mintInk),
        'onSecondary': (s.onSecondary, p.onIris),
        'secondaryContainer': (s.secondaryContainer, e.mintSoft),
        'onSecondaryContainer': (s.onSecondaryContainer, p.ink),
        'tertiary': (s.tertiary, e.emberInk),
        'onTertiary': (s.onTertiary, p.onIris),
        'tertiaryContainer': (s.tertiaryContainer, e.emberSoft),
        'onTertiaryContainer': (s.onTertiaryContainer, p.ink),
        'error': (s.error, p.danger),
        'onError': (s.onError, p.onIris),
        'errorContainer': (s.errorContainer, p.dangerSoft),
        'onErrorContainer': (s.onErrorContainer, p.ink),
        'inverseSurface': (s.inverseSurface, p.ink),
        'onInverseSurface': (s.onInverseSurface, e.air),
        'inversePrimary': (s.inversePrimary, p.irisSoft),
        'surfaceTint': (s.surfaceTint, Colors.transparent),
      };

      final wrong = [
        for (final MapEntry(key: slot, value: (actual, token))
            in expected.entries)
          if (actual != token) slot,
      ];
      expect(wrong, isEmpty);
    });
  }
}
