import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Width of a tile in a story: half of the 390 phone of the artboard, less its
/// 16 margins and the 8 gap of the grid.
const double _tileWidth = 171;

/// One tile per state: unselected, selected, and each of them disabled.
WidgetbookComponent buildAppSelectableTile() {
  return WidgetbookComponent(
    name: 'AppSelectableTile',
    useCases: [
      _playground(),
      for (final (state, selected, enabled) in const [
        ('unselected', false, true),
        ('selected', true, true),
        ('disabled-unselected', false, false),
        ('disabled-selected', true, false),
      ])
        WidgetbookUseCase(
          name: 'tile-$state',
          builder: (context) => _frame(
            AppSelectableTile(
              label: _name(context),
              caption: _caption(context),
              selected: selected,
              onChanged: enabled ? _noop : null,
              semanticLabel: _name(context),
            ),
          ),
        ),
    ],
  );
}

void _noop(bool _) {}

String _name(BuildContext context) =>
    context.sample(en: 'Bedroom', es: 'Dormitorio');

String _caption(BuildContext context) =>
    context.sample(en: '2 rooms', es: '2 habitaciones');

Widget _frame(Widget tile) => useCaseFrame(
  child: Align(
    alignment: AlignmentDirectional.centerStart,
    child: SizedBox(width: _tileWidth, child: tile),
  ),
);

/// Every prop of [AppSelectableTile] as a knob; `enabled` off passes a null
/// `onChanged`. The selected knob is the initial value: tapping then drives it
/// (see [SeededState]).
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final label = context.textKnob('label', _name(context));
      final caption = context.textKnobOrNull('caption', _caption(context));
      final selected = context.knobs.boolean(label: 'selected');
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'Off means a null onChanged',
        initialValue: true,
      );
      final sample = _name(context);
      final typed = context.textKnob(
        'semanticLabel',
        sample,
        description: 'Must not be empty: an empty one falls back to the sample',
      );

      return _frame(
        SeededState<bool>(
          initial: selected,
          builder: (context, current, onChanged) => AppSelectableTile(
            label: label,
            caption: caption,
            selected: current,
            onChanged: enabled ? onChanged : null,
            semanticLabel: typed.isEmpty ? sample : typed,
          ),
        ),
      );
    },
  );
}
