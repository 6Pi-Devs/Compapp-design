import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:widgetbook/widgetbook.dart';

/// The oldest age the playground slider reaches, past the stale step.
const _maxAgeDays = 30;

/// One use case per state of an area of the overview: cleaned a few days ago,
/// never cleaned (no bar), and a long title that wraps. Each row stands alone,
/// so it is Clay.
WidgetbookComponent buildAreaRow() {
  return WidgetbookComponent(
    name: 'AreaRow',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'row-default',
        builder: (context) => barFrame(
          child: AreaRow(
            area: AreaEntryView(
              id: 'kitchen',
              title: context.sample(en: 'Kitchen', es: 'Cocina'),
              lastCleaned: context.sample(
                en: 'Cleaned 3 days ago',
                es: 'Limpiada hace 3 días',
              ),
              ageDays: 3,
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'row-never',
        builder: (context) => barFrame(
          child: AreaRow(
            area: AreaEntryView(
              id: 'balcony',
              title: context.sample(en: 'Balcony', es: 'Balcón'),
              lastCleaned: context.sample(
                en: 'Never cleaned',
                es: 'Nunca limpiado',
              ),
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'row-long-title',
        builder: (context) => barFrame(
          child: AreaRow(
            area: AreaEntryView(
              id: 'living',
              title: context.sample(
                en: 'Living room with the big window and the old sofa',
                es: 'Salón con el ventanal grande y el sofá de siempre',
              ),
              lastCleaned: context.sample(
                en: 'Cleaned 9 days ago by Carlos',
                es: 'Limpiado hace 9 días por Carlos',
              ),
              ageDays: 9,
            ),
          ),
        ),
      ),
    ],
  );
}

/// Every prop of [AreaRow] as a knob: the title, the caption and the age,
/// with a toggle for an area that was never cleaned (no age, no bar).
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final sampleTitle = context.sample(en: 'Kitchen', es: 'Cocina');
      final typedTitle = context.textKnob(
        'title',
        sampleTitle,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final lastCleaned = context.textKnob(
        'lastCleaned',
        context.sample(en: 'Cleaned 3 days ago', es: 'Limpiada hace 3 días'),
      );
      final ageDays = context.knobs.int
          .slider(
            label: 'ageDays',
            description: 'Calendar days since it was last cleaned',
            initialValue: 3,
            max: _maxAgeDays,
            divisions: _maxAgeDays,
          )
          .clamp(0, _maxAgeDays);
      final never = context.knobs.boolean(
        label: 'never',
        description: 'Never cleaned: no age, so no bar',
      );

      return barFrame(
        child: AreaRow(
          area: AreaEntryView(
            id: 'playground',
            title: typedTitle.isEmpty ? sampleTitle : typedTitle,
            lastCleaned: lastCleaned,
            ageDays: never ? null : ageDays,
          ),
        ),
      );
    },
  );
}
