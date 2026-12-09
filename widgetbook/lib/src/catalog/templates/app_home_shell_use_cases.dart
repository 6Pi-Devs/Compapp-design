import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The height of the shell in a use case: the shell fills the height it is
/// given, so a use case gives it a phone screen.
const _shellHeight = 720.0;

/// The tabs of the app, in the order of the nav bar. The id names the use
/// case and the manifest variant.
enum _Tab { home, things, tasks, calendar }

/// The states of every tab: the plain shell, and the shell with the unread
/// count on the bell and a count on Calendar.
const _states = [('default', false), ('badges', true)];

/// One use case per tab and state: the shell with the header and the body of
/// that tab. The home tab shows the home bar, the others the tab bar with the
/// round buttons of their screen; the body is a real organism or the molecules
/// of the board. The bodies follow the business rules: the house shows who is
/// home and what runs, the items are in use by one person at a time, a task
/// shows when it was last done and never who is behind, and the calendar is
/// informational.
WidgetbookComponent buildAppHomeShell() {
  return WidgetbookComponent(
    name: 'AppHomeShell',
    useCases: [
      _playground(),
      for (final tab in _Tab.values)
        for (final (state, badges) in _states)
          WidgetbookUseCase(
            name: '${tab.name}-$state',
            builder: (context) => FrozenMotion(
              child: _frame(
                context,
                AppHomeShell(
                  header: _header(context, tab, unread: badges ? 3 : 0),
                  destinations: _destinations(
                    context,
                    calendarBadge: badges ? 2 : 0,
                  ),
                  selectedIndex: tab.index,
                  onTabSelected: _ignore,
                  navigationLabel: _landmark(context),
                  body: _body(context, tab),
                ),
              ),
            ),
          ),
    ],
  );
}

void _noop() {}

/// The header of a tab: the home bar for the home tab, the tab bar, with the
/// round buttons of that screen, for the others.
AppTopBar _header(BuildContext context, _Tab tab, {required int unread}) =>
    switch (tab) {
      _Tab.home => AppTopBar.home(
        title: _title(context),
        subtitle: _subtitle(context, tab),
        activityLabel: _activityLabel(context, unread),
        unreadCount: unread,
        onActivity: _noop,
        me: _me(context),
        accountLabel: _accountLabel(context),
        onAccount: _noop,
        namesRoute: true,
      ),
      _ => AppTopBar.tab(
        title: _tabTitle(context, tab),
        subtitle: _subtitle(context, tab),
        actions: _actions(context, tab),
        namesRoute: true,
      ),
    };

String _tabTitle(BuildContext context, _Tab tab) => switch (tab) {
  _Tab.home => _title(context),
  _Tab.things => context.sample(en: 'Things', es: 'Cosas'),
  _Tab.tasks => context.sample(en: 'Tasks', es: 'Tareas'),
  _Tab.calendar => context.sample(en: 'Calendar', es: 'Calendario'),
};

/// The round buttons of a tab bar, at most three.
List<TopBarAction> _actions(BuildContext context, _Tab tab) {
  final history = TopBarAction(
    id: 'history',
    icon: AppIcons.history,
    semanticLabel: context.sample(en: 'History', es: 'Historial'),
    onPressed: _noop,
  );
  final archive = TopBarAction(
    id: 'archive',
    icon: AppIcons.archive,
    semanticLabel: context.sample(en: 'Archived', es: 'Archivadas'),
    onPressed: _noop,
  );
  TopBarAction add(String en, String es) => TopBarAction(
    id: 'add',
    icon: AppIcons.add,
    semanticLabel: context.sample(en: en, es: es),
    onPressed: _noop,
    primary: true,
  );
  return switch (tab) {
    _Tab.home => const [],
    _Tab.things => [history, add('Add an item', 'Añadir un objeto')],
    _Tab.tasks => [history, archive, add('Add a task', 'Añadir una tarea')],
    _Tab.calendar => [add('Add an event', 'Añadir un evento')],
  };
}

void _ignore(int index) {}

/// The shell on a phone screen, with a hairline so a golden shows where the
/// screen ends.
Widget _frame(BuildContext context, Widget shell) {
  return useCaseFrame(
    child: SizedBox(
      width: barStoryWidth,
      height: _shellHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: shell,
      ),
    ),
  );
}

String _title(BuildContext context) =>
    context.sample(en: 'Calle Luna 12', es: 'Calle Luna 12');

String _subtitle(BuildContext context, _Tab tab) => switch (tab) {
  _Tab.home => context.sample(
    en: 'Ana and Carlos are home',
    es: 'Ana y Carlos están en casa',
  ),
  _Tab.things => context.sample(
    en: 'The washer is in use',
    es: 'La lavadora está en uso',
  ),
  _Tab.tasks => context.sample(
    en: 'Last done, newest first',
    es: 'Lo último hecho, primero',
  ),
  _Tab.calendar => context.sample(en: 'This week', es: 'Esta semana'),
};

String _activityLabel(BuildContext context, int unread) => unread == 0
    ? context.sample(en: 'Activity', es: 'Actividad')
    : context.sample(
        en: 'Activity, $unread unread',
        es: 'Actividad, $unread sin leer',
      );

String _accountLabel(BuildContext context) =>
    context.sample(en: 'Your account', es: 'Tu cuenta');

String _landmark(BuildContext context) =>
    context.sample(en: 'Main', es: 'Principal');

MemberView _me(BuildContext context) => const MemberView(
  id: 'ana',
  name: 'Ana',
  initials: 'A',
  joinOrder: 0,
  semanticLabel: 'Ana',
  isYou: true,
  isAdmin: true,
);

List<NavDestinationView> _destinations(
  BuildContext context, {
  required int calendarBadge,
}) => [
  NavDestinationView(
    id: 'home',
    icon: AppIcons.floorplan,
    label: context.sample(en: 'Home', es: 'Casa'),
  ),
  NavDestinationView(
    id: 'things',
    icon: AppIcons.washer,
    label: context.sample(en: 'Things', es: 'Cosas'),
  ),
  NavDestinationView(
    id: 'tasks',
    icon: AppIcons.tasks,
    label: context.sample(en: 'Tasks', es: 'Tareas'),
  ),
  NavDestinationView(
    id: 'calendar',
    icon: AppIcons.calendar,
    label: context.sample(en: 'Calendar', es: 'Calendario'),
    badgeCount: calendarBadge,
    semanticLabel: calendarBadge == 0
        ? null
        : context.sample(
            en: 'Calendar, $calendarBadge new events',
            es: 'Calendario, $calendarBadge eventos nuevos',
          ),
  ),
];

/// The body of a tab, scrolling inside the room the shell leaves it. Its own
/// padding adds the bottom padding the shell gives it, so the content scrolls
/// fully above the floating nav bar.
Widget _body(BuildContext context, _Tab tab) {
  final content = switch (tab) {
    _Tab.home => _plan(context),
    _Tab.things => _things(context),
    _Tab.tasks => _tasks(context),
    _Tab.calendar => _week(context),
  };
  return Builder(
    key: Key('sample.body.${tab.name}'),
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md)
          .add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
      child: content,
    ),
  );
}

/// A flatmate at home.
MemberView _member(String id, String name, int joinOrder) => MemberView(
  id: id,
  name: name,
  initials: name[0],
  joinOrder: joinOrder,
  semanticLabel: name,
);

/// The home tab: the Glasshouse of the sample home, Ana in her bedroom,
/// Carlos in the bathroom, Luis away (his bedroom dark) and the washer running
/// in the kitchen. Nothing is selected.
Widget _plan(BuildContext context) {
  final ana = _member('ana', 'Ana', 0);
  final carlos = _member('carlos', 'Carlos', 1);
  final washer = context.sample(en: 'Washer', es: 'Lavadora');
  GlasshouseRoom room(
    String id,
    GlasshouseRoomKind kind,
    String name, {
    required String status,
    required String spoken,
    List<MemberView> occupants = const [],
    List<GlasshouseBeacon> beacons = const [],
  }) => GlasshouseRoom(
    room: RoomView(id: id, name: name),
    kind: kind,
    status: status,
    semanticLabel: '$name, $spoken',
    glow: occupants.isNotEmpty,
    occupants: occupants,
    beacons: beacons,
  );

  return Glasshouse(
    view: GlasshouseView(
      rooms: [
        room(
          'ana',
          GlasshouseRoomKind.bedroom,
          context.sample(en: "Ana's room", es: 'Cuarto de Ana'),
          status: context.sample(en: 'Ana · 3 h', es: 'Ana · 3 h'),
          spoken: context.sample(en: 'Ana is home', es: 'Ana está en casa'),
          occupants: [ana],
        ),
        room(
          'bathroom',
          GlasshouseRoomKind.bathroom,
          context.sample(en: 'Bathroom', es: 'Baño'),
          status: context.sample(en: 'Carlos · 12 min', es: 'Carlos · 12 min'),
          spoken: context.sample(
            en: 'occupied by Carlos, 12 minutes',
            es: 'ocupado por Carlos, 12 minutos',
          ),
          occupants: [carlos],
        ),
        room(
          'luis',
          GlasshouseRoomKind.bedroom,
          context.sample(en: "Luis's room", es: 'Cuarto de Luis'),
          status: context.sample(en: 'Away', es: 'Fuera'),
          spoken: context.sample(en: 'Luis is away', es: 'Luis está fuera'),
        ),
        room(
          'kitchen',
          GlasshouseRoomKind.kitchen,
          context.sample(en: 'Kitchen', es: 'Cocina'),
          status: context.sample(en: 'Free', es: 'Libre'),
          spoken: context.sample(
            en: 'free, $washer running',
            es: 'libre, $washer en marcha',
          ),
          beacons: [
            GlasshouseBeacon(
              item: ItemView(id: 'washer', name: washer, icon: AppIcons.washer),
              user: carlos,
              semanticLabel: context.sample(
                en: '$washer, Carlos, running',
                es: '$washer, Carlos, en marcha',
              ),
              progress: 0.6,
            ),
          ],
        ),
      ],
    ),
    freeLabel: context.sample(en: 'free', es: 'libre'),
    onSelect: _ignoreSelection,
    onAction: _ignoreId,
  );
}

void _ignoreSelection(String? id) {}

void _ignoreId(String id) {}

Widget _things(BuildContext context) {
  Widget beacon({
    required String id,
    required AppIcons icon,
    required String name,
    required ItemStatus status,
    required String statusText,
    required String spoken,
  }) => ItemBeacon(
    item: ItemView(id: id, name: name, icon: icon),
    status: status,
    statusLabel: statusText,
    semanticLabel: spoken,
    onTap: _noop,
  );

  return Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.md,
    children: [
      beacon(
        id: 'washer',
        icon: AppIcons.washer,
        name: context.sample(en: 'Washer', es: 'Lavadora'),
        status: ItemStatus.others,
        statusText: context.sample(en: '34 min', es: '34 min'),
        spoken: context.sample(
          en: 'Washer, in use by Carlos, 34 minutes',
          es: 'Lavadora, en uso por Carlos, 34 minutos',
        ),
      ),
      beacon(
        id: 'dryer',
        icon: AppIcons.dryer,
        name: context.sample(en: 'Dryer', es: 'Secadora'),
        status: ItemStatus.free,
        statusText: context.sample(en: 'Free', es: 'Libre'),
        spoken: context.sample(en: 'Dryer, free', es: 'Secadora, libre'),
      ),
      beacon(
        id: 'oven',
        icon: AppIcons.oven,
        name: context.sample(en: 'Oven', es: 'Horno'),
        status: ItemStatus.free,
        statusText: context.sample(en: 'Free', es: 'Libre'),
        spoken: context.sample(en: 'Oven, free', es: 'Horno, libre'),
      ),
    ],
  );
}

Widget _tasks(BuildContext context) {
  Widget row(String id, String title, int days, String when, String where) =>
      TaskRow(
        task: TaskView(id: id, title: title, ageDays: days),
        subtitle: '$when · $where',
        logAgainSemanticLabel: context.sample(
          en: 'Log $title again',
          es: 'Registrar de nuevo: $title',
        ),
        onLogAgain: _noop,
      );

  return Column(
    spacing: AppSpacing.sm,
    children: [
      row(
        'kitchen',
        context.sample(en: 'Clean the kitchen', es: 'Limpiar la cocina'),
        0,
        context.sample(en: 'Carlos · today', es: 'Carlos · hoy'),
        context.sample(en: 'Kitchen', es: 'Cocina'),
      ),
      row(
        'bins',
        context.sample(en: 'Take out the bins', es: 'Sacar la basura'),
        1,
        context.sample(en: 'Ana · yesterday', es: 'Ana · ayer'),
        context.sample(en: 'Hall', es: 'Pasillo'),
      ),
      row(
        'bathroom',
        context.sample(en: 'Clean the bathroom', es: 'Limpiar el baño'),
        9,
        context.sample(en: 'Luis · 9 days ago', es: 'Luis · hace 9 días'),
        context.sample(en: 'Bathroom', es: 'Baño'),
      ),
    ],
  );
}

String _date(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// The week of 2 to 8 November 2026, with today on Tuesday, an absence of Luis
/// and a visit.
Widget _week(BuildContext context) {
  final start = DateTime.utc(2026, 11, 2);
  final weekdays = [
    (
      context.sample(en: 'Mon', es: 'lun'),
      context.sample(en: 'Monday', es: 'lunes'),
    ),
    (
      context.sample(en: 'Tue', es: 'mar'),
      context.sample(en: 'Tuesday', es: 'martes'),
    ),
    (
      context.sample(en: 'Wed', es: 'mié'),
      context.sample(en: 'Wednesday', es: 'miércoles'),
    ),
    (
      context.sample(en: 'Thu', es: 'jue'),
      context.sample(en: 'Thursday', es: 'jueves'),
    ),
    (
      context.sample(en: 'Fri', es: 'vie'),
      context.sample(en: 'Friday', es: 'viernes'),
    ),
    (
      context.sample(en: 'Sat', es: 'sáb'),
      context.sample(en: 'Saturday', es: 'sábado'),
    ),
    (
      context.sample(en: 'Sun', es: 'dom'),
      context.sample(en: 'Sunday', es: 'domingo'),
    ),
  ];
  final days = [
    for (var i = 0; i < 7; i++)
      CalendarStripDay(
        date: _date(start.add(Duration(days: i))),
        weekday: weekdays[i].$1,
        dayNumber: '${2 + i}',
        semanticLabel: context.sample(
          en: '${weekdays[i].$2} ${2 + i} November${i == 1 ? ', today' : ''}',
          es: '${weekdays[i].$2} ${2 + i} de noviembre${i == 1 ? ', hoy' : ''}',
        ),
      ),
  ];
  final absence = context.sample(
    en: 'Luis away · until Fri',
    es: 'Luis fuera · hasta el vie',
  );
  final visit = context.sample(en: 'Visit', es: 'Visita');
  return CalendarStrip(
    view: CalendarStripView(
      days: days,
      today: days[1].date,
      events: [
        CalendarStripEvent(
          event: CalendarEventView(
            id: 'luis-away',
            kind: CalendarEventKind.absence,
            title: absence,
          ),
          startDate: days[0].date,
          endDate: days[4].date,
          semanticLabel: context.sample(
            en: 'Absence. $absence 6 Nov',
            es: 'Ausencia. $absence 6 nov',
          ),
        ),
        CalendarStripEvent(
          event: CalendarEventView(
            id: 'marta-visit',
            kind: CalendarEventKind.visit,
            title: visit,
          ),
          startDate: days[3].date,
          endDate: days[3].date,
          semanticLabel: context.sample(
            en: '$visit, Thu 5 Nov',
            es: '$visit, jue 5 nov',
          ),
        ),
      ],
    ),
    onDayTap: _ignoreId,
    onEventTap: _ignoreId,
  );
}

const _maxPlaygroundBadge = 150;

/// A tab bar holds at most three round buttons.
const _maxActions = 3;

/// Which header the shell hosts.
enum _HeaderForm { home, tab }

/// Every prop of [AppHomeShell] as a knob: the header form (the home bar or the
/// tab bar) with the fields each form reads, the spoken name of the landmark,
/// how many destinations the bar has (2 to 4, taken from a pool of four), the
/// selected one and the count on Calendar (a count is plain data of a
/// destination), and the body, which is the sample of the selected tab.
/// Tapping a destination still selects it: the selection is local state seeded
/// by the knob. The callbacks are plumbing: the story owns them. A title or a
/// label must not be empty, so an empty one falls back to the sample, and only
/// the knobs of the chosen form show an effect.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      String text(String label, String initial, String form) {
        final typed = context.textKnob(
          label,
          initial,
          description:
              '$form form. Must not be empty: an empty one falls back to the '
              'sample',
        );
        return typed.isEmpty ? initial : typed;
      }

      final form = context.enumKnob('header', _HeaderForm.values);
      final home = form == _HeaderForm.home;
      final title = text(
        'title',
        home ? _title(context) : _tabTitle(context, _Tab.things),
        'Both',
      );
      final subtitle = context.textKnobOrNull(
        'subtitle',
        _subtitle(context, home ? _Tab.home : _Tab.things),
        description:
            'Both forms. Second line of the bar. Empty or null draws '
            'none',
      );
      final unread = context.knobs.int
          .slider(
            label: 'unreadCount',
            description:
                'Home form. Count on the bell. 0 draws none, past 99 shows '
                '99+',
            max: _maxPlaygroundBadge,
            divisions: _maxPlaygroundBadge,
          )
          .clamp(0, _maxPlaygroundBadge);
      final activityLabel = text(
        'activityLabel',
        _activityLabel(context, unread),
        'Home',
      );
      final accountLabel = text('accountLabel', _accountLabel(context), 'Home');
      final actionCount = context.knobs.int
          .slider(
            label: 'actions',
            description: 'Tab form. How many round buttons, at most three',
            initialValue: 2,
            max: _maxActions,
            divisions: _maxActions,
          )
          .clamp(0, _maxActions);
      final navigationLabel = text(
        'navigationLabel',
        _landmark(context),
        'Both',
      );
      final count = context.knobs.int
          .slider(
            label: 'destinations',
            description: 'How many destinations the bar has',
            initialValue: 4,
            min: 2,
            max: AppNavBar.maxDestinations,
            divisions: AppNavBar.maxDestinations - 2,
          )
          .clamp(2, AppNavBar.maxDestinations);
      final selected = context.knobs.int
          .slider(
            label: 'selectedIndex',
            description:
                'Starts here, and a tap moves it. Past the last '
                'destination it stops at the last',
            max: AppNavBar.maxDestinations - 1,
            divisions: AppNavBar.maxDestinations - 1,
          )
          .clamp(0, count - 1);
      final calendarBadge = context.knobs.int
          .slider(
            label: 'calendarBadgeCount',
            description:
                'Count on the Calendar destination when it is in the bar. '
                '0 draws none',
            max: _maxPlaygroundBadge,
            divisions: _maxPlaygroundBadge,
          )
          .clamp(0, _maxPlaygroundBadge);
      final destinations = _destinations(
        context,
        calendarBadge: calendarBadge,
      ).take(count).toList();
      final shownSubtitle = subtitle == null || subtitle.isEmpty
          ? null
          : subtitle;
      final header = switch (form) {
        _HeaderForm.home => AppTopBar.home(
          title: title,
          subtitle: shownSubtitle,
          activityLabel: activityLabel,
          unreadCount: unread,
          onActivity: _noop,
          me: _me(context),
          accountLabel: accountLabel,
          onAccount: _noop,
          namesRoute: true,
        ),
        _HeaderForm.tab => AppTopBar.tab(
          title: title,
          subtitle: shownSubtitle,
          actions: _actions(context, _Tab.tasks).take(actionCount).toList(),
          namesRoute: true,
        ),
      };

      return FrozenMotion(
        child: _frame(
          context,
          SeededState<int>(
            initial: selected,
            builder: (context, value, onChanged) => AppHomeShell(
              header: header,
              destinations: destinations,
              selectedIndex: value,
              onTabSelected: onChanged,
              navigationLabel: navigationLabel,
              body: _body(
                context,
                _Tab.values.firstWhere(
                  (tab) => tab.name == destinations[value].id,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
