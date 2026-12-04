import 'package:flutter/painting.dart';

/// Colour tokens that map to a Material `ColorScheme` slot.
///
/// Internal: `CompappTheme` turns it into a `ColorScheme`. Widgets read these
/// colours through `Theme.of(context).colorScheme`.
///
/// [dark] is the Glasshouse night set: air is night, clay is night-raise, ink
/// is on-night, ink-muted is on-night-muted and iris is iris-bright. The other
/// night values are provisional until the night review (Compapp-design#79).
class AppPalette {
  const new({
    required this.air,
    required this.clay,
    required this.claySunken,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.iris,
    required this.onIris,
    required this.irisSoft,
    required this.danger,
    required this.dangerSoft,
  });

  static const light = AppPalette(
    air: Color(0xFFF5F0FF),
    clay: Color(0xFFFFFFFF),
    claySunken: Color(0xFFEFE9FB),
    ink: Color(0xFF1B1235),
    inkMuted: Color(0xFF574B80),
    line: Color(0xFFE2DAF3),
    iris: Color(0xFF5B36F0),
    onIris: Color(0xFFFFFFFF),
    irisSoft: Color(0xFFE4DCFF),
    danger: Color(0xFFB81F47),
    dangerSoft: Color(0xFFFBDCE4),
  );

  static const dark = AppPalette(
    air: Color(0xFF0E0920),
    clay: Color(0xFF1A1236),
    claySunken: Color(0xFF140C2C),
    ink: Color(0xFFF4EFFF),
    inkMuted: Color(0xFFB8ACDC),
    line: Color(0xFF3A2F66),
    iris: Color(0xFFA692FF),
    onIris: Color(0xFF1B1235),
    irisSoft: Color(0xFF2E2170),
    danger: Color(0xFFFF8FAA),
    dangerSoft: Color(0xFF4D1428),
  );

  /// The ground under the Air mesh.
  final Color air;

  /// Opaque surface for what people read.
  final Color clay;
  final Color claySunken;
  final Color ink;
  final Color inkMuted;
  final Color line;

  /// The one action or the one thing that is yours.
  final Color iris;
  final Color onIris;
  final Color irisSoft;
  final Color danger;
  final Color dangerSoft;

  /// Every colour by its JSON name, compared against the JSON by the parity
  /// test.
  Map<String, Color> get values => {
    'air': air,
    'clay': clay,
    'clay-sunken': claySunken,
    'ink': ink,
    'ink-muted': inkMuted,
    'line': line,
    'iris': iris,
    'on-iris': onIris,
    'iris-soft': irisSoft,
    'danger': danger,
    'danger-soft': dangerSoft,
  };
}
