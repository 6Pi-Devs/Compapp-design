import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per state of an entry of the shopping list: to buy, with a
/// quantity, bought, saving (the spinner frozen), disabled, and a long name
/// that wraps. Each row stands alone, so it is Clay. A row that is deleted
/// (by its button or a swipe) leaves the story, as the app drops it from its
/// list in the same frame.
WidgetbookComponent buildShoppingRow() {
  return WidgetbookComponent(
    name: 'ShoppingRow',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'row-default',
        builder: (context) => _story(context, _milk(context)),
      ),
      WidgetbookUseCase(
        name: 'row-quantity',
        builder: (context) => _story(context, _milk(context, quantity: true)),
      ),
      WidgetbookUseCase(
        name: 'row-ticked',
        builder: (context) =>
            _story(context, _milk(context, quantity: true, ticked: true)),
      ),
      WidgetbookUseCase(
        name: 'row-busy',
        builder: (context) => FrozenMotion(
          child: _story(context, _milk(context, quantity: true, busy: true)),
        ),
      ),
      WidgetbookUseCase(
        name: 'row-disabled',
        builder: (context) =>
            _story(context, _milk(context, quantity: true), enabled: false),
      ),
      WidgetbookUseCase(
        name: 'row-long-name',
        builder: (context) => _story(
          context,
          ShoppingEntryView(
            id: 'milk',
            name: context.sample(
              en: 'Semi-skimmed lactose-free milk, the usual blue brand',
              es: 'Leche semidesnatada sin lactosa, la azul de siempre',
            ),
            quantity: context.sample(
              en: '6 one-litre cartons',
              es: '6 bricks de un litro',
            ),
            addedBy: context.sample(
              en: 'Added by María de los Ángeles',
              es: 'Añadido por María de los Ángeles',
            ),
          ),
        ),
      ),
    ],
  );
}

ShoppingEntryView _milk(
  BuildContext context, {
  bool quantity = false,
  bool ticked = false,
  bool busy = false,
}) => ShoppingEntryView(
  id: 'milk',
  name: context.sample(en: 'Milk', es: 'Leche'),
  quantity: quantity ? context.sample(en: '2 litres', es: '2 litros') : null,
  addedBy: context.sample(en: 'Added by Ana', es: 'Añadido por Ana'),
  ticked: ticked,
  busy: busy,
);

String _tickLabel(BuildContext context) =>
    context.sample(en: 'Mark as bought', es: 'Marcar como comprado');

String _deleteLabel(BuildContext context) =>
    context.sample(en: 'Remove Milk', es: 'Quitar Leche');

String _busyLabel(BuildContext context) =>
    context.sample(en: 'Saving', es: 'Guardando');

Widget _story(
  BuildContext context,
  ShoppingEntryView entry, {
  bool enabled = true,
}) {
  return barFrame(
    child: _Removable(
      builder: (onDelete) => ShoppingRow(
        entry: entry,
        onToggle: enabled ? (_) {} : null,
        onDelete: onDelete,
        tickLabel: _tickLabel(context),
        deleteLabel: _deleteLabel(context),
        busyLabel: entry.busy ? _busyLabel(context) : null,
      ),
    ),
  );
}

/// Shows the row until it is deleted, as a list of the app drops it.
class _Removable extends StatelessWidget {
  const new({required this.builder});

  final Widget Function(VoidCallback onDelete) builder;

  @override
  Widget build(BuildContext context) {
    return SeededState<bool>(
      initial: true,
      builder: (context, shown, onChanged) =>
          shown ? builder(() => onChanged(false)) : const SizedBox.shrink(),
    );
  }
}

/// Every prop of [ShoppingRow] as a knob. The ticked knob is the initial
/// value: ticking then drives it (see [SeededState]). The callbacks are
/// plumbing: the story owns them, and a deleted row leaves until a knob
/// changes.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final sampleName = context.sample(en: 'Milk', es: 'Leche');
      final typedName = context.textKnob(
        'name',
        sampleName,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final quantity = context.textKnobOrNull(
        'quantity',
        context.sample(en: '2 litres', es: '2 litros'),
      );
      final addedBy = context.textKnob(
        'addedBy',
        context.sample(en: 'Added by Ana', es: 'Añadido por Ana'),
      );
      final ticked = context.knobs.boolean(label: 'ticked');
      final busy = context.knobs.boolean(label: 'busy');
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'A null onToggle disables the tick and the swipe',
        initialValue: true,
      );
      String nonEmpty(String label, String sample) {
        final typed = context.textKnob(
          label,
          sample,
          description:
              'Must not be empty: an empty one falls back to the '
              'sample',
        );
        return typed.isEmpty ? sample : typed;
      }

      final tickLabel = nonEmpty('tickLabel', _tickLabel(context));
      final deleteLabel = nonEmpty('deleteLabel', _deleteLabel(context));
      final busyLabel = nonEmpty('busyLabel', _busyLabel(context));

      return barFrame(
        child: _Removable(
          builder: (onDelete) => SeededState<bool>(
            initial: ticked,
            builder: (context, current, onChanged) => ShoppingRow(
              entry: ShoppingEntryView(
                id: 'playground',
                name: typedName.isEmpty ? sampleName : typedName,
                quantity: quantity,
                addedBy: addedBy,
                ticked: current,
                busy: busy,
              ),
              onToggle: enabled ? onChanged : null,
              onDelete: onDelete,
              tickLabel: tickLabel,
              deleteLabel: deleteLabel,
              busyLabel: busyLabel,
            ),
          ),
        ),
      );
    },
  );
}
