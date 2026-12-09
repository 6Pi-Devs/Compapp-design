import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Width of a tile in a story: a third of the 390 phone of the artboard, less
/// its 16 margins and the 8 gaps of the grid.
const double _tileWidth = 114;

/// One enabled and one disabled tile, a third of the artboard's grid wide.
WidgetbookComponent buildAppTypeTile() {
  return WidgetbookComponent(
    name: 'AppTypeTile',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'tile-default',
        builder: (context) => _frame(
          AppTypeTile(
            label: _washer(context),
            icon: AppIcons.washer,
            onTap: _noop,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'tile-disabled',
        builder: (context) => _frame(
          AppTypeTile(
            label: context.sample(en: 'Dishwasher', es: 'Lavavajillas'),
            icon: AppIcons.dishwasher,
            onTap: null,
          ),
        ),
      ),
    ],
  );
}

void _noop() {}

String _washer(BuildContext context) =>
    context.sample(en: 'Washing machine', es: 'Lavadora');

Widget _frame(Widget tile) => useCaseFrame(
  child: SizedBox(width: _tileWidth, child: tile),
);

/// Every prop of [AppTypeTile] as a knob; `enabled` off passes a null
/// `onTap`.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final label = context.textKnob('label', _washer(context));
      final icon = context.enumKnob(
        'icon',
        AppIcons.values,
        initial: AppIcons.washer,
      );
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'Off means a null onTap',
        initialValue: true,
      );
      return _frame(
        AppTypeTile(label: label, icon: icon, onTap: enabled ? _noop : null),
      );
    },
  );
}
