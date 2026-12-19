import 'package:material_ui/material_ui.dart';

/// Type scale. Unbounded (wide, rounded, loud) is only for numerals and short
/// titles, never for sentences; Figtree is for everything people read.
///
/// Numbers are always tabular, so every style carries
/// `FontFeature.tabularFigures()` and the digits of a timer or a counter do
/// not jump. Styles without tracking in the spec set `letterSpacing: 0` so
/// Material defaults do not leak in.
///
/// Both families are variable fonts. `fontWeight` drives their `wght` axis, so
/// no style sets a font variation: an explicit `FontVariation.weight` would
/// override `copyWith(fontWeight:)` and iOS Bold Text.
abstract final class AppTypography {
  static const String displayFamily = 'Unbounded';
  static const String bodyFamily = 'Figtree';
  static const String package = 'compapp_design';

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// One huge number per screen, such as the people at home or the minutes
  /// left. The only text that may be iris on Air (3.9:1, large text from
  /// 54 px).
  static const TextStyle numeral = TextStyle(
    fontFamily: displayFamily,
    package: package,
    fontWeight: FontWeight.w800,
    fontSize: 64,
    height: 1,
    letterSpacing: -3,
    fontFeatures: _tabular,
  );

  static const TextStyle display = TextStyle(
    fontFamily: displayFamily,
    package: package,
    fontWeight: FontWeight.w800,
    fontSize: 30,
    height: 36 / 30,
    letterSpacing: -1,
    fontFeatures: _tabular,
  );

  /// Not on the type specimen: a short screen heading, a step below
  /// [display].
  static const TextStyle headline = TextStyle(
    fontFamily: displayFamily,
    package: package,
    fontWeight: FontWeight.w800,
    fontSize: 28,
    height: 32 / 28,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  static const TextStyle title = TextStyle(
    fontFamily: displayFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w500,
    fontSize: 17,
    height: 24 / 17,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Not on the type specimen: running text of rows, dialogs and snackbars.
  static const TextStyle body = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w500,
    fontSize: 15,
    height: 22 / 15,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Names, button labels and other short text that leads a row.
  static const TextStyle label = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Not on the type specimen: short labels in tight places, such as room
  /// names and top bar actions.
  static const TextStyle labelSm = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// The smallest reading text: 12 px is the minimum anywhere, pebble
  /// initials aside.
  static const TextStyle caption = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w500,
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Initials of a pebble, at the board sizes. The line is as tall as the font
  /// size, except on pebbleMd: its 12 px line is the capital height, so the
  /// text line box (not every accent or descender) clears the 16 px badge
  /// squares of a 44 px pebble. All are Figtree: Unbounded is too wide for
  /// two initials at the board sizes. Two
  /// capitals up to "MW" fit the nominal pebble inside the ring at these sizes,
  /// except on the smallest, which has [pebbleXsPair].
  static const TextStyle pebbleXs = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 12,
    height: 1,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Two initials on the smallest pebble: 10 px, so "MW" fits inside the ring
  /// of a 28 px pebble. Below the 12 px minimum because initials are an
  /// identity mark, never read as text, and the name is in the semantics.
  static const TextStyle pebbleXsPair = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 10,
    height: 1,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  static const TextStyle pebbleSm = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 14,
    height: 1,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  static const TextStyle pebbleMd = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 15,
    height: 12 / 15,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  static const TextStyle pebbleLg = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 20,
    height: 1,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  static const TextStyle pebbleXl = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 28,
    height: 1,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Initials of a 48 px member orb (`font.orb-md`). As on [pebbleMd], the
  /// line (16 px) is shorter than the font, so the text line box clears the
  /// badge squares of a 48 px orb.
  static const TextStyle orbMd = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 18,
    height: 16 / 18,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Initials of the 88 px member orb of the Account header (`font.orb-lg`).
  static const TextStyle orbLg = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 34,
    height: 1,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Number in a count badge. The 18 px line is the smallest side of the
  /// badge, so a scaled line keeps its breathing room.
  static const TextStyle badgeCount = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    height: 18 / 12,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Label under a navigation icon. It has the values of [badgeLabel] and is
  /// kept apart because the two change for different reasons.
  static const TextStyle navLabel = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Text of a label badge.
  static const TextStyle badgeLabel = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Label in the middle of a progress ring. The line is as tall as the font
  /// size: the ring measures it and grows around it.
  static const TextStyle ringLabel = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 15,
    height: 1,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// A code the person reads out or types, such as the personal code of
  /// `CodeCard`: Unbounded 700 at 26 with 3 px of tracking, so the characters
  /// stand apart.
  static const TextStyle code = TextStyle(
    fontFamily: displayFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 26,
    height: 32 / 26,
    letterSpacing: 3,
    fontFeatures: _tabular,
  );

  /// The characters of the code input, one per cell. Figtree, not Unbounded:
  /// six Unbounded digits do not fit the cells of a 360 px phone at text
  /// scale 2.0.
  static const TextStyle codeInput = TextStyle(
    fontFamily: bodyFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 28,
    height: 32 / 28,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// The short line under the house loader, such as "Loading your home…":
  /// Unbounded 600 at 15.
  static const TextStyle loaderLabel = TextStyle(
    fontFamily: displayFamily,
    package: package,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    height: 22 / 15,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// The price of an option of the plan selector, such as "4,99 €": Unbounded
  /// 700 at 22.
  static const TextStyle planPrice = TextStyle(
    fontFamily: displayFamily,
    package: package,
    fontWeight: FontWeight.w700,
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// Every style by its JSON name, compared against the JSON by the parity
  /// test.
  static const Map<String, TextStyle> values = {
    'numeral': numeral,
    'display': display,
    'headline': headline,
    'title': title,
    'body-lg': bodyLg,
    'body': body,
    'label': label,
    'label-sm': labelSm,
    'pebble-xs': pebbleXs,
    'pebble-xs-pair': pebbleXsPair,
    'pebble-sm': pebbleSm,
    'pebble-md': pebbleMd,
    'pebble-lg': pebbleLg,
    'pebble-xl': pebbleXl,
    'orb-md': orbMd,
    'orb-lg': orbLg,
    'badge-count': badgeCount,
    'badge-label': badgeLabel,
    'nav-label': navLabel,
    'ring-label': ringLabel,
    'code': code,
    'code-input': codeInput,
    'caption': caption,
    'loader-label': loaderLabel,
    'plan-price': planPrice,
  };

  /// numeral to `displayLarge`, display to `displayMedium`, headline to
  /// `headlineSmall`, title to `titleLarge`, body-lg to `bodyLarge`, body to
  /// `bodyMedium`, caption to `bodySmall`, label to `labelLarge`, label-sm to
  /// `labelMedium`, and nav-label to `labelSmall`, whose Material size (11)
  /// is under the 12 px floor of reading text. The other slots keep
  /// Material's geometry in Figtree, the `ThemeData.fontFamily`.
  static const TextTheme textTheme = TextTheme(
    displayLarge: numeral,
    displayMedium: display,
    headlineSmall: headline,
    titleLarge: title,
    bodyLarge: bodyLg,
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: label,
    labelMedium: labelSm,
    labelSmall: navLabel,
  );
}
