import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:material_ui/material_ui.dart';

/// Clay, the opaque material of anything people read or scan in a list:
/// clay (`colorScheme.surfaceContainerLowest`, night-raise at night) with a
/// hairline of line (`outlineVariant`) and the soft violet shadow of
/// [AppShadows.clay] (night black at night, [AppShadows.clayNight]).
///
/// Sunken Clay is a well inside it: clay-sunken
/// (`colorScheme.surfaceContainerHigh`), with no hairline and no shadow.
///
/// With high contrast both get a hairline of ink-muted (`colorScheme.outline`),
/// so the boundary keeps 3:1 against the page. Clay has no blur: its cost is
/// one shadow.
abstract final class ClayDecoration {
  static BoxDecoration of(
    BuildContext context, {
    required BorderRadiusGeometry borderRadius,
    bool sunken = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final edge = AccessibilityPreferences.highContrastOf(context)
        ? scheme.outline
        : (sunken ? null : scheme.outlineVariant);

    return BoxDecoration(
      color: sunken
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainerLowest,
      borderRadius: borderRadius,
      // Border.all draws the hairline: its default width is AppSizes.hairline.
      border: edge == null ? null : Border.all(color: edge),
      boxShadow: sunken
          ? null
          : AppShadows.clayFor(Theme.of(context).brightness),
    );
  }
}
