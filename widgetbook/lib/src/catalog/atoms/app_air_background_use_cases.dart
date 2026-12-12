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

/// The looks of a fixed use case: the untinted mesh, one per daypart, and
/// the high contrast fallback. The names are the manifest states.
enum _AirLook {
  mesh(null),
  morning(AppDaypart.morning),
  day(AppDaypart.day),
  evening(AppDaypart.evening),
  night(AppDaypart.night),
  highContrast(null, plain: true);

  new(this.daypart, {this.plain = false});

  final AppDaypart? daypart;

  /// The high contrast fallback: the plain air colour.
  final bool plain;

  String get state => plain ? 'high-contrast' : name;
}

/// One use case per viewport and look. They render under reduce motion, so
/// the air is the still mesh and every golden scenario holds the same
/// pixels; the playground drifts. The air is laid out at the real size of the
/// screen and scaled down to the width of a golden scenario, so the pools
/// keep their real proportions.
WidgetbookComponent buildAppAirBackground() {
  return WidgetbookComponent(
    name: 'AppAirBackground',
    useCases: [
      _playground(),
      for (final viewport in _AirViewport.values)
        for (final look in _AirLook.values)
          WidgetbookUseCase(
            name: '${viewport.name}-${look.state}',
            builder: (context) => _screen(
              viewport,
              child: AppAccessibilityScope(
                reduceMotion: true,
                highContrast: look.plain ? true : null,
                child: AppAirBackground(daypart: look.daypart),
              ),
            ),
          ),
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

/// The props of [AppAirBackground] (the daypart and the child as a toggle),
/// plus the viewport and a forced high contrast look, so the fallback can be
/// compared with the mesh without the accessibility addon. It drifts unless
/// the accessibility addon reduces motion.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final viewport = context.enumKnob('viewport', _AirViewport.values);
      final daypart = context.enumKnobOrNull(
        'daypart',
        AppDaypart.values,
        description: 'The tint of the part of the day; none is untinted',
      );
      final child = context.knobs.boolean(
        label: 'child',
        initialValue: true,
        description: 'A sample page of ink and ink-muted text on the air',
      );
      final highContrast = context.knobs.boolean(
        label: 'high contrast look',
        description: 'Forces the fallback, as the high contrast setting does',
      );

      final air = AppAirBackground(
        daypart: daypart,
        child: child ? const _SamplePage() : null,
      );
      return _screen(
        viewport,
        child: highContrast
            ? AppAccessibilityScope(highContrast: true, child: air)
            : air,
      );
    },
  );
}
