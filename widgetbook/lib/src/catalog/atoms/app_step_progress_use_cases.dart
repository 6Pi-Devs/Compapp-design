import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Width of the bar in a story: the golden harness sizes a scenario to its
/// content, so a bar that takes the space that is left would be drawn with
/// none.
const double _barWidth = 328;

const _storyStepCount = 4;

const _maxPlaygroundStepCount = 8;

/// One use case per position in a flow of four steps: the first, the second
/// and the last.
WidgetbookComponent buildAppStepProgress() {
  return WidgetbookComponent(
    name: 'AppStepProgress',
    useCases: [
      _playground(),
      for (final (state, step) in const [
        ('first', 1),
        ('middle', 2),
        ('last', _storyStepCount),
      ])
        WidgetbookUseCase(
          name: 'bar-$state',
          builder: (context) => _frame(
            AppStepProgress(
              step: step,
              stepCount: _storyStepCount,
              semanticLabel: _label(context, step, _storyStepCount),
            ),
          ),
        ),
    ],
  );
}

String _label(BuildContext context, int step, int count) =>
    context.sample(en: 'Step $step of $count', es: 'Paso $step de $count');

Widget _frame(Widget bar) => useCaseFrame(
  child: SizedBox(width: _barWidth, child: bar),
);

/// Every prop of [AppStepProgress] as a knob. The step knob is held within
/// the step count, because a step out of range fails an assert.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final stepCount = context.knobs.int.slider(
        label: 'stepCount',
        description: 'How many steps the flow has',
        initialValue: _storyStepCount,
        min: 1,
        max: _maxPlaygroundStepCount,
        divisions: _maxPlaygroundStepCount - 1,
      );
      final step = context.knobs.int
          .slider(
            label: 'step',
            description: 'The current step, 1-based: held within stepCount',
            initialValue: 2,
            min: 1,
            max: _maxPlaygroundStepCount,
            divisions: _maxPlaygroundStepCount - 1,
          )
          .clamp(1, stepCount);
      final sample = _label(context, step, stepCount);
      final typed = context.textKnob(
        'semanticLabel',
        sample,
        description: 'Must not be empty: an empty one falls back to the sample',
      );

      return _frame(
        AppStepProgress(
          step: step,
          stepCount: stepCount,
          semanticLabel: typed.isEmpty ? sample : typed,
        ),
      );
    },
  );
}
