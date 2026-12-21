import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per state: to buy, bought, saving (the spinner frozen, as
/// under reduce motion) and disabled.
WidgetbookComponent buildAppTick() {
  return WidgetbookComponent(
    name: 'AppTick',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'tick-unchecked',
        builder: (context) => _frame(context, checked: false),
      ),
      WidgetbookUseCase(
        name: 'tick-checked',
        builder: (context) => _frame(context, checked: true),
      ),
      WidgetbookUseCase(
        name: 'tick-busy',
        builder: (context) =>
            FrozenMotion(child: _frame(context, checked: false, busy: true)),
      ),
      WidgetbookUseCase(
        name: 'tick-disabled',
        builder: (context) => _frame(context, checked: true, enabled: false),
      ),
    ],
  );
}

String _label(BuildContext context) => context.sample(en: 'Milk', es: 'Leche');

String _busyLabel(BuildContext context) =>
    context.sample(en: 'Saving', es: 'Guardando');

Widget _frame(
  BuildContext context, {
  required bool checked,
  bool enabled = true,
  bool busy = false,
}) {
  return useCaseFrame(
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: AppTick(
        checked: checked,
        onChanged: enabled ? (_) {} : null,
        semanticLabel: _label(context),
        busy: busy,
        busyLabel: busy ? _busyLabel(context) : null,
      ),
    ),
  );
}

/// Every prop of [AppTick] as a knob. The checked knob is the initial value:
/// ticking then drives it (see [SeededState]).
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final sampleLabel = _label(context);
      final typedLabel = context.textKnob(
        'semanticLabel',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final checked = context.knobs.boolean(label: 'checked');
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'A null onChanged disables the tick',
        initialValue: true,
      );
      final busy = context.knobs.boolean(label: 'busy');
      final sampleBusy = _busyLabel(context);
      final typedBusy = context.textKnob(
        'busyLabel',
        sampleBusy,
        description: 'Spoken while busy; an empty one falls back to the sample',
      );

      return useCaseFrame(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: SeededState<bool>(
            initial: checked,
            builder: (context, current, onChanged) => AppTick(
              checked: current,
              onChanged: enabled ? onChanged : null,
              semanticLabel: typedLabel.isEmpty ? sampleLabel : typedLabel,
              busy: busy,
              busyLabel: typedBusy.isEmpty ? sampleBusy : typedBusy,
            ),
          ),
        ),
      );
    },
  );
}
