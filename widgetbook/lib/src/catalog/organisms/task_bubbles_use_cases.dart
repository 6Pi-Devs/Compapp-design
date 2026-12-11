import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// How many bubbles each variant shows.
enum _Variant { one, three, five }

/// Each state of the stories: as drawn, and under reduce motion.
enum _State { defaultState, reducedMotion }

/// The most days the playground lets a task wait: past fullSizeDays the
/// bubble stops growing.
const _maxDays = 30;

/// The playground's width range: narrower than the largest bubble shows the
/// fallback, wider than a phone shows a tablet column.
const double _minWidth = 120;
const double _maxWidth = 480;

/// How many days fewer each bubble after the first has waited in the
/// playground.
const _daysStep = 3;

/// A waiting task of the stories: an English and a Spanish name and how many
/// days it has waited.
typedef _Task = ({String id, String en, String es, int days});

const List<_Task> _tasks = [
  (id: 'bins', en: 'Take out the bins', es: 'Sacar la basura', days: 20),
  (id: 'bathroom', en: 'Clean the bathroom', es: 'Limpiar el baño', days: 10),
  (id: 'plants', en: 'Water the plants', es: 'Regar las plantas', days: 6),
  (id: 'oven', en: 'Clean the oven', es: 'Limpiar el horno', days: 3),
  (id: 'towels', en: 'Wash the towels', es: 'Lavar las toallas', days: 0),
];

const List<_Task> _longTasks = [
  (
    id: 'recycling',
    en: 'Take the recycling down and rinse the glass jars first',
    es: 'Bajar el reciclaje y enjuagar antes los botes de cristal',
    days: 18,
  ),
  (
    id: 'fridge',
    en: 'Empty the fridge and wipe every shelf and drawer',
    es: 'Vaciar la nevera y limpiar todas las baldas y cajones',
    days: 11,
  ),
  (
    id: 'windows',
    en: 'Clean the windows of the living room and the balcony',
    es: 'Limpiar las ventanas del salón y del balcón',
    days: 7,
  ),
  (
    id: 'hallway',
    en: 'Vacuum the hallway, the stairs and the entrance mat',
    es: 'Aspirar el pasillo, la escalera y el felpudo de la entrada',
    days: 4,
  ),
  (
    id: 'laundry',
    en: 'Fold the laundry that has been drying on the rack',
    es: 'Doblar la ropa que lleva días secándose en el tendedero',
    days: 1,
  ),
];

/// One story per number of bubbles and state, the five with long names and
/// three in Spanish. Each has a fixed width ([barStoryWidth]) and the packed
/// layout at rest; a tap pops a bubble for real, and as these stories keep
/// the task, it comes back once the pop ends. At text scale 2.0 every golden
/// shows the caption alone, the signal for the app's plain list.
WidgetbookComponent buildTaskBubbles() {
  return WidgetbookComponent(
    name: 'TaskBubbles',
    useCases: [
      _playground(),
      for (final variant in _Variant.values)
        for (final state in _State.values)
          WidgetbookUseCase(
            name: '${variant.name}-${_stateName(state)}',
            builder: (context) {
              final bubbles = barFrame(
                child: _bubbles(context, _tasks.take(_countOf(variant))),
              );
              return switch (state) {
                _State.defaultState => bubbles,
                _State.reducedMotion => AppAccessibilityScope(
                  reduceMotion: true,
                  child: bubbles,
                ),
              };
            },
          ),
      WidgetbookUseCase(
        name: 'five-long-names',
        builder: (context) => barFrame(child: _bubbles(context, _longTasks)),
      ),
      WidgetbookUseCase(
        name: 'three-spanish',
        builder: (context) =>
            barFrame(child: _bubbles(context, _tasks.take(3), spanish: true)),
      ),
    ],
  );
}

String _stateName(_State state) => switch (state) {
  _State.defaultState => 'default',
  _State.reducedMotion => 'reduced-motion',
};

int _countOf(_Variant variant) => switch (variant) {
  _Variant.one => 1,
  _Variant.three => 3,
  _Variant.five => 5,
};

/// The bubbles of [tasks] in English or Spanish, by the catalog's locale
/// unless [spanish].
Widget _bubbles(
  BuildContext context,
  Iterable<_Task> tasks, {
  bool spanish = false,
}) {
  String text({required String en, required String es}) =>
      spanish ? es : context.sample(en: en, es: es);
  return TaskBubbles(
    width: barStoryWidth,
    caption: text(en: _captionEn, es: _captionEs),
    items: [
      for (final task in tasks)
        _view(
          id: task.id,
          name: text(en: task.en, es: task.es),
          age: text(en: _ageEn(task.days), es: _ageEs(task.days)),
          waiting: text(en: 'waiting', es: 'esperando'),
          days: task.days,
        ),
    ],
    onPop: (_) {},
  );
}

TaskBubbleView _view({
  required String id,
  required String name,
  required String age,
  required String waiting,
  required int days,
}) => TaskBubbleView(
  id: id,
  name: name,
  ageLabel: age,
  semanticLabel: '$name, $waiting $age',
  daysWaiting: days,
);

const _captionEn =
    'Bigger bubbles have waited longer. Tap one when it is done.';
const _captionEs =
    'Las burbujas más grandes llevan más tiempo esperando. Toca una cuando '
    'esté hecha.';

String _ageEn(int days) => switch (days) {
  0 => 'today',
  1 => '1 day',
  _ => '$days days',
};

String _ageEs(int days) => switch (days) {
  0 => 'hoy',
  1 => '1 día',
  _ => '$days días',
};

/// Every prop of [TaskBubbles]: how many bubbles, how long the first one has
/// waited (each next one [_daysStep] days less), its name and age text, the
/// caption, the width, and whether a tap pops (onPop is set).
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final count = context.knobs.int
          .slider(
            label: 'count',
            description: 'How many bubbles, at most 5',
            initialValue: 3,
            min: 1,
            max: _tasks.length,
            divisions: _tasks.length - 1,
          )
          .clamp(1, _tasks.length);
      final days = context.knobs.int
          .slider(
            label: 'daysWaiting',
            description:
                'Days the first task has waited; the size stops growing at '
                '${TaskBubbles.fullSizeDays}. Each next one waited '
                '$_daysStep days less',
            initialValue: _tasks.first.days,
            max: _maxDays,
            divisions: _maxDays,
          )
          .clamp(0, _maxDays);
      final first = _tasks.first;
      final name = context.textKnob(
        'name',
        context.sample(en: first.en, es: first.es),
        description: 'The name of the first task, two lines at most',
      );
      final age = context.textKnob(
        'ageLabel',
        context.sample(en: _ageEn(first.days), es: _ageEs(first.days)),
        description: 'How long the first task has waited, in words',
      );
      final caption = context.textKnob(
        'caption',
        context.sample(en: _captionEn, es: _captionEs),
        description: 'What the size means; alone when the bubbles cannot fit',
      );
      final rawWidth = context.knobs.double.slider(
        label: 'width',
        description: 'The width of the box; under 190 the bubbles cannot fit',
        initialValue: barStoryWidth,
        min: _minWidth,
        max: _maxWidth,
        precision: 0,
      );
      final width = rawWidth.isFinite
          ? rawWidth.clamp(_minWidth, _maxWidth)
          : barStoryWidth;
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'A tap pops a bubble (onPop is set)',
        initialValue: true,
      );
      final waiting = context.sample(en: 'waiting', es: 'esperando');
      final tasks = [
        for (final (index, task) in _tasks.take(count).indexed)
          (
            id: task.id,
            en: task.en,
            es: task.es,
            days: (days - index * _daysStep).clamp(0, _maxDays),
          ),
      ];
      // The bubbles can be taller than the preview.
      return SingleChildScrollView(
        child: useCaseFrame(
          child: TaskBubbles(
            width: width,
            caption: caption,
            items: [
              for (final (index, task) in tasks.indexed)
                if (index == 0)
                  _view(
                    id: task.id,
                    name: name.isEmpty ? first.en : name,
                    age: age,
                    waiting: waiting,
                    days: task.days,
                  )
                else
                  _view(
                    id: task.id,
                    name: context.sample(en: task.en, es: task.es),
                    age: context.sample(
                      en: _ageEn(task.days),
                      es: _ageEs(task.days),
                    ),
                    waiting: waiting,
                    days: task.days,
                  ),
            ],
            onPop: enabled ? (_) {} : null,
          ),
        ),
      );
    },
  );
}
