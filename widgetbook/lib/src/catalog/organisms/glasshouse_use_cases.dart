import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The most rooms of one kind the playground adds: five kinds of six make
/// the thirty rooms the API allows.
const _maxPerKind = 6;

/// The most rooms the playground has: every kind at its most.
const int _maxRooms = _maxPerKind * 5;

/// The most people and running items the playground puts in the house.
const _maxPeople = 8;
const _maxRunning = 4;

const GlasshouseRoomKind _bedroom = GlasshouseRoomKind.bedroom;
const GlasshouseRoomKind _bathroom = GlasshouseRoomKind.bathroom;
const GlasshouseRoomKind _kitchen = GlasshouseRoomKind.kitchen;
const GlasshouseRoomKind _livingRoom = GlasshouseRoomKind.livingRoom;
const GlasshouseRoomKind _other = GlasshouseRoomKind.other;

/// The flatmates of the stories, in join order. The fifth light wraps to the
/// first, so five people show every member light.
const List<(String, String)> _people = [
  ('ana', 'Ana'),
  ('carlos', 'Carlos'),
  ('marta', 'Marta'),
  ('luis', 'Luis'),
  ('sofia', 'Sofía'),
  ('teo', 'Teo'),
  ('vera', 'Vera'),
  ('zoe', 'Zoe'),
];

/// The things that run in the stories, in the order they start.
const List<(String, AppIcons)> _things = [
  ('washer', AppIcons.washer),
  ('oven', AppIcons.oven),
  ('dryer', AppIcons.dryer),
  ('dishwasher', AppIcons.dishwasher),
];

/// Who is in a room (by index into [_people]) and what runs in it.
typedef _Life = ({List<int> people, List<_Running> running});

/// A running thing of [_things], started by the person `by`, `progress` of
/// its way through, or `overdue`.
typedef _Running = ({int thing, int by, double? progress, bool overdue});

_Running _run(int thing, int by, {double? progress, bool overdue = false}) =>
    (thing: thing, by: by, progress: progress, overdue: overdue);

/// The homes of the stories: one room, four, the home of the Dashboard
/// artboard (three bedrooms, a bathroom, a kitchen and a living room), eight,
/// twelve (the most the house draws before it is crowded) and one room of
/// every kind, so each furniture preset is drawn. Each is shown with nobody
/// home and lived in:
///
/// - one room: one person;
/// - four rooms: three people in the living room and a running item;
/// - reference: the artboard, Ana and Carlos in their bedrooms, Marta in the
///   bathroom, the washer and the oven running in the kitchen;
/// - eight rooms: every member light (five people, the fifth wrapping to the
///   first light) and an overdue item;
/// - twelve rooms: a full house;
/// - every kind: a running item, an overdue one and one with no usual
///   duration, in a room people are in;
/// - crowded: thirteen rooms, one more than the house draws, so the house
///   collapses to the chips under the orbs of everyone in;
/// - collapsed: the reference home in the collapsed layout the app asks
///   for (its fallback with the Glasshouse flag off).
///
/// The stories stand on the phone of the artboard (390 by 844), so only the
/// text scale, the rooms or the collapsed variant collapse the house: at
/// text scale 2.0 every golden shows the collapsed layout.
///
/// Each is also shown lived in with one room selected (the bathroom with
/// Marta in it on the reference home, as on the artboard), with its outline
/// and its callout: a free room says "Free" and has the action "Use", an
/// occupied one says who is in and shows their orb. The stories keep
/// their selection in a [SeededState], so a tap on the house selects for
/// real in the catalog.
WidgetbookComponent buildGlasshouse() {
  return WidgetbookComponent(
    name: 'Glasshouse',
    useCases: [
      _playground(),
      ..._home(
        'one-room',
        selected: 0,
        [_bedroom],
        {
          0: (people: [0], running: []),
        },
      ),
      ..._home(
        'four-rooms',
        selected: 3,
        [_bedroom, _bedroom, _kitchen, _livingRoom],
        {
          2: (people: [], running: [_run(1, 1, progress: 0.4)]),
          3: (people: [0, 1, 2], running: []),
        },
      ),
      ..._home('reference', selected: 3, _reference, _referenceLife),
      ..._home(
        'eight-rooms',
        selected: 4,
        [
          _bedroom,
          _bedroom,
          _bedroom,
          _bedroom,
          _kitchen,
          _livingRoom,
          _bathroom,
          _other,
        ],
        {
          0: (people: [0], running: []),
          1: (people: [1], running: []),
          2: (people: [2], running: []),
          3: (people: [3], running: []),
          4: (people: [], running: [_run(0, 2, overdue: true)]),
          5: (people: [4], running: []),
        },
      ),
      ..._home(
        'twelve-rooms',
        selected: 6,
        [
          ...List.filled(6, _bedroom),
          _kitchen,
          _livingRoom,
          _bathroom,
          _bathroom,
          _other,
          _other,
        ],
        {
          0: (people: [0], running: []),
          2: (people: [1], running: []),
          5: (people: [2], running: []),
          6: (people: [3], running: [_run(1, 3, progress: 0.8)]),
          7: (people: [4, 5], running: []),
          8: (people: [], running: [_run(0, 5, progress: 0.2)]),
        },
      ),
      ..._home(
        'every-kind',
        selected: 2,
        [_bedroom, _bathroom, _kitchen, _livingRoom, _other],
        {
          0: (people: [0], running: []),
          2: (
            people: [1],
            running: [_run(1, 1, progress: 0.5), _run(3, 0, overdue: true)],
          ),
          4: (people: [], running: [_run(2, 1)]),
        },
      ),
      ..._home(
        'crowded',
        selected: 12,
        [
          ...List.filled(6, _bedroom),
          _kitchen,
          _livingRoom,
          _bathroom,
          _bathroom,
          _other,
          _other,
          _other,
        ],
        {
          0: (people: [0], running: []),
          2: (people: [1], running: []),
          6: (people: [3], running: [_run(1, 3, progress: 0.8)]),
          7: (people: [4, 5], running: []),
          12: (people: [2], running: []),
        },
      ),
      ..._home(
        'collapsed',
        selected: 3,
        collapsed: true,
        _reference,
        _referenceLife,
      ),
    ],
  );
}

/// The home of the Dashboard artboard: three bedrooms, a bathroom, a kitchen
/// and a living room.
const List<GlasshouseRoomKind> _reference = [
  _bedroom,
  _bedroom,
  _bedroom,
  _bathroom,
  _kitchen,
  _livingRoom,
];

/// The life of the artboard: Ana and Carlos in their bedrooms, Marta in the
/// bathroom, the washer and the oven running in the kitchen.
final Map<int, _Life> _referenceLife = {
  0: (people: [0], running: []),
  1: (people: [1], running: []),
  3: (people: [2], running: []),
  4: (
    people: [],
    running: [_run(0, 1, progress: 0.6), _run(1, 0, progress: 0.35)],
  ),
};

/// The three fixed use cases of a home of [kinds]: nobody home, lived in as
/// [life] says, room by index, and lived in with the room [selected]
/// selected. They are frozen: nothing floats or breathes, so the goldens
/// hold still.
List<WidgetbookUseCase> _home(
  String variant,
  List<GlasshouseRoomKind> kinds,
  Map<int, _Life> life, {
  required int selected,
  bool collapsed = false,
}) {
  // The phone goes outside FrozenMotion, which copies the MediaQuery it
  // finds: inside, the phone's copy would turn motion back on.
  Widget story(BuildContext context, Map<int, _Life> life, int? selected) =>
      _onPhone(
        context,
        FrozenMotion(
          child: _house(
            context,
            kinds,
            life,
            selected: selected,
            collapsed: collapsed,
          ),
        ),
      );
  return [
    WidgetbookUseCase(
      name: '$variant-nobody-home',
      builder: (context) => story(context, {}, null),
    ),
    WidgetbookUseCase(
      name: '$variant-lived-in',
      builder: (context) => story(context, life, null),
    ),
    WidgetbookUseCase(
      name: '$variant-selected',
      builder: (context) => story(context, life, selected),
    ),
  ];
}

/// The phone of the Dashboard artboard.
const Size _phone = Size(390, 844);

/// [child] on the phone of the artboard, whatever the size of the surface
/// it is drawn on: the house collapses on a short screen, and a golden or a
/// test surface is only as tall as the story.
Widget _onPhone(BuildContext context, Widget child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(size: _phone),
  child: child,
);

/// The house and its chips in a column of [barStoryWidth], which they fill,
/// with the room [selected] (by index) selected at first, or none. A tap
/// selects for real while [selectable]. [collapsed] asks for the collapsed
/// layout, [freeLabel] is the free word of the chips, and the action of the
/// callout ("Use", on a free room) is enabled while [actionEnabled].
Widget _house(
  BuildContext context,
  List<GlasshouseRoomKind> kinds,
  Map<int, _Life> life, {
  int? selected,
  bool selectable = true,
  bool collapsed = false,
  String? freeLabel,
  bool actionEnabled = true,
}) {
  final counts = <GlasshouseRoomKind, int>{};
  final rooms = [
    for (final (index, kind) in kinds.indexed)
      _room(
        context,
        _roomId(index),
        kind,
        counts[kind] = (counts[kind] ?? 0) + 1,
        life[index],
      ),
  ];
  return barFrame(
    child: SeededState<String?>(
      initial: selected == null || selected >= kinds.length
          ? null
          : _roomId(selected),
      builder: (context, selectedRoomId, onSelect) => Glasshouse(
        view: GlasshouseView(rooms: rooms, selectedRoomId: selectedRoomId),
        freeLabel: freeLabel ?? _free(context),
        onSelect: selectable ? onSelect : null,
        onAction: actionEnabled ? (_) {} : null,
        collapsed: collapsed,
      ),
    ),
  );
}

String _roomId(int index) => 'room-$index';

String _free(BuildContext context) => context.sample(en: 'free', es: 'libre');

/// The [number]th room of [kind], named as the app would, with [life] in it.
GlasshouseRoom _room(
  BuildContext context,
  String id,
  GlasshouseRoomKind kind,
  int number,
  _Life? life,
) {
  final name = switch (kind) {
    GlasshouseRoomKind.bedroom => context.sample(
      en: 'Bedroom $number',
      es: 'Dormitorio $number',
    ),
    GlasshouseRoomKind.bathroom => context.sample(
      en: 'Bathroom $number',
      es: 'Baño $number',
    ),
    GlasshouseRoomKind.kitchen => context.sample(
      en: 'Kitchen $number',
      es: 'Cocina $number',
    ),
    GlasshouseRoomKind.livingRoom => context.sample(
      en: 'Living room $number',
      es: 'Salón $number',
    ),
    GlasshouseRoomKind.other => context.sample(
      en: 'Study $number',
      es: 'Estudio $number',
    ),
  };
  final occupants = [
    for (final person in life?.people ?? const <int>[])
      _member(context, person),
  ];
  final beacons = [
    for (final running in life?.running ?? const <_Running>[])
      _beacon(context, running),
  ];
  final here = occupants.map((member) => member.name).join(', ');
  final state = occupants.isEmpty
      ? context.sample(en: 'free', es: 'libre')
      : context.sample(en: '$here here', es: '$here aquí');
  return GlasshouseRoom(
    room: RoomView(id: id, name: name),
    kind: kind,
    status: occupants.isEmpty
        ? context.sample(en: 'Free', es: 'Libre')
        : context.sample(en: '$here · 12 min', es: '$here · 12 min'),
    actionLabel: occupants.isEmpty
        ? context.sample(en: 'Use', es: 'Usar')
        : null,
    semanticLabel: [
      name,
      state,
      for (final beacon in beacons) beacon.semanticLabel,
    ].join(', '),
    glow: occupants.isNotEmpty,
    occupants: occupants,
    beacons: beacons,
  );
}

/// The [index]th flatmate, at home.
MemberView _member(BuildContext context, int index) {
  final (id, name) = _people[index % _people.length];
  return MemberView(
    id: id,
    name: name,
    initials: name.substring(0, 1),
    joinOrder: index,
    semanticLabel: context.sample(en: '$name, at home', es: '$name, en casa'),
  );
}

/// The beacon of [running].
GlasshouseBeacon _beacon(BuildContext context, _Running running) {
  final (id, icon) = _things[running.thing % _things.length];
  final name = switch (id) {
    'washer' => context.sample(en: 'Washer', es: 'Lavadora'),
    'oven' => context.sample(en: 'Oven', es: 'Horno'),
    'dryer' => context.sample(en: 'Dryer', es: 'Secadora'),
    _ => context.sample(en: 'Dishwasher', es: 'Lavavajillas'),
  };
  final user = _member(context, running.by);
  return GlasshouseBeacon(
    item: ItemView(id: id, name: name, icon: icon),
    user: user,
    semanticLabel: running.overdue
        ? context.sample(
            en: '$name, ${user.name}, 10 minutes over',
            es: '$name, ${user.name}, 10 minutos de más',
          )
        : context.sample(
            en: '$name, ${user.name}, running',
            es: '$name, ${user.name}, en marcha',
          ),
    progress: running.progress,
    overdue: running.overdue,
  );
}

/// Every prop of [Glasshouse]: its view, as how many rooms of each kind the
/// home has, in creation order bedrooms first, then who is in and what runs.
/// It starts as the home of the artboard with three people and two running
/// items, and moves for real: change a knob to see people arrive and leave.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      int count(String label, String description, int initial, int max) =>
          context.knobs.int
              .slider(
                label: label,
                description: description,
                initialValue: initial,
                max: max,
                divisions: max,
              )
              .clamp(0, max);
      final kinds = [
        ...List.filled(
          count('bedrooms', 'Bedrooms, in the back strip', 3, _maxPerKind),
          _bedroom,
        ),
        ...List.filled(
          count('bathrooms', 'Bathrooms, in the front strip', 1, _maxPerKind),
          _bathroom,
        ),
        ...List.filled(
          count('kitchens', 'Kitchens, in the front strip', 1, _maxPerKind),
          _kitchen,
        ),
        ...List.filled(
          count(
            'livingRooms',
            'Living rooms, in the front strip',
            1,
            _maxPerKind,
          ),
          _livingRoom,
        ),
        ...List.filled(
          count(
            'otherRooms',
            'Rooms of no known kind, in the front strip',
            0,
            _maxPerKind,
          ),
          _other,
        ),
      ];
      final people = count(
        'people',
        'People at home, one per room in creation order',
        3,
        _maxPeople,
      );
      final together = context.knobs.boolean(
        label: 'together',
        description: 'Everyone at home is in the first room',
      );
      final running = count(
        'running',
        'Running items, in the last room',
        2,
        _maxRunning,
      );
      final overdue = context.knobs.boolean(
        label: 'overdue',
        description: 'The first running item is overdue',
      );
      final selected = count(
        'selected',
        'The room selected at first, by creation order from 1; 0 is none',
        0,
        _maxRooms,
      );
      final selectable = context.knobs.boolean(
        label: 'selectable',
        description: 'A tap on the house selects a room (onSelect is set)',
        initialValue: true,
      );
      final freeLabel = context.textKnob(
        'freeLabel',
        _free(context),
        description: 'The word a chip shows when nobody is in the room',
      );
      final collapsed = context.knobs.boolean(
        label: 'collapsed',
        description: 'Show the collapsed layout: the chips under the orbs',
      );
      final actionEnabled = context.knobs.boolean(
        label: 'actionEnabled',
        description: 'The action of the callout works (onAction is set)',
        initialValue: true,
      );
      // The house and its chips can be taller than the preview.
      return SingleChildScrollView(
        child: _house(
          context,
          kinds,
          _lifeOf(
            kinds.length,
            people: people,
            together: together,
            running: running,
            overdue: overdue,
          ),
          selected: selected == 0 ? null : selected - 1,
          selectable: selectable,
          collapsed: collapsed,
          freeLabel: freeLabel,
          actionEnabled: actionEnabled,
        ),
      );
    },
  );
}

/// The life of the playground in a home of [rooms] rooms: [people] one per
/// room in creation order (or all in the first, [together]), and [running]
/// items in the last room, the first one [overdue].
Map<int, _Life> _lifeOf(
  int rooms, {
  required int people,
  required bool together,
  required int running,
  required bool overdue,
}) {
  if (rooms == 0) return {};
  final inRoom = <int, List<int>>{};
  for (var person = 0; person < people; person++) {
    (inRoom[together ? 0 : person % rooms] ??= []).add(person);
  }
  final last = rooms - 1;
  return {
    for (var room = 0; room < rooms; room++)
      room: (
        people: inRoom[room] ?? const [],
        running: [
          if (room == last)
            for (var thing = 0; thing < running; thing++)
              _run(
                thing,
                thing,
                progress: (thing + 1) / (_maxRunning + 1),
                overdue: overdue && thing == 0,
              ),
        ],
      ),
  };
}
