import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// How many areas the sample pool holds, the most the playground shows.
const _poolSize = 4;

/// One use case per state: the areas of a home, and some areas with the row
/// of the tasks without an area last. The stories are at rest; in the
/// playground that row opens and closes.
WidgetbookComponent buildAreaOverview() {
  return WidgetbookComponent(
    name: 'AreaOverview',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'list-default',
        builder: (context) => barFrame(
          child: AreaOverview(
            view: AreaOverviewView(
              title: _title(context),
              areas: _areas(context, _poolSize),
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'list-unassigned',
        builder: (context) => barFrame(
          child: AreaOverview(
            view: AreaOverviewView(
              title: _title(context),
              areas: _areas(context, 2),
              unassigned: _unassigned(context),
            ),
          ),
        ),
      ),
    ],
  );
}

String _title(BuildContext context) => context.sample(en: 'Areas', es: 'Zonas');

AreaEntryView _unassigned(BuildContext context) => AreaEntryView(
  id: 'none',
  title: context.sample(en: 'No room', es: 'Sin estancia'),
  lastCleaned: context.sample(en: '2 tasks', es: '2 tareas'),
);

List<AreaEntryView> _areas(BuildContext context, int count) => [
  AreaEntryView(
    id: 'kitchen',
    title: context.sample(en: 'Kitchen', es: 'Cocina'),
    lastCleaned: context.sample(en: 'Cleaned today', es: 'Limpiada hoy'),
    ageDays: 0,
  ),
  AreaEntryView(
    id: 'bathroom',
    title: context.sample(en: 'Bathroom', es: 'Baño'),
    lastCleaned: context.sample(
      en: 'Cleaned 4 days ago',
      es: 'Limpiado hace 4 días',
    ),
    ageDays: 4,
  ),
  AreaEntryView(
    id: 'living',
    title: context.sample(en: 'Living room', es: 'Salón'),
    lastCleaned: context.sample(
      en: 'Cleaned 12 days ago',
      es: 'Limpiado hace 12 días',
    ),
    ageDays: 12,
  ),
  AreaEntryView(
    id: 'balcony',
    title: context.sample(en: 'Balcony', es: 'Balcón'),
    lastCleaned: context.sample(en: 'Never cleaned', es: 'Nunca limpiado'),
  ),
].take(count).toList();

/// Every prop of [AreaOverview] as a knob: the heading, how many areas (from
/// the sample pool) and whether the row of the tasks without an area shows.
/// At least one row is always drawn.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final sampleTitle = _title(context);
      final typedTitle = context.textKnob(
        'title',
        sampleTitle,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final areas = context.knobs.int
          .slider(
            label: 'areas',
            description: 'How many areas, from the sample pool',
            initialValue: 3,
            max: _poolSize,
            divisions: _poolSize,
          )
          .clamp(0, _poolSize);
      final unassigned = context.knobs.boolean(
        label: 'unassigned',
        description:
            'The row of the tasks without an area; it shows anyway when '
            'there are no areas',
      );

      return SingleChildScrollView(
        child: barFrame(
          child: AreaOverview(
            view: AreaOverviewView(
              title: typedTitle.isEmpty ? sampleTitle : typedTitle,
              areas: _areas(context, areas),
              unassigned: unassigned || areas == 0
                  ? _unassigned(context)
                  : null,
            ),
          ),
        ),
      );
    },
  );
}
