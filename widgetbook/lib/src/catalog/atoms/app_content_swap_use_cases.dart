import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

enum _SwapContent { skeleton, loaded }

/// Each content at rest, the shimmer of the skeleton frozen at its first
/// frame. The playground swaps them.
WidgetbookComponent buildAppContentSwap() {
  return WidgetbookComponent(
    name: 'AppContentSwap',
    useCases: [
      _playground(),
      for (final content in _SwapContent.values)
        WidgetbookUseCase(
          name: 'swap-${content.name}',
          builder: (context) => barFrame(
            child: TickerMode(enabled: false, child: _swap(content)),
          ),
        ),
    ],
  );
}

Widget _swap(_SwapContent content) => AppContentSwap(
  child: switch (content) {
    _SwapContent.skeleton => AppSkeleton(
      key: ValueKey(content),
      height: AppSizes.row,
      shape: AppSkeletonShape.row,
    ),
    _SwapContent.loaded => _Loaded(key: ValueKey(content)),
  },
);

class _Loaded extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return AppClay(
      shape: AppClayShape.row,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(
          context.sample(en: 'Clean the kitchen', es: 'Limpiar la cocina'),
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}

/// The knob picks the content it starts with and the button swaps it.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final initial = context.enumKnob(
        'child',
        _SwapContent.values,
        description: 'The content it starts with, each with its own key',
      );
      return barFrame(
        child: SeededState<_SwapContent>(
          initial: initial,
          builder: (context, content, onChanged) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              AppButton(
                label: context.sample(en: 'Swap', es: 'Cambiar'),
                onPressed: () => onChanged(
                  _SwapContent.values.firstWhere((other) => other != content),
                ),
              ),
              _swap(content),
            ],
          ),
        ),
      );
    },
  );
}
