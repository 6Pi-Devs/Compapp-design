import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The screens the air is shown on: the 390 x 844 phone of the artboards and
/// a portrait tablet.
enum _AirViewport {
  phone(Size(390, 844)),
  tablet(Size(768, 1024));

  new(this.size);

  final Size size;
}

/// One use case per viewport, with the mesh and with the high contrast
/// fallback. The air is laid out at the real size of the screen and scaled
/// down to the width of a golden scenario, so the pools keep their real
/// proportions.
WidgetbookComponent buildAppAirBackground() {
  return WidgetbookComponent(
    name: 'AppAirBackground',
    useCases: [
      _playground(),
      for (final viewport in _AirViewport.values) ...[
        WidgetbookUseCase(
          name: '${viewport.name}-mesh',
          builder: (context) =>
              _screen(viewport, child: const AppAirBackground()),
        ),
        WidgetbookUseCase(
          name: '${viewport.name}-high-contrast',
          builder: (context) => _screen(
            viewport,
            child: const AppAccessibilityScope(
              highContrast: true,
              child: AppAirBackground(),
            ),
          ),
        ),
      ],
    ],
  );
}

/// [child] laid out at the size of [viewport], scaled to [barStoryWidth].
Widget _screen(_AirViewport viewport, {required Widget child}) {
  final size = viewport.size;
  return useCaseFrame(
    child: SizedBox(
      width: barStoryWidth,
      height: barStoryWidth * size.height / size.width,
      child: FittedBox(
        child: SizedBox.fromSize(size: size, child: child),
      ),
    ),
  );
}

/// A page of ink and ink-muted text on the air, the only texts that may sit
/// on it directly.
class _SamplePage extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.sample(en: 'Good evening', es: 'Buenas tardes'),
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.sample(
              en: 'Three people home',
              es: 'Tres personas en casa',
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The only prop of [AppAirBackground] (the child) as a toggle, plus the
/// viewport and a forced high contrast look, so the fallback can be compared
/// with the mesh without the accessibility addon.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final viewport = context.enumKnob('viewport', _AirViewport.values);
      final child = context.knobs.boolean(
        label: 'child',
        initialValue: true,
        description: 'A sample page of ink and ink-muted text on the air',
      );
      final highContrast = context.knobs.boolean(
        label: 'high contrast look',
        description: 'Forces the fallback, as the high contrast setting does',
      );

      final air = AppAirBackground(child: child ? const _SamplePage() : null);
      return _screen(
        viewport,
        child: highContrast
            ? AppAccessibilityScope(highContrast: true, child: air)
            : air,
      );
    },
  );
}
