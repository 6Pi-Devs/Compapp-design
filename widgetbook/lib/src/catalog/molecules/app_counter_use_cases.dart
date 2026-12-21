import 'dart:math' as math;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

const _min = 0;
const _max = 6;
const _mid = 2;

/// Story-only bounds of the sliders of the playground.
const _knobMax = 9;

/// One use case per place the counter can stand: at its least, in between, at
/// its most and disabled. The counter is a bare row, so each sits in a Clay
/// card beside the label a screen puts in front of it.
WidgetbookComponent buildAppCounter() {
  return WidgetbookComponent(
    name: 'AppCounter',
    useCases: [
      _playground(),
      _fixed('min', _min),
      _fixed('mid', _mid),
      _fixed('max', _max),
      _fixed('disabled', _mid, enabled: false),
    ],
  );
}

String _spoken(BuildContext context, int value) =>
    context.sample(en: '$value bedrooms', es: '$value habitaciones');

String _rowLabel(BuildContext context) =>
    context.sample(en: 'Bedrooms', es: 'Habitaciones');

WidgetbookUseCase _fixed(String state, int value, {bool enabled = true}) {
  return WidgetbookUseCase(
    name: 'default-$state',
    builder: (context) => barFrame(
      child: _card(
        context,
        label: _rowLabel(context),
        counter: AppCounter(
          value: value,
          max: _max,
          onChanged: enabled ? (_) {} : null,
          semanticLabel: _rowLabel(context),
          valueLabel: _spoken(context, value),
          valueLabelOf: (number) => _spoken(context, number),
          decrementLabel: context.sample(
            en: 'Fewer bedrooms',
            es: 'Menos habitaciones',
          ),
          incrementLabel: context.sample(
            en: 'More bedrooms',
            es: 'Más habitaciones',
          ),
        ),
      ),
    ),
  );
}

/// The Clay card a screen puts the counter in, with its row label at the
/// start. The label is the screen's, not the component's.
Widget _card(
  BuildContext context, {
  required String label,
  required Widget counter,
}) {
  return AppClay(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          const SizedBox(width: AppSpacing.sm),
          counter,
        ],
      ),
    ),
  );
}

/// The spoken texts assert they are not empty, so a hand-edited empty one
/// falls back.
String _nonEmpty(String value, String fallback) =>
    value.isEmpty ? fallback : value;

/// Every prop of [AppCounter] as a knob. `value` is the initial number: the
/// counter stays interactive, driven by [SeededState], and the preview is
/// rebuilt from the knobs when any of them changes. `{}` in `valueLabel` stands
/// for the number, in the current value and in the next and previous ones of
/// `valueLabelOf`. `min`, `max` and `value` are kept in order (the component
/// asserts it), and `enabled` off is the null callback.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final min = context.knobs.int.slider(
        label: 'min',
        description: 'The least value: the minus button is disabled at it',
        max: _knobMax,
        divisions: _knobMax,
      );
      final max = context.knobs.int.slider(
        label: 'max',
        description:
            'The most value: the plus button is disabled at it. Never below '
            'min',
        initialValue: _max,
        max: _knobMax,
        divisions: _knobMax,
      );
      final value = context.knobs.int.slider(
        label: 'value',
        description: 'The initial value, kept between min and max',
        initialValue: _mid,
        max: _knobMax,
        divisions: _knobMax,
      );
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'A null onChanged disables the whole counter',
        initialValue: true,
      );
      final sampleLabel = _rowLabel(context);
      final sampleValue = context.sample(
        en: '{} bedrooms',
        es: '{} habitaciones',
      );
      final sampleDecrement = context.sample(
        en: 'Fewer bedrooms',
        es: 'Menos habitaciones',
      );
      final sampleIncrement = context.sample(
        en: 'More bedrooms',
        es: 'Más habitaciones',
      );
      final semanticLabel = _nonEmpty(
        context.textKnob(
          'semanticLabel',
          sampleLabel,
          description: 'Must not be empty: an empty one falls back',
        ),
        sampleLabel,
      );
      final valueLabel = _nonEmpty(
        context.textKnob(
          'valueLabel',
          sampleValue,
          description:
              'The spoken value. {} stands for the number: the current one, '
              'and the next and previous ones it announces. Must not be '
              'empty',
        ),
        sampleValue,
      );
      final decrementLabel = _nonEmpty(
        context.textKnob(
          'decrementLabel',
          sampleDecrement,
          description: 'Must not be empty: an empty one falls back',
        ),
        sampleDecrement,
      );
      final incrementLabel = _nonEmpty(
        context.textKnob(
          'incrementLabel',
          sampleIncrement,
          description: 'Must not be empty: an empty one falls back',
        ),
        sampleIncrement,
      );

      final high = math.max(min, max);
      return barFrame(
        child: _card(
          context,
          label: sampleLabel,
          counter: SeededState<int>(
            initial: value.clamp(min, high),
            builder: (context, current, onChanged) {
              final shown = current.clamp(min, high);
              return AppCounter(
                value: shown,
                min: min,
                max: high,
                onChanged: enabled ? onChanged : null,
                semanticLabel: semanticLabel,
                valueLabel: valueLabel.replaceAll('{}', '$shown'),
                valueLabelOf: (number) =>
                    valueLabel.replaceAll('{}', '$number'),
                decrementLabel: decrementLabel,
                incrementLabel: incrementLabel,
              );
            },
          ),
        ),
      );
    },
  );
}
