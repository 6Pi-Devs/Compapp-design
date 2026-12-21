import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per state of a suggested task of the plan: to pick, picked,
/// disabled, and a long title that wraps. Each row stands alone, so it is
/// Clay. Ticking drives the story's own state.
WidgetbookComponent buildPlanRow() {
  return WidgetbookComponent(
    name: 'PlanRow',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'row-default',
        builder: (context) => _story(_kitchen(context)),
      ),
      WidgetbookUseCase(
        name: 'row-ticked',
        builder: (context) => _story(_kitchen(context, ticked: true)),
      ),
      WidgetbookUseCase(
        name: 'row-disabled',
        builder: (context) => _story(_kitchen(context), enabled: false),
      ),
      WidgetbookUseCase(
        name: 'row-long-title',
        builder: (context) => _story(
          PlanEntryView(
            id: 'living',
            title: context.sample(
              en: 'Vacuum the living room, under the sofa and the rug too',
              es: 'Aspirar el salón, también debajo del sofá y la alfombra',
            ),
            caption: context.sample(
              en: 'Living room with the big window · every week',
              es: 'Salón con el ventanal grande · cada semana',
            ),
            tickLabel: context.sample(
              en: 'Add Vacuum the living room to the plan',
              es: 'Añadir Aspirar el salón al plan',
            ),
          ),
        ),
      ),
    ],
  );
}

PlanEntryView _kitchen(BuildContext context, {bool ticked = false}) =>
    PlanEntryView(
      id: 'kitchen',
      title: context.sample(en: 'Clean the kitchen', es: 'Limpiar la cocina'),
      caption: context.sample(
        en: 'Kitchen · every week',
        es: 'Cocina · cada semana',
      ),
      tickLabel: _tickLabel(context),
      ticked: ticked,
    );

String _tickLabel(BuildContext context) => context.sample(
  en: 'Add Clean the kitchen to the plan',
  es: 'Añadir Limpiar la cocina al plan',
);

Widget _story(PlanEntryView entry, {bool enabled = true}) {
  return barFrame(
    child: SeededState<bool>(
      initial: entry.ticked,
      builder: (context, ticked, onChanged) => PlanRow(
        entry: PlanEntryView(
          id: entry.id,
          title: entry.title,
          caption: entry.caption,
          tickLabel: entry.tickLabel,
          ticked: ticked,
        ),
        onToggle: enabled ? onChanged : null,
      ),
    ),
  );
}

/// Every prop of [PlanRow] as a knob. The ticked knob is the initial value:
/// ticking then drives it (see [SeededState]).
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      String nonEmpty(String label, String sample) {
        final typed = context.textKnob(
          label,
          sample,
          description:
              'Must not be empty: an empty one falls back to the '
              'sample',
        );
        return typed.isEmpty ? sample : typed;
      }

      final title = nonEmpty(
        'title',
        context.sample(en: 'Clean the kitchen', es: 'Limpiar la cocina'),
      );
      final caption = context.textKnobOrNull(
        'caption',
        context.sample(en: 'Kitchen · every week', es: 'Cocina · cada semana'),
      );
      final tickLabel = nonEmpty('tickLabel', _tickLabel(context));
      final ticked = context.knobs.boolean(label: 'ticked');
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'A null onToggle disables the tick',
        initialValue: true,
      );

      return _story(
        PlanEntryView(
          id: 'playground',
          title: title,
          caption: caption,
          tickLabel: tickLabel,
          ticked: ticked,
        ),
        enabled: enabled,
      );
    },
  );
}
