import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Widest a chip may grow in a story: a phone column. The chip takes the
/// width of its content up to it, and wraps its name past it.
const _maxWidth = 320.0;

const _marta = MemberView(
  id: 'marta',
  name: 'Marta',
  initials: 'M',
  joinOrder: 2,
  semanticLabel: 'Marta',
);

enum _RoomState { occupied, free, taken }

/// One use case per room state and selection of the chips under the house of
/// the Dashboard artboard: the bathroom in use by Marta, the free kitchen and
/// the kitchen taken with nobody drawn in it, each as it rests on Clay and as
/// the selected iris chip.
WidgetbookComponent buildRoomChip() {
  return WidgetbookComponent(
    name: 'RoomChip',
    useCases: [
      _playground(),
      for (final state in _RoomState.values)
        for (final selected in const [false, true])
          WidgetbookUseCase(
            name: '${state.name}-${selected ? 'selected' : 'default'}',
            builder: (context) => useCaseFrame(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: state == _RoomState.occupied
                    ? RoomChip(
                        room: RoomView(
                          id: 'bathroom',
                          name: context.sample(en: 'Bathroom', es: 'Baño'),
                        ),
                        icon: AppIcons.occupied,
                        occupant: _marta,
                        freeLabel: context.sample(en: 'free', es: 'libre'),
                        selected: selected,
                        semanticLabel: context.sample(
                          en: 'Bathroom, in use by Marta, 12 min',
                          es: 'Baño, en uso por Marta, 12 min',
                        ),
                        onTap: () {},
                      )
                    : RoomChip(
                        room: RoomView(
                          id: 'kitchen',
                          name: context.sample(en: 'Kitchen', es: 'Cocina'),
                        ),
                        icon: AppIcons.oven,
                        freeLabel: context.sample(en: 'free', es: 'libre'),
                        takenLabel: state == _RoomState.taken
                            ? context.sample(en: 'In use', es: 'En uso')
                            : null,
                        selected: selected,
                        semanticLabel: state == _RoomState.taken
                            ? context.sample(
                                en: 'Kitchen, in use by Marta',
                                es: 'Cocina, en uso por Marta',
                              )
                            : context.sample(
                                en: 'Kitchen, free. Tap to use it.',
                                es: 'Cocina, libre. Toca para usarla.',
                              ),
                        onTap: () {},
                      ),
              ),
            ),
          ),
    ],
  );
}

/// Every prop of [RoomChip] as a knob: the room name, its glyph (none for no
/// glyph), whether Marta is in it, the free word, the taken word, the
/// selection, whether it can be tapped and the spoken label. The id is fixed
/// and the callback is plumbing: the story owns them.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final name = context.textKnob(
        'name',
        context.sample(en: 'Kitchen', es: 'Cocina'),
      );
      final icon = context.enumKnobOrNull(
        'icon',
        AppIcons.values,
        initial: AppIcons.oven,
      );
      final occupied = context.knobs.boolean(
        label: 'occupant',
        description: "Marta's orb: she is in the room",
      );
      final freeLabel = context.textKnob(
        'freeLabel',
        context.sample(en: 'free', es: 'libre'),
      );
      final takenLabel = context.textKnobOrNull(
        'takenLabel',
        null,
        description: 'Shown instead of the free word when nobody is drawn',
      );
      final selected = context.knobs.boolean(label: 'selected');
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'Off: onTap is null and the chip is disabled',
        initialValue: true,
      );
      final sampleLabel = context.sample(
        en: 'Kitchen, free. Tap to use it.',
        es: 'Cocina, libre. Toca para usarla.',
      );
      final typedLabel = context.textKnob(
        'semanticLabel',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );

      return useCaseFrame(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: RoomChip(
            room: RoomView(id: 'playground', name: name),
            icon: icon,
            occupant: occupied ? _marta : null,
            freeLabel: freeLabel,
            takenLabel: takenLabel,
            selected: selected,
            semanticLabel: typedLabel.isEmpty ? sampleLabel : typedLabel,
            onTap: enabled ? () {} : null,
          ),
        ),
      );
    },
  );
}
