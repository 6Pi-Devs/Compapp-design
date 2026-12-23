import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// A block between two others of a page, shown and hidden, at rest. The
/// playground opens and closes it.
WidgetbookComponent buildAppReveal() {
  return WidgetbookComponent(
    name: 'AppReveal',
    useCases: [
      _playground(),
      for (final shown in [true, false])
        WidgetbookUseCase(
          name: shown ? 'block-shown' : 'block-hidden',
          builder: (context) => barFrame(child: _Page(shown: shown)),
        ),
    ],
  );
}

class _Page extends StatelessWidget {
  const new({required this.shown, this.animateFirstBuild = false, super.key});

  final bool shown;
  final bool animateFirstBuild;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Block(context.sample(en: 'Repeats', es: 'Se repite')),
        AppReveal(
          animateFirstBuild: animateFirstBuild,
          child: shown
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: _Block(
                    context.sample(en: 'Every week', es: 'Cada semana'),
                  ),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        _Block(context.sample(en: 'Room', es: 'Habitación')),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppClay(
      shape: AppClayShape.row,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(text, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}

/// The knobs say whether it starts with its child and whether that first child
/// animates, and the button shows or hides it.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final initial = context.knobs.boolean(
        label: 'child',
        initialValue: true,
        description: 'Whether it starts with its child, or with null',
      );
      final animateFirstBuild = context.knobs.boolean(
        label: 'animateFirstBuild',
        description:
            'Whether a child it starts with appears; changing it '
            'starts over',
      );
      return barFrame(
        child: SeededState<bool>(
          initial: initial,
          builder: (context, shown, onChanged) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              AppButton(
                label: shown
                    ? context.sample(en: 'Hide', es: 'Ocultar')
                    : context.sample(en: 'Show', es: 'Mostrar'),
                onPressed: () => onChanged(!shown),
              ),
              // Only a new reveal has a first build.
              _Page(
                key: ValueKey(animateFirstBuild),
                shown: shown,
                animateFirstBuild: animateFirstBuild,
              ),
            ],
          ),
        ),
      );
    },
  );
}
