import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The height of the page in a use case: a page fills the height it is given,
/// so a use case gives it a short phone screen, and the form scrolls.
const _pageHeight = 560.0;

/// The height of the page with quiet actions under the card, so the use case
/// shows all of them above the pinned button instead of scrolled out of sight.
const _tallPageHeight = 680.0;

/// The most extra fields the playground offers after the two of the sample.
const _maxFields = 8;

/// How many quiet actions the sample has, the most the playground offers.
const _maxSecondary = 3;

/// One use case per state of the form that renames the home: filled in, with
/// the name missing (the button waits until it is given), while it is being
/// saved, as the root of a flow with no back button, with quiet actions under
/// the card, with a destructive submit, with an intro above the fields, with
/// secondary-variant actions and as the code step of a flow ("Enter code"
/// pinned, "Send again" secondary). The page holds two real atoms as
/// fields, and shows the business rules of the home: the admin renames it, and
/// the time zone cannot be changed yet.
WidgetbookComponent buildAppFormPage() {
  return WidgetbookComponent(
    name: 'AppFormPage',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'form-filled',
        builder: (context) => _pageFrame(
          context,
          _sample(
            context,
            name: 'Calle Luna 12',
            onSubmit: _noop,
            submitting: false,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'form-error',
        builder: (context) => _pageFrame(
          context,
          _sample(
            context,
            name: '',
            error: context.sample(
              en: 'Give the home a name',
              es: 'Ponle un nombre a la casa',
            ),
            onSubmit: null,
            submitting: false,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'form-submitting',
        builder: (context) => FrozenMotion(
          child: _pageFrame(
            context,
            _sample(
              context,
              name: 'Calle Luna 12',
              onSubmit: _noop,
              submitting: true,
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'form-no-back',
        builder: (context) => _pageFrame(
          context,
          _sample(
            context,
            name: 'Calle Luna 12',
            onSubmit: _noop,
            submitting: false,
            hasBack: false,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'form-secondary',
        builder: (context) => _pageFrame(
          context,
          _sample(
            context,
            name: 'Calle Luna 12',
            onSubmit: _noop,
            submitting: false,
            secondaryCount: 2,
          ),
          height: _tallPageHeight,
        ),
      ),
      WidgetbookUseCase(
        name: 'form-danger',
        builder: (context) => _pageFrame(
          context,
          _sample(
            context,
            name: 'Calle Luna 12',
            onSubmit: _noop,
            submitting: false,
            submitLabel: context.sample(
              en: 'Delete the home',
              es: 'Eliminar la casa',
            ),
            submitVariant: AppFormSubmitVariant.danger,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'form-intro',
        builder: (context) => _pageFrame(
          context,
          _sample(
            context,
            name: 'Calle Luna 12',
            onSubmit: _noop,
            submitting: false,
            intro: _intro(context),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'form-secondary-variant',
        builder: (context) => _pageFrame(
          context,
          _sample(
            context,
            name: 'Calle Luna 12',
            onSubmit: _noop,
            submitting: false,
            secondaryCount: 2,
            secondaryVariants: const [
              FormSecondaryVariant.ghost,
              FormSecondaryVariant.secondary,
            ],
          ),
          height: _tallPageHeight,
        ),
      ),
      WidgetbookUseCase(
        name: 'form-code-state',
        builder: (context) =>
            _pageFrame(context, _codeSample(context), height: _tallPageHeight),
      ),
    ],
  );
}

void _noop() {}

/// The page on a short phone screen, with a hairline so a golden shows where
/// the page ends. Motion is frozen, so its Air stands still and a golden can
/// settle.
Widget _pageFrame(
  BuildContext context,
  Widget page, {
  double height = _pageHeight,
}) {
  return useCaseFrame(
    child: SizedBox(
      width: barStoryWidth,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: FrozenMotion(child: page),
      ),
    ),
  );
}

String _title(BuildContext context) =>
    context.sample(en: 'Home settings', es: 'Ajustes de la casa');

String _intro(BuildContext context) => context.sample(
  en: 'Changes reach everyone in the home as soon as you save.',
  es: 'Los cambios llegan a toda la casa en cuanto los guardes.',
);

String _backLabel(BuildContext context) =>
    context.sample(en: 'Back', es: 'Atrás');

String _submitLabel(BuildContext context) =>
    context.sample(en: 'Save changes', es: 'Guardar cambios');

String _savingLabel(BuildContext context) =>
    context.sample(en: 'Saving', es: 'Guardando');

Widget _nameField(
  BuildContext context,
  TextEditingController controller, {
  String? error,
}) => AppTextField(
  key: const Key('sample.name'),
  label: context.sample(en: 'Home name', es: 'Nombre de la casa'),
  controller: controller,
  helperText: context.sample(
    en: 'It titles every notification of the home.',
    es: 'Titula cada notificación de la casa.',
  ),
  errorText: error,
  textInputAction: TextInputAction.done,
);

Widget _zoneField(BuildContext context, TextEditingController controller) =>
    AppTextField(
      key: const Key('sample.zone'),
      label: context.sample(en: 'Time zone', es: 'Zona horaria'),
      controller: controller,
      helperText: context.sample(
        en: 'It cannot be changed yet.',
        es: 'Todavía no se puede cambiar.',
      ),
      readOnly: true,
    );

/// The first [count] quiet actions of the sample: the first two are what a
/// person renaming the home may want, the third is the way out.
List<FormSecondaryAction> _secondaryActions(
  BuildContext context,
  int count, {
  List<FormSecondaryVariant> variants = const [],
}) {
  FormSecondaryVariant variantAt(int index) =>
      index < variants.length ? variants[index] : FormSecondaryVariant.ghost;
  final all = [
    FormSecondaryAction(
      id: 'undo',
      variant: variantAt(0),
      label: context.sample(en: 'Undo changes', es: 'Deshacer cambios'),
      onPressed: _noop,
    ),
    FormSecondaryAction(
      id: 'zone',
      variant: variantAt(1),
      label: context.sample(
        en: 'Why is the time zone fixed?',
        es: '¿Por qué la zona horaria es fija?',
      ),
      onPressed: _noop,
    ),
    FormSecondaryAction(
      id: 'help',
      variant: variantAt(2),
      label: context.sample(en: 'Contact support', es: 'Contactar con soporte'),
      onPressed: null,
    ),
  ];
  return all.take(count).toList();
}

Widget _sample(
  BuildContext context, {
  required String name,
  required VoidCallback? onSubmit,
  required bool submitting,
  String? error,
  String? submitLabel,
  bool hasBack = true,
  int secondaryCount = 0,
  AppFormSubmitVariant submitVariant = AppFormSubmitVariant.primary,
  String? intro,
  List<FormSecondaryVariant> secondaryVariants = const [],
}) {
  return TextControllerHost(
    text: name,
    builder: (context, nameController) => TextControllerHost(
      text: 'Europe/Madrid',
      builder: (context, zoneController) => AppFormPage(
        title: _title(context),
        backLabel: hasBack ? _backLabel(context) : null,
        onBack: hasBack ? _noop : null,
        fields: [
          _nameField(context, nameController, error: error),
          _zoneField(context, zoneController),
        ],
        intro: intro,
        secondaryActions: _secondaryActions(
          context,
          secondaryCount,
          variants: secondaryVariants,
        ),
        submitLabel: submitLabel ?? _submitLabel(context),
        submitVariant: submitVariant,
        onSubmit: onSubmit,
        submitting: submitting,
        submittingLabel: _savingLabel(context),
      ),
    ),
  );
}

/// The code step of a flow, the root of it: the person has asked for a code,
/// so "Enter code" is the pinned submit and "Send again", the action the page
/// had before, is a secondary one under the card.
Widget _codeSample(BuildContext context) {
  return TextControllerHost(
    text: '',
    builder: (context, controller) => AppFormPage(
      title: context.sample(en: 'Confirm your email', es: 'Confirma tu correo'),
      intro: context.sample(
        en: 'We sent a six-digit code to ana@example.com.',
        es: 'Enviamos un código de seis dígitos a ana@example.com.',
      ),
      fields: [
        AppTextField(
          key: const Key('sample.code'),
          label: context.sample(en: 'Code', es: 'Código'),
          controller: controller,
          textInputAction: TextInputAction.done,
        ),
      ],
      secondaryActions: [
        FormSecondaryAction(
          id: 'again',
          label: context.sample(en: 'Send again', es: 'Enviar de nuevo'),
          onPressed: _noop,
          variant: FormSecondaryVariant.secondary,
        ),
      ],
      submitLabel: context.sample(en: 'Enter code', es: 'Introducir código'),
      onSubmit: _noop,
    ),
  );
}

/// Every prop of [AppFormPage] as a knob: the title and the back label, how
/// many fields fill the slot (the name and the time zone of the sample, then
/// up to eight more), the error under the name (empty draws none), the submit
/// label, whether the button is enabled (null `onSubmit` otherwise), its
/// variant, whether the form is submitting and what is spoken then, whether
/// there is a back button (off leaves `backLabel` and `onBack` null), how many
/// quiet actions go under the card (the third is disabled) and how they look,
/// the intro above the fields (empty draws none) and whether the page paints
/// its own Air. The callbacks are plumbing: the story owns them. A
/// title or a label must not be empty, so an empty one falls back to the
/// sample.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      String text(String label, String initial) {
        final typed = context.textKnob(
          label,
          initial,
          description:
              'Must not be empty: an empty one falls back to the sample',
        );
        return typed.isEmpty ? initial : typed;
      }

      final title = text('title', _title(context));
      final backLabel = text('backLabel', _backLabel(context));
      final fieldCount = context.knobs.int
          .slider(
            label: 'fields',
            description:
                'How many fields fill the slot: the name, the time zone, then '
                'extra ones. Enough make the form scroll',
            initialValue: 2,
            min: 1,
            max: _maxFields + 2,
            divisions: _maxFields + 1,
          )
          .clamp(1, _maxFields + 2);
      final nameError = context.textKnobOrNull(
        'nameError',
        null,
        description: 'The error under the name field. Empty or null draws none',
      );
      final hasBack = context.knobs.boolean(
        label: 'hasBack',
        description: 'Off leaves the back button out, and backLabel is unused',
        initialValue: true,
      );
      final secondaryCount = context.knobs.int
          .slider(
            label: 'secondaryActions',
            description: 'How many quiet actions go under the card',
            max: _maxSecondary,
            divisions: _maxSecondary,
          )
          .clamp(0, _maxSecondary);
      final secondaryVariant = context.enumKnob(
        'secondaryVariant',
        FormSecondaryVariant.values,
        initial: FormSecondaryVariant.ghost,
        description: 'How every quiet action under the card looks',
      );
      final intro = context.textKnobOrNull(
        'intro',
        null,
        description: 'Text above the fields. Empty or null draws none',
      );
      final submitLabel = text('submitLabel', _submitLabel(context));
      final submitVariant = context.enumKnob(
        'submitVariant',
        AppFormSubmitVariant.values,
        initial: AppFormSubmitVariant.primary,
        description: 'Danger is for destructive flows only',
      );
      final paintsGround = context.knobs.boolean(
        label: 'paintsGround',
        description: 'Off leaves the Air to the host, which paints its own',
        initialValue: true,
      );
      final enabled = context.knobs.boolean(
        label: 'submitEnabled',
        description: 'Off means a null onSubmit',
        initialValue: true,
      );
      final submitting = context.knobs.boolean(
        label: 'submitting',
        description: 'The button shows its spinner and ignores taps',
      );
      final submittingLabel = text('submittingLabel', _savingLabel(context));

      return FrozenMotion(
        child: _pageFrame(
          context,
          TextControllerHost(
            text: 'Calle Luna 12',
            builder: (context, nameController) => TextControllerHost(
              text: 'Europe/Madrid',
              builder: (context, zoneController) => AppFormPage(
                title: title,
                backLabel: hasBack ? backLabel : null,
                onBack: hasBack ? _noop : null,
                paintsGround: paintsGround,
                intro: intro == null || intro.isEmpty ? null : intro,
                secondaryActions: _secondaryActions(
                  context,
                  secondaryCount,
                  variants: List.filled(secondaryCount, secondaryVariant),
                ),
                submitVariant: submitVariant,
                fields: [
                  for (var i = 0; i < fieldCount; i++)
                    switch (i) {
                      0 => _nameField(
                        context,
                        nameController,
                        error: nameError == null || nameError.isEmpty
                            ? null
                            : nameError,
                      ),
                      1 => _zoneField(context, zoneController),
                      _ => TextControllerHost(
                        key: Key('sample.extra.$i'),
                        text: '',
                        builder: (context, controller) => AppTextField(
                          label: context.sample(
                            en: 'Extra field ${i - 1}',
                            es: 'Campo extra ${i - 1}',
                          ),
                          controller: controller,
                        ),
                      ),
                    },
                ],
                submitLabel: submitLabel,
                onSubmit: enabled ? _noop : null,
                submitting: submitting,
                submittingLabel: submittingLabel,
              ),
            ),
          ),
        ),
      );
    },
  );
}
