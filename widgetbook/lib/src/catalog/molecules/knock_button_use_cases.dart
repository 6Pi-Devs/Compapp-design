import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_glass_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

const _ringDivisions = 20;

/// The ring and the texts of the board's wait: 11 of 15 minutes left.
const _boardRemaining = 0.73;

KnockCooldown _boardCooldown(BuildContext context) => KnockCooldown(
  remaining: _boardRemaining,
  label: context.sample(en: 'Asked', es: 'Preguntado'),
  remainingLabel: context.sample(en: '11 min', es: '11 min'),
  semanticLabel: context.sample(
    en: "Asked who's home. You can ask again in 11 minutes",
    es:
        'Preguntaste quién está en casa. '
        'Puedes volver a preguntar en 11 minutos',
  ),
);

/// One use case per state: ready, waiting with 11 minutes left, and the Clay
/// its Glass becomes with reduce transparency, each over the four Air lights.
/// The ring does not move, so no motion is frozen.
WidgetbookComponent buildKnockButton() {
  return WidgetbookComponent(
    name: 'KnockButton',
    useCases: [
      _playground(),
      _fixed('button-ready'),
      _fixed('button-cooldown', waiting: true),
      _fixed(
        'button-${GlassLook.reduceTransparency.storyName}',
        look: GlassLook.reduceTransparency,
      ),
    ],
  );
}

WidgetbookUseCase _fixed(
  String name, {
  bool waiting = false,
  GlassLook look = GlassLook.glass,
}) {
  return WidgetbookUseCase(
    name: name,
    builder: (context) => _onAir(
      look.wrap(
        KnockButton(
          label: context.sample(en: "Who's home?", es: '¿Quién está?'),
          onKnock: () {},
          cooldown: waiting ? _boardCooldown(context) : null,
        ),
      ),
    ),
  );
}

/// [button] at the start of a strip of the four Air lights.
Widget _onAir(Widget button) => barFrame(
  child: AirLightsBackdrop(
    child: Align(alignment: AlignmentDirectional.centerStart, child: button),
  ),
);

/// Every prop of [KnockButton] as a knob: the label and the wait, which is
/// off while the home can be asked. The wait takes the share left, its label,
/// the time left and the spoken sentence. The callback is plumbing: the story
/// owns it.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final sampleLabel = context.sample(en: "Who's home?", es: '¿Quién está?');
      final label = context.textKnob(
        'label',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final waiting = context.knobs.boolean(
        label: 'cooldown',
        description: 'The home was asked a short time ago: wait',
      );
      final rawRemaining = context.knobs.double.slider(
        label: 'remaining',
        description: 'The share of the wait that is left',
        initialValue: _boardRemaining,
        max: 1,
        divisions: _ringDivisions,
        precision: 2,
      );
      final board = _boardCooldown(context);
      final cooldownLabel = context.textKnob(
        'cooldownLabel',
        board.label,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final remainingLabel = context.textKnob(
        'remainingLabel',
        board.remainingLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final floating = context.knobs.boolean(
        label: 'floating',
        description: 'Glass over Air; off is Clay, for a card or a list',
        initialValue: true,
      );
      final semanticLabel = context.textKnob(
        'cooldownSemanticLabel',
        board.semanticLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );

      return _onAir(
        KnockButton(
          label: label.isEmpty ? sampleLabel : label,
          onKnock: () {},
          floating: floating,
          cooldown: waiting
              ? KnockCooldown(
                  remaining: rawRemaining.isNaN ? 0 : rawRemaining,
                  label: cooldownLabel.isEmpty ? board.label : cooldownLabel,
                  remainingLabel: remainingLabel.isEmpty
                      ? board.remainingLabel
                      : remainingLabel,
                  semanticLabel: semanticLabel.isEmpty
                      ? board.semanticLabel
                      : semanticLabel,
                )
              : null,
        ),
      );
    },
  );
}
