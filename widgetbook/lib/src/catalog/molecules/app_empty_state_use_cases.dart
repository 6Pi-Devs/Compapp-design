import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_glass_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per illustration: with the action, without it, and the Clay
/// its Glass becomes with reduce transparency, each over the four Air lights.
WidgetbookComponent buildAppEmptyState() {
  return WidgetbookComponent(
    name: 'AppEmptyState',
    useCases: [
      _playground(),
      for (final illustration in AppEmptyIllustration.values)
        for (final (state, withAction, look) in const [
          ('with-action', true, GlassLook.glass),
          ('without-action', false, GlassLook.glass),
          ('reduce-transparency', true, GlassLook.reduceTransparency),
        ])
          WidgetbookUseCase(
            name: '${illustration.name}-$state',
            builder: (context) => _onAir(
              look.wrap(
                AppEmptyState(
                  title: _title(context, illustration),
                  body: _body(context, illustration),
                  actionLabel: withAction
                      ? _action(context, illustration)
                      : null,
                  onAction: withAction ? _noop : null,
                  illustration: illustration,
                ),
              ),
            ),
          ),
    ],
  );
}

void _noop() {}

/// [state] over the four Air lights, as wide as a bar.
Widget _onAir(Widget state) => barFrame(
  child: AirLightsBackdrop(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: state,
  ),
);

String _title(BuildContext context, AppEmptyIllustration illustration) =>
    switch (illustration) {
      AppEmptyIllustration.items => context.sample(
        en: 'No shared items yet',
        es: 'Aún no hay cosas compartidas',
      ),
      AppEmptyIllustration.tasks => context.sample(
        en: 'No archived tasks',
        es: 'No hay tareas archivadas',
      ),
      AppEmptyIllustration.calendar => context.sample(
        en: 'Nothing planned this month',
        es: 'Nada previsto este mes',
      ),
      AppEmptyIllustration.activity => context.sample(
        en: 'All quiet at home',
        es: 'Todo tranquilo en casa',
      ),
      AppEmptyIllustration.rooms => context.sample(
        en: 'No rooms yet',
        es: 'Aún no hay habitaciones',
      ),
    };

String _body(BuildContext context, AppEmptyIllustration illustration) =>
    switch (illustration) {
      AppEmptyIllustration.items => context.sample(
        en:
            'Add what the home takes turns with, like the washer or the '
            'oven, to use it with one tap.',
        es:
            'Añade lo que la casa usa por turnos, como la lavadora o el '
            'horno, para usarlo con un toque.',
      ),
      AppEmptyIllustration.tasks => context.sample(
        en: 'Tasks you archive wait here, in case you need them again.',
        es: 'Las tareas que archives esperan aquí, por si las necesitas.',
      ),
      AppEmptyIllustration.calendar => context.sample(
        en: 'Plan a visit or a cleaning day so everyone knows.',
        es: 'Planea una visita o un día de limpieza para que todos lo sepan.',
      ),
      AppEmptyIllustration.activity => context.sample(
        en: 'What happens in the home shows up here.',
        es: 'Lo que pasa en la casa aparece aquí.',
      ),
      AppEmptyIllustration.rooms => context.sample(
        en: 'Add the rooms of the home so everyone can find their place.',
        es:
            'Añade las habitaciones de la casa para que cada persona encuentre '
            'su sitio.',
      ),
    };

String _action(BuildContext context, AppEmptyIllustration illustration) =>
    switch (illustration) {
      AppEmptyIllustration.items => context.sample(
        en: 'Add an item',
        es: 'Añadir una cosa',
      ),
      AppEmptyIllustration.tasks => context.sample(
        en: 'See tasks',
        es: 'Ver tareas',
      ),
      AppEmptyIllustration.calendar => context.sample(
        en: 'Plan something',
        es: 'Planear algo',
      ),
      AppEmptyIllustration.activity => context.sample(
        en: 'Invite someone',
        es: 'Invitar a alguien',
      ),
      AppEmptyIllustration.rooms => context.sample(
        en: 'Add a room',
        es: 'Añadir una habitación',
      ),
    };

/// Every prop of [AppEmptyState] as a knob. An empty `actionLabel` leaves the
/// action out, and `actionEnabled` off passes a null `onAction`.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final illustration = context.enumKnob(
        'illustration',
        AppEmptyIllustration.values,
        initial: AppEmptyIllustration.items,
      );
      final title = context.textKnob('title', _title(context, illustration));
      final body = context.textKnob('body', _body(context, illustration));
      final actionLabel = context.textKnobOrNull(
        'actionLabel',
        _action(context, illustration),
        description: 'Empty leaves the action out',
      );
      final actionEnabled = context.knobs.boolean(
        label: 'actionEnabled',
        description: 'Off means a null onAction',
        initialValue: true,
      );
      final floating = context.knobs.boolean(
        label: 'floating',
        description: 'Off: Clay, for a state inside a list or a card',
        initialValue: true,
      );
      final illustrationLabel = context.textKnobOrNull(
        'illustrationLabel',
        null,
        description:
            'Names the illustration for assistive technology; empty or null '
            'keeps it decorative',
      );

      return useCaseFrame(
        child: AirLightsBackdrop(
          child: AppEmptyState(
            title: title,
            body: body,
            actionLabel: actionLabel,
            onAction: actionEnabled ? _noop : null,
            illustration: illustration,
            illustrationLabel: illustrationLabel,
            floating: floating,
          ),
        ),
      );
    },
  );
}
