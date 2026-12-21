import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The states of the add field: nothing typed, a name typed, a name with its
/// quantity, the request under way, and a list that cannot take more.
enum _FieldState {
  empty('empty'),
  typing('typing'),
  withQuantity('with-quantity'),
  submitting('submitting'),
  disabled('disabled');

  new(this.id);

  final String id;
}

/// One use case per state, on the Air the page paints. The text of the typing
/// states is in the fields through their controllers, the spinner of the
/// waiting button stands still, and the form is plain fields and a pill, so it
/// has no Glass look.
WidgetbookComponent buildShoppingAddField() {
  return WidgetbookComponent(
    name: 'ShoppingAddField',
    useCases: [
      _playground(),
      for (final state in _FieldState.values)
        WidgetbookUseCase(
          name: 'field-${state.id}',
          builder: (context) => _story(context, state),
        ),
    ],
  );
}

Widget _story(BuildContext context, _FieldState state) {
  final filled = state != _FieldState.empty && state != _FieldState.disabled;
  final quantified =
      state == _FieldState.withQuantity || state == _FieldState.submitting;
  return FrozenMotion(
    child: _onAir(
      TextControllerHost(
        text: filled ? _name(context) : '',
        builder: (context, name) => TextControllerHost(
          text: quantified ? _quantity(context) : '',
          builder: (context, quantity) => ShoppingAddField(
            onSubmit: _ignore,
            nameLabel: _nameLabel(context),
            nameHint: _nameHint(context),
            quantityLabel: _quantityLabel(context),
            quantityHint: _quantityHint(context),
            addLabel: _addLabel(context),
            helperText: state == _FieldState.disabled
                ? _fullText(context)
                : null,
            submitting: state == _FieldState.submitting,
            loadingLabel: _loadingLabel(context),
            enabled: state != _FieldState.disabled,
            nameController: name,
            quantityController: quantity,
          ),
        ),
      ),
    ),
  );
}

/// [form] on the four Air lights, as wide as a bar, with room for the focus
/// ring of a field.
Widget _onAir(Widget form) => barFrame(
  child: AirLightsBackdrop(
    padding: const EdgeInsets.all(AppSpacing.sm),
    child: form,
  ),
);

void _ignore(ShoppingSubmission submission) {}

String _name(BuildContext context) => context.sample(en: 'Milk', es: 'Leche');

String _quantity(BuildContext context) =>
    context.sample(en: '2 litres', es: '2 litros');

String _nameLabel(BuildContext context) =>
    context.sample(en: 'Add to the list', es: 'Añadir a la lista');

String _nameHint(BuildContext context) =>
    context.sample(en: 'For example, milk', es: 'Por ejemplo, leche');

String _quantityLabel(BuildContext context) =>
    context.sample(en: 'Quantity', es: 'Cantidad');

String _quantityHint(BuildContext context) =>
    context.sample(en: '2 litres', es: '2 litros');

String _addLabel(BuildContext context) =>
    context.sample(en: 'Add', es: 'Añadir');

String _loadingLabel(BuildContext context) =>
    context.sample(en: 'Adding', es: 'Añadiendo');

String _fullText(BuildContext context) => context.sample(
  en: 'The list is full: remove an entry to add more',
  es: 'La lista está llena: quita una entrada para añadir más',
);

/// Every prop of [ShoppingAddField] as a knob. The callback and the two
/// controllers are plumbing: the story owns them, and typing drives them until
/// a knob changes and starts them over.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      String nonEmpty(String label, String sample) {
        final typed = context.textKnob(
          label,
          sample,
          description:
              'Must not be empty: an empty one falls back to the sample',
        );
        return typed.isEmpty ? sample : typed;
      }

      final nameLabel = nonEmpty('nameLabel', _nameLabel(context));
      final nameHint = context.textKnobOrNull('nameHint', _nameHint(context));
      final quantityLabel = nonEmpty('quantityLabel', _quantityLabel(context));
      final quantityHint = context.textKnobOrNull(
        'quantityHint',
        _quantityHint(context),
      );
      final addLabel = nonEmpty('addLabel', _addLabel(context));
      final helperText = context.textKnobOrNull(
        'helperText',
        null,
        description: 'A line under the fields, for why it is disabled',
      );
      final submitting = context.knobs.boolean(
        label: 'submitting',
        description: 'The request is under way: the button waits',
      );
      final loadingLabel = context.textKnobOrNull(
        'loadingLabel',
        _loadingLabel(context),
        description: 'Spoken value of the button while it waits',
      );
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'Off disables the fields and the button',
        initialValue: true,
      );

      // The form can grow taller than the preview at large text, and it is not
      // a scrollable: it scrolls as it would inside a screen.
      return SingleChildScrollView(
        child: FrozenMotion(
          child: _onAir(
            TextControllerHost(
              text: '',
              builder: (context, name) => TextControllerHost(
                text: '',
                builder: (context, quantity) => ShoppingAddField(
                  onSubmit: _ignore,
                  nameLabel: nameLabel,
                  nameHint: nameHint,
                  quantityLabel: quantityLabel,
                  quantityHint: quantityHint,
                  addLabel: addLabel,
                  helperText: helperText,
                  submitting: submitting,
                  loadingLabel: loadingLabel,
                  enabled: enabled,
                  nameController: name,
                  quantityController: quantity,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
