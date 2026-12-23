/// The stroke glyphs of `AppIcon`, drawn on a 24 px grid.
///
/// The name of each value is the glyph name on the canvas boards. [alert] is
/// on the Atoms board (the error mark of a text field) and on the Molecules
/// board (the error snackbar).
enum AppIcons {
  floorplan(
    'M6.5 3.5H17.5A3 3 0 0 1 20.5 6.5V17.5A3 3 0 0 1 17.5 20.5H6.5 '
    'A3 3 0 0 1 3.5 17.5V6.5A3 3 0 0 1 6.5 3.5ZM3.5 12h8V3.5 '
    'M11.5 12v8.5M15 12h5.5',
  ),
  washer(
    'M7.5 3H16.5A3 3 0 0 1 19.5 6V18A3 3 0 0 1 16.5 21H7.5 '
    'A3 3 0 0 1 4.5 18V6A3 3 0 0 1 7.5 3ZM16.5 13 '
    'A4.5 4.5 0 1 1 7.5 13A4.5 4.5 0 1 1 16.5 13ZM8 6.5h2',
  ),
  dryer(
    'M7.5 3H16.5A3 3 0 0 1 19.5 6V18A3 3 0 0 1 16.5 21H7.5 '
    'A3 3 0 0 1 4.5 18V6A3 3 0 0 1 7.5 3ZM16.5 13 '
    'A4.5 4.5 0 0 1 16.063 14.935M14.515 16.732 '
    'A4.5 4.5 0 0 1 12.666 17.45M10.311 17.171 '
    'A4.5 4.5 0 0 1 8.682 16.04M7.597 13.93 '
    'A4.5 4.5 0 0 1 7.625 11.947M8.768 9.869 '
    'A4.5 4.5 0 0 1 10.428 8.783M12.79 8.57 '
    'A4.5 4.5 0 0 1 14.618 9.34M16.115 11.179A4.5 4.5 0 0 1 16.5 13 '
    'M8 6.5h2',
  ),
  oven(
    'M6 4H18A2.5 2.5 0 0 1 20.5 6.5V17.5A2.5 2.5 0 0 1 18 20H6 '
    'A2.5 2.5 0 0 1 3.5 17.5V6.5A2.5 2.5 0 0 1 6 4ZM3.5 9h17M7 6.5 '
    'h.01M10 6.5h.01M8 12H16A1 1 0 0 1 17 13V16A1 1 0 0 1 16 17H8 '
    'A1 1 0 0 1 7 16V13A1 1 0 0 1 8 12Z',
  ),
  dishwasher(
    'M7 3H17A2.5 2.5 0 0 1 19.5 5.5V18.5A2.5 2.5 0 0 1 17 21H7 '
    'A2.5 2.5 0 0 1 4.5 18.5V5.5A2.5 2.5 0 0 1 7 3ZM4.5 7.5h15 '
    'M8 5.2h3M8 12h8M8 15.5h8',
  ),

  /// A tall two-door fridge with its handles (home setup item type).
  fridge(
    'M8 3H16A2.5 2.5 0 0 1 18.5 5.5V18.5A2.5 2.5 0 0 1 16 21H8 '
    'A2.5 2.5 0 0 1 5.5 18.5V5.5A2.5 2.5 0 0 1 8 3ZM5.5 10h13 '
    'M9 6.5v1.5M9 13v3',
  ),

  /// A microwave: the door beside its control dots (home setup item type).
  microwave(
    'M6 6H18A2.5 2.5 0 0 1 20.5 8.5V15.5A2.5 2.5 0 0 1 18 18H6 '
    'A2.5 2.5 0 0 1 3.5 15.5V8.5A2.5 2.5 0 0 1 6 6ZM14.5 6v12 '
    'M17.5 10h.01M17.5 14h.01',
  ),

  /// A hob seen from above with its four burners (home setup item type).
  hob(
    'M6.5 3.5H17.5A3 3 0 0 1 20.5 6.5V17.5A3 3 0 0 1 17.5 20.5H6.5 '
    'A3 3 0 0 1 3.5 17.5V6.5A3 3 0 0 1 6.5 3.5ZM10.5 8.5 '
    'A2 2 0 1 1 6.5 8.5A2 2 0 1 1 10.5 8.5ZM17.5 8.5 '
    'A2 2 0 1 1 13.5 8.5A2 2 0 1 1 17.5 8.5ZM10.5 15.5 '
    'A2 2 0 1 1 6.5 15.5A2 2 0 1 1 10.5 15.5ZM17.5 15.5 '
    'A2 2 0 1 1 13.5 15.5A2 2 0 1 1 17.5 15.5Z',
  ),

  /// An upright vacuum cleaner: handle, shaft and cleaning head (home setup
  /// item type).
  vacuum(
    'M18 3.5L12.5 15M15.5 3.5H19M6.5 15H14.5A2.5 2.5 0 0 1 17 17.5 '
    'A2.5 2.5 0 0 1 14.5 20H6.5A2.5 2.5 0 0 1 4 17.5A2.5 2.5 0 0 1 6.5 15Z',
  ),

  /// A clothes iron in profile: pointed tip, round heel and handle (home setup
  /// item type).
  iron('M3.5 19H20.5A7.5 7.5 0 0 0 13 11.5H9L3.5 19ZM10 11.5V7h5.5v4.9'),

  /// A clothes drying rack: three rails on two legs (home setup item type).
  dryingRack('M4 5H20M6 5L7 20.5M18 5L17 20.5M4 10H20M4 15H20'),

  /// A flat television on its stand (home setup item type).
  television(
    'M6 4.5H18A2.5 2.5 0 0 1 20.5 7V14A2.5 2.5 0 0 1 18 16.5H6 '
    'A2.5 2.5 0 0 1 3.5 14V7A2.5 2.5 0 0 1 6 4.5ZM12 16.5V20M8 20h8',
  ),

  /// A game controller with a directional pad and two buttons (home setup item
  /// type).
  gameConsole(
    'M7.5 7H16.5A4.5 4.5 0 0 1 21 11.5V12.5A4.5 4.5 0 0 1 16.5 17H7.5 '
    'A4.5 4.5 0 0 1 3 12.5V11.5A4.5 4.5 0 0 1 7.5 7ZM8 10v4M6 12h4 '
    'M15 13.5h.01M17.5 10.5h.01',
  ),

  /// A shower head on its wall arm, with three jets (home setup item type).
  shower(
    'M4.5 20.5V9.5H8.5M8.5 9.5A5.5 5.5 0 0 1 19.5 9.5Z '
    'M10.5 13.5v2M14 13.5v3.5M17.5 13.5v2',
  ),
  tasks(
    'M10 6.5h10M10 12h10M10 17.5h10M3.5 6.5l1.3 1.3L7.2 5.4M3.5 12 '
    'l1.3 1.3 2.4-2.4M3.5 17.5l1.3 1.3 2.4-2.4',
  ),
  calendar(
    'M6.5 5H17.5A3 3 0 0 1 20.5 8V17.5A3 3 0 0 1 17.5 20.5H6.5 '
    'A3 3 0 0 1 3.5 17.5V8A3 3 0 0 1 6.5 5ZM3.5 10h17M8 3v4M16 3v4',
  ),
  bell('M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15zM10 20.5a2 2 0 0 0 4 0'),

  /// A ringing bell: nudge whoever is using an item (Items artboard).
  nudge(
    'M7 16v-4.5a5 5 0 0 1 10 0V16l1.5 2h-13zM3.5 8a8 8 0 0 1 2-3.5 '
    'M20.5 8a8 8 0 0 0-2-3.5',
  ),

  /// A loudspeaker: ask who is home (Dashboard artboard). Sound is not a
  /// reading direction, so it is not mirrored.
  ask('M4 10v4h3l7 4V6l-7 4zM17.5 9.5a3.5 3.5 0 0 1 0 5'),

  /// A play triangle: start an item (Items artboard). Media controls keep
  /// their direction in right-to-left, as Material's do.
  play('M8 5.5v13l10.5-6.5z'),

  /// Presence "home" (a sun), not navigation.
  home(
    'M16 12A4 4 0 1 1 8 12A4 4 0 1 1 16 12ZM12 2.5v2M12 19.5v2 '
    'M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7 '
    'l1.4-1.4M17.3 6.7l1.4-1.4',
  ),
  away('M19.5 14.5A7.5 7.5 0 0 1 9.5 4.5a7.5 7.5 0 1 0 10 10z'),
  knock(
    'M5 20V5.5A1.5 1.5 0 0 1 6.5 4h7A1.5 1.5 0 0 1 15 5.5V20M3 20 '
    'h14M12 12.5h.01M18.5 9a4 4 0 0 1 0 6M20.8 7a7 7 0 0 1 0 10',
  ),
  draw(
    'M4 7h3.5c4 0 5 10 9 10H20M4 17h3.5c1.6 0 2.7-1.6 3.6-3.6 '
    'M13 10.6C13.9 8.6 15 7 16.5 7H20M17.5 4.5L20 7l-2.5 2.5 '
    'M17.5 14.5L20 17l-2.5 2.5',
  ),
  adminKey(
    'M12 15A4 4 0 1 1 4 15A4 4 0 1 1 12 15ZM11 12l8.5-8.5M16 7 '
    'l2.5 2.5M14 9l2 2',
  ),
  bed(
    'M3.5 18.5V6M3.5 14h17v4.5M20.5 14v-2.5a3 3 0 0 0-3-3H11V14 '
    'M9.3 11A1.8 1.8 0 1 1 5.7 11A1.8 1.8 0 1 1 9.3 11Z',
  ),
  visit(
    'M16 8.5A4 4 0 1 1 8 8.5A4 4 0 1 1 16 8.5ZM4.5 20 '
    'a7.5 7.5 0 0 1 15 0',
  ),
  occupied(
    'M7.5 10.5H16.5A2.5 2.5 0 0 1 19 13V18A2.5 2.5 0 0 1 16.5 20.5 '
    'H7.5A2.5 2.5 0 0 1 5 18V13A2.5 2.5 0 0 1 7.5 10.5ZM8 10.5V8 '
    'a4 4 0 0 1 8 0v2.5',
  ),
  clock(
    'M20.5 12A8.5 8.5 0 1 1 3.5 12A8.5 8.5 0 1 1 20.5 12ZM12 7.5V12 '
    'l3 2',
  ),
  history('M4 12a8 8 0 1 0 2.3-5.7L4 8.5M4 4v4.5h4.5M12 8v4l3 2'),
  archive(
    'M5 4.5H19A1.5 1.5 0 0 1 20.5 6V7.5A1.5 1.5 0 0 1 19 9H5 '
    'A1.5 1.5 0 0 1 3.5 7.5V6A1.5 1.5 0 0 1 5 4.5ZM5 9v9.5 '
    'A1.5 1.5 0 0 0 6.5 20h11a1.5 1.5 0 0 0 1.5-1.5V9M10 13h4',
  ),
  check('M5 12.5l4.5 4.5L19 7.5'),
  add('M12 5v14M5 12h14'),
  remove('M5 12h14'),
  close('M6 6l12 12M18 6L6 18'),

  /// A trash can: remove an entry of the shopping list.
  trash(
    'M4.5 6.5h15M9.5 6.5V5A1.5 1.5 0 0 1 11 3.5h2A1.5 1.5 0 0 1 14.5 5v1.5 '
    'M6.5 6.5l.8 12.1A1.5 1.5 0 0 0 8.8 20h6.4a1.5 1.5 0 0 0 1.5-1.4l.8-12.1 '
    'M10 10.5v6M14 10.5v6',
  ),
  back('M14.5 6l-6 6 6 6', matchTextDirection: true),
  forward('M9.5 6l6 6-6 6', matchTextDirection: true),
  copy(
    'M11 8.5H17A2.5 2.5 0 0 1 19.5 11V17A2.5 2.5 0 0 1 17 19.5H11 '
    'A2.5 2.5 0 0 1 8.5 17V11A2.5 2.5 0 0 1 11 8.5ZM15.5 8.5V6 '
    'A1.5 1.5 0 0 0 14 4.5H6A1.5 1.5 0 0 0 4.5 6v8 '
    'A1.5 1.5 0 0 0 6 15.5h2.5',
  ),
  share(
    'M12 15V4M8 7.5L12 3.5l4 4M5 12v6.5A1.5 1.5 0 0 0 6.5 20h11 '
    'a1.5 1.5 0 0 0 1.5-1.5V12',
  ),

  /// A circular arrow: "Generate a new code" on the code card of the Account
  /// artboard.
  regenerate('M19.5 12a7.5 7.5 0 1 1-2.3-5.4M19.5 5v3.5H16'),
  edit('M4 20h4L19 9l-4-4L4 16zM13.5 6.5l4 4'),
  email(
    'M6 5.5H18A2.5 2.5 0 0 1 20.5 8V16A2.5 2.5 0 0 1 18 18.5H6 '
    'A2.5 2.5 0 0 1 3.5 16V8A2.5 2.5 0 0 1 6 5.5ZM4 7l8 6 8-6',
  ),

  /// A head over a shoulder arc: the name row of the Account details group.
  person(
    'M15.5 8.5A3.5 3.5 0 1 1 8.5 8.5A3.5 3.5 0 1 1 15.5 8.5Z '
    'M5 19.5a7 7 0 0 1 14 0',
  ),

  /// A head over a shoulder arc with a plus beside it: invite a person.
  invite(
    'M13 8.5A3.5 3.5 0 1 1 6 8.5A3.5 3.5 0 1 1 13 8.5Z '
    'M2.5 19.5a7 7 0 0 1 14 0M19 6v5M16.5 8.5h5',
  ),

  /// A padlock with its shackle closed: the password row of the Account
  /// details group.
  lock(
    'M8 10.5H16A2.5 2.5 0 0 1 18.5 13V17.5A2.5 2.5 0 0 1 16 20H8 '
    'A2.5 2.5 0 0 1 5.5 17.5V13A2.5 2.5 0 0 1 8 10.5Z '
    'M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5',
  ),
  signOut(
    'M14 4.5H6.5A1.5 1.5 0 0 0 5 6v12a1.5 1.5 0 0 0 1.5 1.5H14 '
    'M10 12h10M16.5 8.5L20 12l-3.5 3.5',
    matchTextDirection: true,
  ),
  show(
    'M2.5 12 '
    'S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z '
    'M15 12A3 3 0 1 1 9 12A3 3 0 1 1 15 12Z',
  ),

  /// A percent sign: splitting an expense, on the Plus board.
  split(
    'M18 5.5l-12 13M10 7.5A2.5 2.5 0 1 1 5 7.5A2.5 2.5 0 1 1 10 7.5Z '
    'M19 16.5A2.5 2.5 0 1 1 14 16.5A2.5 2.5 0 1 1 19 16.5Z',
  ),

  /// An arrow down into a tray: the export row on the Plus board.
  export(
    'M12 4.5V15M8 11.5l4 4 4-4 '
    'M5.5 15v2.5a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2V15',
  ),

  /// A circle with an exclamation mark: the error mark of a text field on the
  /// Atoms board and of the error snackbar on the Molecules board.
  alert(
    'M20.5 12A8.5 8.5 0 1 1 3.5 12A8.5 8.5 0 1 1 20.5 12ZM12 8v4.5M12 16h.01',
  );

  new(this.pathData, {this.matchTextDirection = false});

  /// Side of the square grid the glyphs are drawn on.
  static const double gridSize = 24;

  /// Stroke width on the [gridSize] grid. Caps and joins are round.
  static const double strokeWidth = 1.75;

  /// SVG path data on the [gridSize] grid, drawn as a stroke without fill.
  final String pathData;

  /// Whether the glyph points in the reading direction and is mirrored in
  /// right-to-left text.
  final bool matchTextDirection;
}
