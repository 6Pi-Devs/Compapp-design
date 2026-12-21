import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per state: some suggestions picked, none picked (the button
/// disabled), and the creation being saved (the spinner frozen). Ticking
/// drives the story's own state, and the count line follows it.
WidgetbookComponent buildSuggestedPlan() {
  return WidgetbookComponent(
    name: 'SuggestedPlan',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'list-default',
        builder: (context) => _story(ticked: _picked),
      ),
      WidgetbookUseCase(
        name: 'list-none-ticked',
        builder: (context) => _story(ticked: const {}),
      ),
      WidgetbookUseCase(
        name: 'list-busy',
        builder: (context) =>
            FrozenMotion(child: _story(ticked: _picked, busy: true)),
      ),
    ],
  );
}

const _picked = {'kitchen', 'bath'};

/// How many suggestions [_pool] holds, the most the playground shows.
const _poolSize = 4;

/// Each suggestion: its id, then its title and its room in English and
/// Spanish.
const _pool = [
  ('kitchen', 'Clean the kitchen', 'Limpiar la cocina', 'Kitchen', 'Cocina'),
  ('bath', 'Clean the bathroom', 'Limpiar el baño', 'Bathroom', 'Baño'),
  (
    'living',
    'Vacuum the living room',
    'Aspirar el salón',
    'Living room',
    'Salón',
  ),
  ('balcony', 'Sweep the balcony', 'Barrer el balcón', 'Balcony', 'Balcón'),
];

List<PlanEntryView> _entries(
  BuildContext context,
  Set<String> ticked,
  int count,
) => [
  for (final (id, en, es, roomEn, roomEs) in _pool.take(count))
    PlanEntryView(
      id: id,
      title: context.sample(en: en, es: es),
      caption: context.sample(
        en: '$roomEn · every week',
        es: '$roomEs · cada semana',
      ),
      tickLabel: context.sample(
        en: 'Add $en to the plan',
        es: 'Añadir $es al plan',
      ),
      ticked: ticked.contains(id),
    ),
];

String _title(BuildContext context) =>
    context.sample(en: 'Suggested plan', es: 'Plan sugerido');

String _createLabel(BuildContext context) =>
    context.sample(en: 'Create tasks', es: 'Crear tareas');

String _busyLabel(BuildContext context) =>
    context.sample(en: 'Creating', es: 'Creando');

Widget _story({
  required Set<String> ticked,
  bool busy = false,
  int count = _poolSize,
  String? title,
  String? createLabel,
  String? busyLabel,
  bool togglesEnabled = true,
  bool createEnabled = true,
}) {
  return SeededState<Set<String>>(
    initial: ticked,
    builder: (context, current, onChanged) {
      final entries = _entries(context, current, count);
      final picked = entries.where((entry) => entry.ticked).length;
      return barFrame(
        child: SuggestedPlan(
          view: SuggestedPlanView(
            title: title ?? _title(context),
            entries: entries,
            selectedCount: context.sample(
              en: '$picked of ${entries.length} selected',
              es: '$picked de ${entries.length} seleccionadas',
            ),
            createLabel: createLabel ?? _createLabel(context),
            busy: busy,
            busyLabel: busyLabel ?? _busyLabel(context),
          ),
          onToggle: togglesEnabled
              ? (id, value) => onChanged(
                  value ? {...current, id} : ({...current}..remove(id)),
                )
              : null,
          onCreate: createEnabled && picked > 0 ? _noop : null,
        ),
      );
    },
  );
}

void _noop() {}

/// Every prop of [SuggestedPlan] as a knob: the heading, how many
/// suggestions (from the sample pool) and how many start picked, the label of
/// the button, busy with its spoken label, and whether ticking and creating
/// are enabled. The ticked knob is the initial value: ticking then drives it
/// (see [SeededState]), and the count line follows.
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

      final title = nonEmpty('title', _title(context));
      final count = context.knobs.int
          .slider(
            label: 'entries',
            description: 'How many suggestions, from the sample pool',
            initialValue: 3,
            max: _poolSize,
            divisions: _poolSize,
          )
          .clamp(0, _poolSize);
      final picked = context.knobs.int
          .slider(
            label: 'ticked',
            description: 'How many suggestions start picked',
            initialValue: 1,
            max: _poolSize,
            divisions: _poolSize,
          )
          .clamp(0, _poolSize);
      final createLabel = nonEmpty('createLabel', _createLabel(context));
      final busy = context.knobs.boolean(label: 'busy');
      final busyLabel = nonEmpty('busyLabel', _busyLabel(context));
      final togglesEnabled = context.knobs.boolean(
        label: 'togglesEnabled',
        description: 'A null onToggle disables the ticks',
        initialValue: true,
      );
      final createEnabled = context.knobs.boolean(
        label: 'createEnabled',
        description:
            'A null onCreate disables the button; the story also disables it '
            'while nothing is picked',
        initialValue: true,
      );

      return SingleChildScrollView(
        child: _story(
          ticked: {for (final entry in _pool.take(picked)) entry.$1},
          busy: busy,
          count: count,
          title: title,
          createLabel: createLabel,
          busyLabel: busyLabel,
          togglesEnabled: togglesEnabled,
          createEnabled: createEnabled,
        ),
      );
    },
  );
}
