import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

const _monthly = 'monthly';
const _yearly = 'yearly';
const _lifetime = 'lifetime';

/// The ids of the sample plans, in the order they are listed.
const List<String> _ids = [_monthly, _yearly, _lifetime];

/// The plan choice of the Plus screen with two and with three options: the
/// first or the last selected, and disabled. The yearly option carries the
/// badge, and one extra use case has titles and periods that wrap.
WidgetbookComponent buildPlanSelector() {
  return WidgetbookComponent(
    name: 'PlanSelector',
    useCases: [
      _playground(),
      for (final count in [2, 3]) ...[
        _fixed(
          '${_variant(count)}-first-selected',
          count,
          selectedId: _monthly,
        ),
        _fixed(
          '${_variant(count)}-last-selected',
          count,
          selectedId: _ids[count - 1],
        ),
        _fixed(
          '${_variant(count)}-disabled',
          count,
          selectedId: _yearly,
          enabled: false,
        ),
      ],
      _fixed('two-long-text', 2, selectedId: _yearly, long: true),
    ],
  );
}

String _variant(int count) => count == 2 ? 'two' : 'three';

String _label(BuildContext context) =>
    context.sample(en: 'Choose a plan', es: 'Elige un plan');

List<PlanOptionView> _options(
  BuildContext context,
  int count, {
  bool long = false,
}) {
  final monthly = PlanOptionView(
    id: _monthly,
    title: context.sample(en: 'Monthly', es: 'Mensual'),
    price: context.sample(en: '€4.99', es: '4,99 €'),
    period: context.sample(en: 'per month', es: 'al mes'),
    semanticLabel: context.sample(
      en: 'Monthly, €4.99 per month',
      es: 'Mensual, 4,99 € al mes',
    ),
  );
  final yearly = PlanOptionView(
    id: _yearly,
    title: long
        ? context.sample(
            en: 'Yearly, billed once a year',
            es: 'Anual, con un solo cobro al año',
          )
        : context.sample(en: 'Yearly', es: 'Anual'),
    price: context.sample(en: '€39.99', es: '39,99 €'),
    period: long
        ? context.sample(
            en: 'per year, renews until you cancel',
            es: 'al año, se renueva hasta que canceles',
          )
        : context.sample(en: 'per year', es: 'al año'),
    semanticLabel: long
        ? context.sample(
            en:
                'Yearly, billed once a year, €39.99 per year, renews until you '
                'cancel',
            es:
                'Anual, con un solo cobro al año, 39,99 € al año, se renueva '
                'hasta que canceles',
          )
        : context.sample(
            en: 'Yearly, €39.99 per year',
            es: 'Anual, 39,99 € al año',
          ),
    badge: context.sample(en: 'Best value', es: 'Mejor valor'),
  );
  final lifetime = PlanOptionView(
    id: _lifetime,
    title: context.sample(en: 'Lifetime', es: 'De por vida'),
    price: context.sample(en: '€99', es: '99 €'),
    period: context.sample(en: 'one time', es: 'pago único'),
    semanticLabel: context.sample(
      en: 'Lifetime, €99 one time',
      es: 'De por vida, 99 € pago único',
    ),
  );
  return [monthly, yearly, lifetime].take(count).toList();
}

WidgetbookUseCase _fixed(
  String name,
  int count, {
  required String selectedId,
  bool enabled = true,
  bool long = false,
}) {
  return WidgetbookUseCase(
    name: name,
    builder: (context) => barFrame(
      child: PlanSelector(
        options: _options(context, count, long: long),
        selectedId: selectedId,
        onSelected: enabled ? (_) {} : null,
        semanticLabel: _label(context),
      ),
    ),
  );
}

/// Every prop of [PlanSelector] as a knob: how many options, the text of the
/// first one and what it says, the badge of the second, which one is selected,
/// and whether the selector is enabled. The selected knob is the initial value:
/// tapping another option then selects it (see [SeededState]).
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final count = context.knobs.int
          .slider(
            label: 'options',
            description: 'How many plans the selector offers',
            initialValue: 2,
            min: PlanSelector.minOptions,
            max: PlanSelector.maxOptions,
            divisions: PlanSelector.maxOptions - PlanSelector.minOptions,
          )
          .clamp(PlanSelector.minOptions, PlanSelector.maxOptions);
      final samples = _options(context, PlanSelector.maxOptions);
      final firstTitle = context.textKnob(
        'firstTitle',
        samples.first.title,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final firstPrice = context.textKnob(
        'firstPrice',
        samples.first.price,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final firstPeriod = context.textKnob(
        'firstPeriod',
        samples.first.period,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final firstSemanticLabel = context.textKnob(
        'firstSemanticLabel',
        samples.first.semanticLabel,
        description:
            'What assistive technology says for the first option: it does not '
            'follow the other texts. An empty one falls back to the sample',
      );
      final badge = context.textKnobOrNull(
        'badge',
        samples[1].badge,
        description: 'The badge of the second option',
      );
      final selectedId = context.knobs.objectOrNull.dropdown<String>(
        label: 'selectedId',
        description: 'An id the options do not have selects none',
        options: _ids,
        initialOption: _yearly,
        labelBuilder: (id) => id,
      );
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'A null onSelected disables the selector',
        initialValue: true,
      );
      final sampleLabel = _label(context);
      final label = context.textKnob(
        'semanticLabel',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );

      final options = [
        for (final (index, option) in samples.take(count).indexed)
          PlanOptionView(
            id: option.id,
            title: index == 0 && firstTitle.isNotEmpty
                ? firstTitle
                : option.title,
            price: index == 0 && firstPrice.isNotEmpty
                ? firstPrice
                : option.price,
            period: index == 0 && firstPeriod.isNotEmpty
                ? firstPeriod
                : option.period,
            semanticLabel: index == 0 && firstSemanticLabel.isNotEmpty
                ? firstSemanticLabel
                : option.semanticLabel,
            badge: index == 1 ? (badge == '' ? null : badge) : null,
          ),
      ];
      final initial = options.any((option) => option.id == selectedId)
          ? selectedId
          : null;

      return barFrame(
        child: SeededState<String?>(
          initial: initial,
          builder: (context, value, onChanged) => PlanSelector(
            options: options,
            selectedId: value,
            onSelected: enabled ? onChanged : null,
            semanticLabel: label.isEmpty ? sampleLabel : label,
          ),
        ),
      );
    },
  );
}
