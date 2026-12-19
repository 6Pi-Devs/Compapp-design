import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Bounds of the playground slider: no rows to a screenful.
const int _maxRows = 8;

/// The skeleton of the shopping page with the shimmer frozen at its first
/// frame (tickers off) and the reduce motion fallback, a fixed fill. The
/// playground runs the real shimmer.
WidgetbookComponent buildShoppingListSkeleton() {
  return WidgetbookComponent(
    name: 'ShoppingListSkeleton',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'list-shimmer',
        builder: (context) =>
            TickerMode(enabled: false, child: _story(context)),
      ),
      WidgetbookUseCase(
        name: 'list-reduced',
        builder: (context) =>
            AppAccessibilityScope(reduceMotion: true, child: _story(context)),
      ),
    ],
  );
}

String _label(BuildContext context) =>
    context.sample(en: 'Loading the list', es: 'Cargando la lista');

Widget _story(
  BuildContext context, {
  String? label,
  int rows = ShoppingListSkeleton.defaultRows,
}) => barFrame(
  child: ShoppingListSkeleton(label: label ?? _label(context), rows: rows),
);

/// Every prop of [ShoppingListSkeleton] as a knob: the spoken label and how
/// many rows it draws.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final sample = _label(context);
      final typed = context.textKnob(
        'label',
        sample,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final rows = context.knobs.int
          .slider(
            label: 'rows',
            description: 'How many entry rows the skeleton draws',
            initialValue: ShoppingListSkeleton.defaultRows,
            max: _maxRows,
            divisions: _maxRows,
          )
          .clamp(0, _maxRows);
      return SingleChildScrollView(
        child: _story(
          context,
          label: typed.isEmpty ? sample : typed,
          rows: rows,
        ),
      );
    },
  );
}
