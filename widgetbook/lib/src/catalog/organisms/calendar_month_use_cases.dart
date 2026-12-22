import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The month a story shows: December 2026 (five weeks from a Monday, as on
/// the artboard) or November 2026 (six weeks from a Monday).
enum _Month {
  december(12),
  november(11);

  new(this.number);

  final int number;
}

/// The first day of the week, which the app picks from the locale.
enum _WeekStart {
  monday(DateTime.monday),
  sunday(DateTime.sunday);

  new(this.weekday);

  final int weekday;
}

/// The states of the grid.
enum _MonthState {
  defaultState('default'),
  selectedDay('selected-day'),
  sixWeeks('six-weeks'),
  sundayStart('sunday-start'),
  untitled('untitled'),
  crowded('crowded'),
  turns('turns'),
  turnsSelected('turns-selected');

  new(this.id);

  final String id;
}

/// Today in the stories: Friday 4 December 2026, as on the artboard.
final _today = DateTime.utc(2026, 12, 4);

/// The selected day of the selected story: Saturday 12 December 2026.
final _selected = DateTime.utc(2026, 12, 12);

/// The days of the month with a cleaning turn in the turns stories: today on
/// its iris disc, Saturday 12 under two ribbons and Wednesday 16 over the dot
/// of the boiler check.
const _turnDays = {4, 12, 16};

/// One use case per state: December with its title, today and a few events
/// of every kind, the same with the lens on a day with two events, November
/// in six weeks (absences across week breaks), December with weeks that
/// start on Sunday, December without its title, and a crowded December
/// (overlapping absences, one-day absences, more absences than lanes and one
/// across a week), December with cleaning turns beside its ribbons and dots,
/// and the same with the lens on a day with a turn. Nothing moves, so no
/// motion is frozen.
WidgetbookComponent buildCalendarMonth() {
  return WidgetbookComponent(
    name: 'CalendarMonth',
    useCases: [
      _playground(),
      for (final state in _MonthState.values)
        WidgetbookUseCase(
          name: 'month-${state.id}',
          builder: (context) => barFrame(
            child: CalendarMonth(
              view: switch (state) {
                _MonthState.defaultState => _view(context),
                _MonthState.selectedDay => _view(context, selected: _selected),
                _MonthState.sixWeeks => _view(
                  context,
                  month: _Month.november,
                  today: DateTime.utc(2026, 11, 19),
                ),
                _MonthState.sundayStart => _view(
                  context,
                  weekStart: _WeekStart.sunday,
                ),
                _MonthState.untitled => _view(context, titled: false),
                _MonthState.crowded => _view(context, crowded: true),
                _MonthState.turns => _view(context, turnDays: _turnDays),
                _MonthState.turnsSelected => _view(
                  context,
                  selected: _selected,
                  turnDays: _turnDays,
                ),
              },
              onDayTap: _ignore,
              onPrevious: _nothing,
              onNext: _nothing,
            ),
          ),
        ),
    ],
  );
}

void _ignore(String value) {}

void _nothing() {}

String _date(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// The seven narrow weekdays, Monday first, in the sample language.
List<String> _narrowWeekdays(BuildContext context) =>
    context.sample(en: 'M T W T F S S', es: 'L M X J V S D').split(' ');

String _weekdayName(BuildContext context, int weekday) {
  const en = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const es = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];
  return context.sample(en: en[weekday - 1], es: es[weekday - 1]);
}

String _monthName(BuildContext context, int month) {
  const en = ['October', 'November', 'December', 'January'];
  const es = ['octubre', 'noviembre', 'diciembre', 'enero'];
  final index = month == 1 ? 3 : month - 10;
  return context.sample(en: en[index], es: es[index]);
}

/// The title of [month] over the grid, with the names of its buttons; each
/// text can be replaced.
CalendarMonthTitle _title(
  BuildContext context,
  _Month month, {
  String? title,
  String? subtitle = '2026',
  String? previousLabel,
  String? nextLabel,
}) {
  final name = _monthName(context, month.number);
  return CalendarMonthTitle(
    title: title ?? name[0].toUpperCase() + name.substring(1),
    subtitle: subtitle,
    previousLabel:
        previousLabel ??
        context.sample(en: 'Previous month', es: 'Mes anterior'),
    nextLabel:
        nextLabel ?? context.sample(en: 'Next month', es: 'Mes siguiente'),
  );
}

/// The join order of the members of the samples, which picks their light.
const _ana = 0;
const _carlos = 1;
const _marta = 2;
const _luis = 3;

/// A sample event: its kind, its first and last day, its title, and for an
/// absence the join order of the member away.
typedef _Event = ({
  CalendarEventKind kind,
  DateTime first,
  DateTime last,
  String title,
  int? joinOrder,
});

_Event _event(
  BuildContext context,
  CalendarEventKind kind,
  DateTime first,
  DateTime last, {
  required String en,
  required String es,
  int? joinOrder,
}) => (
  kind: kind,
  first: first,
  last: last,
  title: context.sample(en: en, es: es),
  joinOrder: joinOrder,
);

/// An absence of the member [joinOrder], named [en] or [es].
_Event _away(
  BuildContext context,
  int joinOrder,
  DateTime first,
  DateTime last, {
  required String en,
  required String es,
}) => _event(
  context,
  CalendarEventKind.absence,
  first,
  last,
  en: en,
  es: es,
  joinOrder: joinOrder,
);

/// The sample events of [month]: those of the artboard in December (Luis
/// away, a guest overnight, the boiler check, Marta away), a visit, and in
/// November the same kinds on other days.
List<_Event> _events(BuildContext context, _Month month) {
  DateTime at(int m, int d) => DateTime.utc(m == 1 ? 2027 : 2026, m, d);
  return switch (month) {
    _Month.december => [
      _away(
        context,
        _luis,
        at(12, 9),
        at(12, 13),
        en: 'Luis is away',
        es: 'Luis está fuera',
      ),
      _event(
        context,
        CalendarEventKind.overnight,
        at(12, 12),
        at(12, 13),
        en: 'Irene stays over',
        es: 'Irene se queda a dormir',
      ),
      _event(
        context,
        CalendarEventKind.other,
        at(12, 16),
        at(12, 16),
        en: 'Boiler check',
        es: 'Revisión de la caldera',
      ),
      _event(
        context,
        CalendarEventKind.visit,
        at(12, 19),
        at(12, 19),
        en: 'Visit, Marta’s parents',
        es: 'Visita, padres de Marta',
      ),
      _away(
        context,
        _marta,
        at(12, 24),
        at(12, 27),
        en: 'Marta is away',
        es: 'Marta está fuera',
      ),
    ],
    _Month.november => [
      _away(
        context,
        _ana,
        at(10, 30),
        at(11, 3),
        en: 'Ana is away',
        es: 'Ana está fuera',
      ),
      _event(
        context,
        CalendarEventKind.visit,
        at(11, 14),
        at(11, 14),
        en: 'Visit, Luis’s cousin',
        es: 'Visita, prima de Luis',
      ),
      _event(
        context,
        CalendarEventKind.overnight,
        at(11, 20),
        at(11, 21),
        en: 'Overnight guest',
        es: 'Invitado a dormir',
      ),
      _event(
        context,
        CalendarEventKind.other,
        at(11, 21),
        at(11, 21),
        en: 'Cleaning day',
        es: 'Día de limpieza',
      ),
      _away(
        context,
        _luis,
        at(11, 30),
        at(12, 2),
        en: 'Luis is away',
        es: 'Luis está fuera',
      ),
    ],
  };
}

/// The crowded December: Luis away Monday 7 to Wednesday 9, Ana on Tuesday 8
/// alone, Carlos Wednesday 9 to Friday 11 beside Luis, Marta on Thursday 10;
/// Luis, Ana and Carlos all away on the weekend of the 12th, so the third is
/// in a lane the band does not draw; Marta away from Thursday 17 to Tuesday
/// 22, across the week break.
List<_Event> _crowdedEvents(BuildContext context) {
  DateTime at(int d) => DateTime.utc(2026, 12, d);
  _Event away(int member, int first, int last) {
    const names = ['Ana', 'Carlos', 'Marta', 'Luis'];
    final name = names[member];
    return _away(
      context,
      member,
      at(first),
      at(last),
      en: '$name is away',
      es: '$name está fuera',
    );
  }

  return [
    away(_luis, 7, 9),
    away(_ana, 8, 8),
    away(_carlos, 9, 11),
    away(_marta, 10, 10),
    away(_luis, 12, 13),
    away(_ana, 12, 13),
    away(_carlos, 12, 13),
    away(_marta, 17, 22),
  ];
}

/// The ribbons of [events] over [dates] (whole weeks), as the app builds
/// them: each event clipped to every week it touches, put in the first lane
/// of that week where it overlaps no event placed before it, with a flat end
/// where it goes on into the week before or after.
List<CalendarMonthRibbon> _ribbons(List<String> dates, List<_Event> events) {
  final ribbons = <CalendarMonthRibbon>[];
  for (var week = 0; week < dates.length ~/ 7; week++) {
    final days = dates.sublist(week * 7, week * 7 + 7);
    final placed = <CalendarMonthRibbon>[];
    for (final event in events) {
      final first = _date(event.first);
      final last = _date(event.last);
      final covered = [
        for (var i = 0; i < 7; i++)
          if (days[i].compareTo(first) >= 0 && days[i].compareTo(last) <= 0) i,
      ];
      if (covered.isEmpty) continue;
      final start = covered.first;
      final end = covered.last;
      var lane = 0;
      while (placed.any(
        (r) => r.lane == lane && r.start <= end && start <= r.end,
      )) {
        lane++;
      }
      final ribbon = CalendarMonthRibbon(
        week: week,
        start: start,
        end: end,
        lane: lane,
        kind: event.kind,
        joinOrder: event.joinOrder,
        continuesBefore: first.compareTo(days.first) < 0,
        continuesAfter: last.compareTo(days.last) > 0,
      );
      placed.add(ribbon);
    }
    ribbons.addAll(placed);
  }
  return ribbons;
}

/// The whole weeks of [month] from [weekStart] with the first [events] of its
/// samples (or of the crowded sample when [crowded]), under its title unless
/// not [titled], with a cleaning turn on the [turnDays] of the month: each
/// day says whether it is today, how many events it has, what they are and
/// whose turn falls on it in its spoken label, and the ribbons are placed per
/// week, as the app builds them.
CalendarMonthView _view(
  BuildContext context, {
  _Month month = _Month.december,
  bool titled = true,
  CalendarMonthTitle? title,
  _WeekStart weekStart = _WeekStart.monday,
  DateTime? today,
  DateTime? selected,
  int? events,
  String? firstWeekday,
  bool hasToday = true,
  bool crowded = false,
  Set<int> turnDays = const {},
}) {
  final first = DateTime.utc(2026, month.number);
  final last = DateTime.utc(2026, month.number + 1, 0);
  final start = first.subtract(
    Duration(days: (first.weekday - weekStart.weekday) % 7),
  );
  final end = last.add(
    Duration(days: (weekStart.weekday - 1 - last.weekday) % 7),
  );
  final all = crowded ? _crowdedEvents(context) : _events(context, month);
  final shown = all.take(events ?? all.length).toList();
  final todayDate = hasToday ? _date(today ?? _today) : null;
  final days = <CalendarMonthDay>[];
  for (
    var day = start;
    !day.isAfter(end);
    day = day.add(const Duration(days: 1))
  ) {
    final date = _date(day);
    final covering = [
      for (final event in shown)
        if (!day.isBefore(event.first) && !day.isAfter(event.last)) event,
    ];
    final number = '${day.day}';
    final name = context.sample(
      en:
          '${_weekdayName(context, day.weekday)} $number '
          '${_monthName(context, day.month)}',
      es:
          '${_weekdayName(context, day.weekday)} $number de '
          '${_monthName(context, day.month)}',
    );
    final count = switch (covering.length) {
      0 => context.sample(en: 'no events', es: 'sin eventos'),
      1 => context.sample(en: '1 event', es: '1 evento'),
      final n => context.sample(en: '$n events', es: '$n eventos'),
    };
    final hasTurn = day.month == month.number && turnDays.contains(day.day);
    days.add(
      CalendarMonthDay(
        date: date,
        dayNumber: number,
        inMonth: day.month == month.number,
        hasTurn: hasTurn,
        semanticLabel: [
          [
            if (date == todayDate) context.sample(en: 'Today', es: 'Hoy'),
            name,
            count,
          ].join(', '),
          for (final event in covering) event.title,
          if (hasTurn)
            context.sample(
              en: "Cleaning turn, kitchen, Irene's turn",
              es: 'Turno de limpieza, cocina, turno de Irene',
            ),
        ].join('. '),
      ),
    );
  }
  final monday = _narrowWeekdays(context);
  final weekdays = [
    for (var i = 0; i < 7; i++) monday[(weekStart.weekday - 1 + i) % 7],
  ];
  return CalendarMonthView(
    weekdays: [firstWeekday ?? weekdays.first, ...weekdays.skip(1)],
    days: days,
    ribbons: _ribbons([for (final day in days) day.date], shown),
    today: todayDate,
    selected: selected == null ? null : _date(selected),
    title: titled ? title ?? _title(context, month) : null,
  );
}

/// Every prop of [CalendarMonth] as a knob: the month and the first day of
/// the week, which day is today and which is selected (as a day of the month,
/// 0 for none), whether the pool is the crowded sample (December only), how
/// many events of the pool it shows, whether some days have a cleaning
/// turn, the first label
/// of the header, whether the days take taps, and the title: whether it is
/// shown, its texts and whether its buttons take taps.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final month = context.enumKnob(
        'month',
        _Month.values,
        description: 'December takes five weeks from a Monday, November six',
      );
      final weekStart = context.enumKnob(
        'weekStart',
        _WeekStart.values,
        description: 'The first day of the week, which the app picks',
      );
      const lastDay = 30;
      final todayDay = context.knobs.int
          .slider(
            label: 'today',
            description: 'Which day of the month is today, 0 for none',
            initialValue: _today.day,
            max: lastDay,
            divisions: lastDay,
          )
          .clamp(0, lastDay);
      final selectedDay = context.knobs.int
          .slider(
            label: 'selected',
            description: 'Which day of the month is selected, 0 for none',
            max: lastDay,
            divisions: lastDay,
          )
          .clamp(0, lastDay);
      final crowded = context.knobs.boolean(
        label: 'crowded',
        description:
            'The crowded pool in December: overlapping absences, more '
            'than the lanes, one across a week',
      );
      final pool =
          (crowded && month == _Month.december
                  ? _crowdedEvents(context)
                  : _events(context, month))
              .length;
      final events = context.knobs.int
          .slider(
            label: 'events',
            description: 'How many events of the sample pool it shows',
            initialValue: pool,
            max: pool,
            divisions: pool,
          )
          .clamp(0, pool);
      final turns = context.knobs.boolean(
        label: 'turns',
        description: 'A cleaning turn on the 4th, the 12th and the 16th',
      );
      final firstWeekday = context.textKnob(
        'firstWeekday',
        _narrowWeekdays(context)[weekStart.weekday - 1],
        description: 'The first label of the header, empty falls back',
      );
      final enabled = context.knobs.boolean(
        label: 'enabled',
        description: 'Whether the days take taps (onDayTap is not null)',
        initialValue: true,
      );
      final titled = context.knobs.boolean(
        label: 'titled',
        description: 'Whether the view has a title (with the two buttons)',
        initialValue: true,
      );
      final sample = _title(context, month);
      final title = context.textKnob('title', sample.title);
      final subtitle = context.textKnobOrNull('subtitle', sample.subtitle);
      final previousLabel = context.textKnob(
        'previousLabel',
        sample.previousLabel,
      );
      final nextLabel = context.textKnob('nextLabel', sample.nextLabel);
      final buttonsEnabled = context.knobs.boolean(
        label: 'buttonsEnabled',
        description: 'Whether onPrevious and onNext are not null',
        initialValue: true,
      );
      String? orNull(String? text) =>
          text == null || text.isEmpty ? null : text;
      DateTime? dayOf(int day) =>
          day == 0 ? null : DateTime.utc(2026, month.number, day);
      // A playground can grow taller than the preview, and the organism is not
      // a scrollable: it scrolls as it would inside a screen.
      return SingleChildScrollView(
        child: barFrame(
          child: CalendarMonth(
            view: _view(
              context,
              month: month,
              weekStart: weekStart,
              today: dayOf(todayDay),
              hasToday: todayDay != 0,
              selected: dayOf(selectedDay),
              events: events,
              crowded: crowded && month == _Month.december,
              turnDays: turns ? _turnDays : const {},
              firstWeekday: firstWeekday.isEmpty ? null : firstWeekday,
              titled: titled,
              title: _title(
                context,
                month,
                title: orNull(title),
                subtitle: orNull(subtitle),
                previousLabel: orNull(previousLabel),
                nextLabel: orNull(nextLabel),
              ),
            ),
            onDayTap: enabled ? _ignore : null,
            onPrevious: buttonsEnabled ? _nothing : null,
            onNext: buttonsEnabled ? _nothing : null,
          ),
        ),
      );
    },
  );
}
