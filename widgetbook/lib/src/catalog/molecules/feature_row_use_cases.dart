import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:widgetbook/widgetbook.dart';

/// A line of the feature list of the Plus screen: a short one and one whose
/// title and description wrap.
WidgetbookComponent buildFeatureRow() {
  return WidgetbookComponent(
    name: 'FeatureRow',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'row-default',
        builder: (context) => barFrame(
          child: FeatureRow(
            icon: AppIcons.home,
            title: context.sample(
              en: 'Unlimited homes',
              es: 'Hogares sin límite',
            ),
            description: context.sample(
              en: 'Manage every home you share from one account',
              es: 'Gestiona todos tus hogares compartidos desde una cuenta',
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'row-long-text',
        builder: (context) => barFrame(
          child: FeatureRow(
            icon: AppIcons.calendar,
            title: context.sample(
              en: 'A calendar shared by everyone who lives in the home',
              es: 'Un calendario compartido por todas las personas del hogar',
            ),
            description: context.sample(
              en:
                  'Cleaning turns, guests and absences in one place, so '
                  'nobody has to ask who is home this weekend',
              es:
                  'Turnos de limpieza, invitados y ausencias en un solo '
                  'lugar, para que nadie tenga que preguntar quién está en '
                  'casa este fin de semana',
            ),
          ),
        ),
      ),
    ],
  );
}

/// Every prop of [FeatureRow] as a knob.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final icon = context.enumKnob(
        'icon',
        AppIcons.values,
        initial: AppIcons.home,
      );
      final sampleTitle = context.sample(
        en: 'Unlimited homes',
        es: 'Hogares sin límite',
      );
      final title = context.textKnob(
        'title',
        sampleTitle,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final sampleDescription = context.sample(
        en: 'Manage every home you share from one account',
        es: 'Gestiona todos tus hogares compartidos desde una cuenta',
      );
      final description = context.textKnob(
        'description',
        sampleDescription,
        description: 'Must not be empty: an empty one falls back to the sample',
      );

      return barFrame(
        child: FeatureRow(
          icon: icon,
          title: title.isEmpty ? sampleTitle : title,
          description: description.isEmpty ? sampleDescription : description,
        ),
      );
    },
  );
}
