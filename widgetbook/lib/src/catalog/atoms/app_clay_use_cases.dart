import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The looks of a Clay surface shown in the fixed use cases: raised or
/// sunken, each with and without high contrast.
enum _ClayLook {
  raised(isSunken: false, isHighContrast: false),
  sunken(isSunken: true, isHighContrast: false),
  raisedHighContrast(isSunken: false, isHighContrast: true),
  sunkenHighContrast(isSunken: true, isHighContrast: true);

  new({required this.isSunken, required this.isHighContrast});

  final bool isSunken;
  final bool isHighContrast;

  String get storyName => switch (this) {
    raised => 'raised',
    sunken => 'sunken',
    raisedHighContrast => 'raised-high-contrast',
    sunkenHighContrast => 'sunken-high-contrast',
  };
}

/// One use case per shape and look, each a detail of an account (a caption
/// in ink-muted over a value in ink) on the clay.
WidgetbookComponent buildAppClay() {
  return WidgetbookComponent(
    name: 'AppClay',
    useCases: [
      _playground(),
      for (final shape in AppClayShape.values)
        for (final look in _ClayLook.values)
          WidgetbookUseCase(
            name: '${shape.name}-${look.storyName}',
            builder: (context) => _clay(
              shape: shape,
              sunken: look.isSunken,
              highContrast: look.isHighContrast,
            ),
          ),
    ],
  );
}

Widget _clay({
  required AppClayShape shape,
  required bool sunken,
  required bool highContrast,
}) {
  final clay = AppClay(shape: shape, sunken: sunken, child: const _Detail());
  return barFrame(
    child: highContrast
        ? AppAccessibilityScope(highContrast: true, child: clay)
        : clay,
  );
}

/// A detail of an account, as in the Account details group.
class _Detail extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.sample(en: 'Email', es: 'Correo'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            context.sample(
              en: 'ana.ribas@example.com',
              es: 'ana.ribas@ejemplo.com',
            ),
            style: theme.textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}

/// Every prop of [AppClay]: the shape and sunken, plus a forced high contrast
/// look so the fallback can be compared without the accessibility addon. The
/// child is a sample detail.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final shape = context.enumKnob(
        'shape',
        AppClayShape.values,
        initial: AppClayShape.tile,
      );
      final sunken = context.knobs.boolean(label: 'sunken');
      final highContrast = context.knobs.boolean(
        label: 'high contrast look',
        description: 'Forces the fallback, as the high contrast setting does',
      );
      return _clay(shape: shape, sunken: sunken, highContrast: highContrast);
    },
  );
}
