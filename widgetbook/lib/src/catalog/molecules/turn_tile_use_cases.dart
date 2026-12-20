import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Width of the tile, a phone column.
const _tileWidth = 320.0;

/// The turns of the day lens: one on time, one late (the late line in place
/// of whose turn it is), one with a long name that wraps and one nobody holds.
WidgetbookComponent buildTurnTile() {
  return WidgetbookComponent(
    name: 'TurnTile',
    useCases: [
      _playground(),
      _fixed(
        'turn-default',
        (context) => TurnTile(
          turn: TurnView(
            id: 'kitchen',
            title: context.sample(en: 'Kitchen', es: 'Cocina'),
            assigneeLine: context.sample(
              en: "Irene's turn",
              es: 'Turno de Irene',
            ),
          ),
          semanticLabel: context.sample(
            en: "Cleaning turn, kitchen, Irene's turn",
            es: 'Turno de limpieza, cocina, turno de Irene',
          ),
        ),
      ),
      _fixed(
        'turn-late',
        (context) => TurnTile(
          turn: TurnView(
            id: 'bathroom',
            title: context.sample(en: 'Bathroom', es: 'Baño'),
            assigneeLine: context.sample(
              en: "Luis's turn",
              es: 'Turno de Luis',
            ),
            lateLabel: context.sample(
              en: 'Late since Monday',
              es: 'Con retraso desde el lunes',
            ),
          ),
          semanticLabel: context.sample(
            en: 'Cleaning turn, bathroom, late since Monday',
            es: 'Turno de limpieza, baño, con retraso desde el lunes',
          ),
        ),
      ),
      _fixed(
        'turn-long-name',
        (context) => TurnTile(
          turn: TurnView(
            id: 'upstairs',
            title: context.sample(
              en: 'Kitchen, bathroom and the upstairs hallway',
              es: 'Cocina, baño y el pasillo de la planta de arriba',
            ),
            assigneeLine: context.sample(
              en: "María de los Ángeles's turn",
              es: 'Turno de María de los Ángeles',
            ),
          ),
          semanticLabel: context.sample(
            en:
                'Cleaning turn, kitchen, bathroom and the upstairs hallway, '
                "María de los Ángeles's turn",
            es:
                'Turno de limpieza, cocina, baño y el pasillo de la planta '
                'de arriba, turno de María de los Ángeles',
          ),
        ),
      ),
      _fixed(
        'turn-unassigned',
        (context) => TurnTile(
          turn: TurnView(
            id: 'living-room',
            title: context.sample(en: 'Living room', es: 'Salón'),
          ),
          semanticLabel: context.sample(
            en: 'Cleaning turn, living room',
            es: 'Turno de limpieza, salón',
          ),
        ),
      ),
    ],
  );
}

WidgetbookUseCase _fixed(
  String name,
  Widget Function(BuildContext context) tile,
) {
  return WidgetbookUseCase(
    name: name,
    builder: (context) => useCaseFrame(
      child: SizedBox(width: _tileWidth, child: tile(context)),
    ),
  );
}

/// Every prop of [TurnTile] as a knob: the turn (its title, the assignee line
/// and the late label, which makes it late) and the spoken label.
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
      final assignee = context.textKnobOrNull(
        'assigneeLine',
        context.sample(en: "Irene's turn", es: 'Turno de Irene'),
        description: 'The line under the title; a late label replaces it',
      );
      final lateLabel = context.textKnobOrNull(
        'lateLabel',
        null,
        description: 'Set, the turn is late',
      );
      final sampleLabel = context.sample(
        en: "Cleaning turn, kitchen, Irene's turn",
        es: 'Turno de limpieza, cocina, turno de Irene',
      );
      final typedLabel = context.textKnob(
        'semanticLabel',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );

      return useCaseFrame(
        child: SizedBox(
          width: _tileWidth,
          child: TurnTile(
            turn: TurnView(
              id: 'playground',
              title: typedTitle.isEmpty ? sampleTitle : typedTitle,
              assigneeLine: assignee == '' ? null : assignee,
              lateLabel: lateLabel == '' ? null : lateLabel,
            ),
            semanticLabel: typedLabel.isEmpty ? sampleLabel : typedLabel,
          ),
        ),
      );
    },
  );
}
