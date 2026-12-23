import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Room for the three rows of the fixed use case at a text scale of 2.0.
const double _listHeight = 264;

const int _rows = 3;
const int _maxRows = 6;

/// The rows each value of the knob starts with, numbered from 0.
final List<List<int>> _seeds = [
  for (var count = 0; count <= _maxRows; count++)
    List.generate(count, (i) => i),
];

/// The list at rest. The playground has the buttons that change it.
WidgetbookComponent buildAppListTransition() {
  return WidgetbookComponent(
    name: 'AppListTransition',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'list-rest',
        builder: (context) => barFrame(child: _list(_seeds[_rows])),
      ),
    ],
  );
}

Widget _list(List<int> rows) => SizedBox(
  height: _listHeight,
  child: CustomScrollView(
    primary: false,
    slivers: [
      AppListTransition<int>(
        items: rows,
        idOf: (row) => row,
        itemBuilder: (context, row) => _Row(row + 1),
      ),
    ],
  ),
);

/// A row with the gap under it inside, so the gap comes and goes with it.
class _Row extends StatelessWidget {
  const new(this.number);

  final int number;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppClay(
        shape: AppClayShape.row,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            context.sample(en: 'Task $number', es: 'Tarea $number'),
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ),
    );
  }
}

/// The knob says how many rows the list starts with; the buttons add one in
/// the second place, remove the second one and take the last one to the top.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final count = context.knobs.int
          .slider(
            label: 'items',
            description: 'How many rows it starts with',
            initialValue: _rows,
            min: 1,
            max: _maxRows,
            divisions: _maxRows - 1,
          )
          .clamp(1, _maxRows);
      return barFrame(
        child: SeededState<List<int>>(
          initial: _seeds[count],
          builder: (context, rows, onChanged) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              _Actions(rows: rows, onChanged: onChanged),
              _list(rows),
            ],
          ),
        ),
      );
    },
  );
}

class _Actions extends StatelessWidget {
  const new({required this.rows, required this.onChanged});

  final List<int> rows;
  final ValueChanged<List<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final second = rows.length < 2 ? 0 : 1;
    final next = rows.fold(-1, (last, row) => row > last ? row : last) + 1;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppButton(
          label: context.sample(en: 'Add', es: 'Añadir'),
          size: AppButtonSize.md,
          onPressed: () => onChanged([...rows]..insert(second, next)),
        ),
        AppButton(
          label: context.sample(en: 'Remove', es: 'Quitar'),
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.md,
          onPressed: rows.isEmpty
              ? null
              : () => onChanged([...rows]..removeAt(second)),
        ),
        AppButton(
          label: context.sample(en: 'Move', es: 'Mover'),
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.md,
          onPressed: rows.length < 2
              ? null
              : () => onChanged([rows.last, ...rows.take(rows.length - 1)]),
        ),
      ],
    );
  }
}
