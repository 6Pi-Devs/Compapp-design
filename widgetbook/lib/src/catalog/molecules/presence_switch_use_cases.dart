import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_glass_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per side of the Molecules board (home selected and away
/// selected), the switch with no value yet, the disabled switch and the Clay
/// its Glass becomes with reduce transparency, each over the four Air lights.
/// The thumb moves on a spring, frozen here so the golden is deterministic.
WidgetbookComponent buildPresenceSwitch() {
  return WidgetbookComponent(
    name: 'PresenceSwitch',
    useCases: [
      _playground(),
      for (final side in Presence.values) _fixed('switch-${side.name}', side),
      _fixed('switch-unset', null),
      _fixed('switch-disabled', Presence.home, enabled: false),
      _fixed(
        'switch-${GlassLook.reduceTransparency.storyName}',
        Presence.home,
        look: GlassLook.reduceTransparency,
      ),
    ],
  );
}

WidgetbookUseCase _fixed(
  String name,
  Presence? side, {
  bool enabled = true,
  GlassLook look = GlassLook.glass,
}) {
  return WidgetbookUseCase(
    name: name,
    builder: (context) => barFrame(
      child: FrozenMotion(
        child: AirLightsBackdrop(
          child: look.wrap(
            PresenceSwitch(
              value: side,
              onChanged: enabled ? (_) {} : null,
              homeLabel: context.sample(en: "I'm home", es: 'Estoy en casa'),
              awayLabel: context.sample(en: "I'm away", es: 'Estoy fuera'),
              semanticLabel: context.sample(
                en: 'Your presence',
                es: 'Tu presencia',
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Every prop of [PresenceSwitch] as a knob: the selected side, an enabled
/// switch (off is a null callback), both labels and the spoken name of the
/// group. The switch stays interactive: choosing a
/// side drives local state, held by [SeededState]. Editing any knob rebuilds
/// the preview from the knob values. The callback is plumbing: the story owns
/// it.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final value = context.enumKnobOrNull(
        'value',
        Presence.values,
        initial: Presence.home,
        description: 'The selected side; none while it is not set',
      );
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'A null onChanged disables the switch',
        initialValue: true,
      );
      final sampleHome = context.sample(en: "I'm home", es: 'Estoy en casa');
      final sampleAway = context.sample(en: "I'm away", es: 'Estoy fuera');
      final sampleLabel = context.sample(
        en: 'Your presence',
        es: 'Tu presencia',
      );
      final homeLabel = context.textKnob(
        'homeLabel',
        sampleHome,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final awayLabel = context.textKnob(
        'awayLabel',
        sampleAway,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final typedLabel = context.textKnob(
        'semanticLabel',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );

      return barFrame(
        child: AirLightsBackdrop(
          child: SeededState<Presence?>(
            initial: value,
            builder: (context, current, onChanged) => PresenceSwitch(
              value: current,
              onChanged: enabled ? onChanged : null,
              homeLabel: homeLabel.isEmpty ? sampleHome : homeLabel,
              awayLabel: awayLabel.isEmpty ? sampleAway : awayLabel,
              semanticLabel: typedLabel.isEmpty ? sampleLabel : typedLabel,
            ),
          ),
        ),
      );
    },
  );
}
