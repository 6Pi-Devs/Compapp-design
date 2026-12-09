import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The looks of a Glass surface shown in the fixed use cases: glass, and the
/// Clay it becomes with reduce transparency or with high contrast.
enum GlassLook {
  glass,
  reduceTransparency,
  highContrast;

  String get storyName => switch (this) {
    glass => 'glass',
    reduceTransparency => 'reduce-transparency',
    highContrast => 'high-contrast',
  };

  /// [child] under the accessibility setting of this look.
  Widget wrap(Widget child) => switch (this) {
    glass => child,
    reduceTransparency => AppAccessibilityScope(
      reduceTransparency: true,
      child: child,
    ),
    highContrast => AppAccessibilityScope(highContrast: true, child: child),
  };
}

/// One use case per shape and look, each over the four Air lights.
WidgetbookComponent buildAppGlass() {
  return WidgetbookComponent(
    name: 'AppGlass',
    useCases: [
      _playground(),
      for (final shape in AppGlassShape.values)
        for (final look in GlassLook.values)
          WidgetbookUseCase(
            name: '${shape.name}-${look.storyName}',
            builder: (context) => _glass(shape: shape, look: look),
          ),
    ],
  );
}

Widget _glass({required AppGlassShape shape, required GlassLook look}) {
  return barFrame(
    child: AirLightsBackdrop(
      child: look.wrap(
        AppGlass(
          shape: shape,
          child: switch (shape) {
            AppGlassShape.pill => const GlassLabel(),
            AppGlassShape.tile || AppGlassShape.sheet => const GlassCallout(),
          },
        ),
      ),
    ),
  );
}

/// A callout of a room, as on the Glasshouse: the room in ink-muted over who
/// is in it in ink.
class GlassCallout extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.sample(en: 'Kitchen', es: 'Cocina'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            context.sample(en: 'Ana is cooking', es: 'Ana está cocinando'),
            style: theme.textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}

/// One label on a pill of glass, as the presence switch or a nav bar shows.
class GlassLabel extends StatelessWidget {
  const new({this.en = "I'm home", this.es = 'Estoy en casa', super.key});

  final String en;
  final String es;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      child: Text(
        context.sample(en: en, es: es),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge,
      ),
    );
  }
}

/// Every prop of [AppGlass]: the shape, plus forced reduce transparency and
/// high contrast looks so the Clay fallback can be compared without the
/// accessibility addon. The child is a sample callout or label.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final shape = context.enumKnob(
        'shape',
        AppGlassShape.values,
        initial: AppGlassShape.tile,
      );
      final reduceTransparency = context.knobs.boolean(
        label: 'reduce transparency look',
        description: 'Forces the Clay fallback, as reduce transparency does',
      );
      final highContrast = context.knobs.boolean(
        label: 'high contrast look',
        description: 'Forces the Clay fallback, as high contrast does',
      );
      return _glass(
        shape: shape,
        look: reduceTransparency
            ? GlassLook.reduceTransparency
            : (highContrast ? GlassLook.highContrast : GlassLook.glass),
      );
    },
  );
}
