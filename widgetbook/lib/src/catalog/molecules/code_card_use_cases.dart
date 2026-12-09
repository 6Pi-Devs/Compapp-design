import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

const _sampleCode = 'K7M4 QX2P';

/// Where the sheen band stands in the fixed use cases: frozen over the start
/// of the card, so the goldens show it and stay deterministic.
const _frozenSheen = AlwaysStoppedAnimation<double>(-0.35);

/// The ends of the sheen position, off the left and off the right edge.
const double _sheenMin = -1;
const double _sheenMax = 1;

/// Which artboard the card is drawn from: Onboarding has no regenerate
/// action, Account has one.
enum _Variant { $default, regenerate }

/// The card as it opens, after the code was copied, and with reduce motion
/// (a static foil, no sheen).
enum _State { $default, copied, static }

typedef _Texts = ({
  String label,
  String hint,
  String copy,
  String copied,
  String share,
  String regenerate,
});

_Texts _texts(BuildContext context) => (
  label: context.sample(en: 'Your personal code', es: 'Tu código personal'),
  hint: context.sample(
    en:
        'To join a home, give this code to whoever manages it. They use it '
        'to invite you.',
    es:
        'Para unirte a una casa, da este código a quien la gestiona. Lo usa '
        'para invitarte.',
  ),
  copy: context.sample(en: 'Copy code', es: 'Copiar código'),
  copied: context.sample(en: 'Copied', es: 'Copiado'),
  share: context.sample(en: 'Share code', es: 'Compartir código'),
  regenerate: context.sample(
    en: 'Generate a new code',
    es: 'Generar un código nuevo',
  ),
);

String _name(Enum value) => value.name.replaceAll(r'$', '');

/// One use case per artboard and state: the Onboarding card (default) and the
/// Account card (regenerate), as it opens, after the code was copied, and
/// under reduce motion. The sheen is frozen at one place in the first two
/// states; the static state has none. The playground runs the timed sweep.
WidgetbookComponent buildCodeCard() {
  return WidgetbookComponent(
    name: 'CodeCard',
    useCases: [
      _playground(),
      for (final variant in _Variant.values)
        for (final state in _State.values)
          WidgetbookUseCase(
            name: '${_name(variant)}-${_name(state)}',
            builder: (context) {
              final texts = _texts(context);
              final card = CodeCard(
                code: _sampleCode,
                label: texts.label,
                hint: texts.hint,
                copyLabel: texts.copy,
                copiedLabel: texts.copied,
                shareLabel: texts.share,
                copied: state == _State.copied,
                regenerateLabel: variant == _Variant.regenerate
                    ? texts.regenerate
                    : null,
                onRegenerate: () {},
                sheenPosition: state == _State.static ? null : _frozenSheen,
                onCopy: () {},
                onShare: () {},
              );
              return barFrame(
                child: state == _State.static
                    ? AppAccessibilityScope(reduceMotion: true, child: card)
                    : card,
              );
            },
          ),
    ],
  );
}

/// Every prop of [CodeCard] as a knob: the code, the title, the hint, the
/// three button labels, the copied state, the regenerate action and the sheen.
/// Copying stays interactive: a tap on the copy button turns the state on,
/// held by [SeededState]. The sheen sweeps on its timer until "sheenDriven"
/// is on; then "sheenPosition" stands it, as the gyroscope would. Editing any
/// knob rebuilds the preview from the knob values. The callbacks are plumbing:
/// the story owns them.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final sample = _texts(context);
      const fallback =
          'Must not be empty: an empty one falls back to the sample';
      final code = context.textKnob('code', _sampleCode, description: fallback);
      final label = context.textKnob(
        'label',
        sample.label,
        description: fallback,
      );
      final hint = context.textKnobOrNull(
        'hint',
        sample.hint,
        description: 'Null or empty leaves the hint out',
      );
      final copyLabel = context.textKnob(
        'copyLabel',
        sample.copy,
        description: fallback,
      );
      final copiedLabel = context.textKnob(
        'copiedLabel',
        sample.copied,
        description: fallback,
      );
      final shareLabel = context.textKnob(
        'shareLabel',
        sample.share,
        description: fallback,
      );
      final copied = context.knobs.boolean(
        label: 'copied',
        description: 'The app copied the code: the copy button says so',
      );
      final regenerateLabel = context.textKnobOrNull(
        'regenerateLabel',
        sample.regenerate,
        description: 'Null or empty leaves the action out, as on Onboarding',
      );
      final regenerateEnabled = context.knobs.boolean(
        label: 'regenerateEnabled',
        description: 'Off passes a null onRegenerate: the action is disabled',
        initialValue: true,
      );
      final sheenDriven = context.knobs.boolean(
        label: 'sheenDriven',
        description:
            'Off sweeps the sheen on its timer; on stands it at sheenPosition',
      );
      final rawSheen = context.knobs.double.slider(
        label: 'sheenPosition',
        description:
            '-1 off the left edge, 0 the middle, 1 off the right '
            'edge. Only with sheenDriven',
        min: _sheenMin,
        max: _sheenMax,
        precision: 2,
      );
      final sheen = rawSheen.isFinite
          ? rawSheen.clamp(_sheenMin, _sheenMax)
          : 0.0;

      return barFrame(
        child: SeededState<bool>(
          initial: copied,
          builder: (context, current, onChanged) => CodeCard(
            code: code.isEmpty ? _sampleCode : code,
            label: label.isEmpty ? sample.label : label,
            hint: hint == null || hint.isEmpty ? null : hint,
            copyLabel: copyLabel.isEmpty ? sample.copy : copyLabel,
            copiedLabel: copiedLabel.isEmpty ? sample.copied : copiedLabel,
            shareLabel: shareLabel.isEmpty ? sample.share : shareLabel,
            copied: current,
            regenerateLabel: regenerateLabel == null || regenerateLabel.isEmpty
                ? null
                : regenerateLabel,
            onRegenerate: regenerateEnabled ? () {} : null,
            sheenPosition: sheenDriven ? AlwaysStoppedAnimation(sheen) : null,
            onCopy: () => onChanged(true),
            onShare: () {},
          ),
        ),
      );
    },
  );
}
