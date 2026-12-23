import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One column of the two-column item grid of a 360 phone: the 328 of a bar
/// story less the 8 between the columns, halved.
const double _tileWidth = 160;

/// One use case per state and size: the oven free, the washer in use by the
/// person and by someone else, the oven busy while an action runs, and the
/// washer busy while in use, Marta's dryer overdue and an untracked dishwasher
/// (a Glass row over the Air lights), as the regular chip
/// of a room (a check or a lock before the status) and as the liquid timer
/// tile of the grid, plus the watch bell of a tile held by someone else (off,
/// watching, busy, with the Plus badge, and watching with the badge on an
/// overdue tile). The rings
/// breathe and the liquid waves unless frozen, so the chips are frozen and
/// the tiles have their tickers off: the wave stands at phase 0 and the level
/// shows without the rise, so the goldens are deterministic. The pill of every
/// tile is a button of its own, with its own spoken label; the chip has none.
WidgetbookComponent buildItemBeacon() {
  return WidgetbookComponent(
    name: 'ItemBeacon',
    useCases: [
      _playground(),
      ..._sizeUseCases('beacon', ItemBeaconSize.regular),
      ..._sizeUseCases('beacon-large', ItemBeaconSize.large),
      ..._watchUseCases(),
    ],
  );
}

/// The six states of one size, named `<prefix>-<state>`.
List<WidgetbookUseCase> _sizeUseCases(String prefix, ItemBeaconSize size) {
  final states = <String, Widget Function(BuildContext)>{
    'free': (context) => _free(context, size),
    'mine': (context) => _mine(context, size),
    'others': (context) => _others(context, size),
    'busy': (context) => _free(context, size, busy: true),
    'busy-mine': (context) => _mine(context, size, busy: true),
    'busy-others': (context) => _others(context, size, busy: true),
    'overdue': (context) => _overdue(context, size),
    'untracked': (context) => _untracked(context, size),
  };
  return [
    for (final MapEntry(key: state, value: beacon) in states.entries)
      WidgetbookUseCase(
        name: '$prefix-$state',
        builder: (context) =>
            state == 'untracked' && size == ItemBeaconSize.large
            ? barFrame(child: AirLightsBackdrop(child: beacon(context)))
            : useCaseFrame(
                child: size == ItemBeaconSize.large
                    ? TickerMode(
                        enabled: false,
                        child: SizedBox(
                          width: _tileWidth,
                          child: beacon(context),
                        ),
                      )
                    : FrozenMotion(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: beacon(context),
                        ),
                      ),
              ),
      ),
  ];
}

/// The bell of a large tile held by someone else, one use case per state.
List<WidgetbookUseCase> _watchUseCases() {
  final states = <String, Widget Function(BuildContext)>{
    'beacon-large-others-watch-off': (context) =>
        _others(context, ItemBeaconSize.large, watch: const _Watch()),
    'beacon-large-others-watching': (context) => _others(
      context,
      ItemBeaconSize.large,
      watch: const _Watch(watching: true),
    ),
    'beacon-large-others-watch-busy': (context) =>
        _others(context, ItemBeaconSize.large, watch: const _Watch(busy: true)),
    'beacon-large-others-watch-plus': (context) =>
        _others(context, ItemBeaconSize.large, watch: const _Watch(plus: true)),
    'beacon-large-overdue-watching-plus': (context) => _overdue(
      context,
      ItemBeaconSize.large,
      watch: const _Watch(watching: true, plus: true),
    ),
  };
  return [
    for (final MapEntry(key: name, value: beacon) in states.entries)
      WidgetbookUseCase(
        name: name,
        builder: (context) => useCaseFrame(
          child: TickerMode(
            enabled: false,
            child: SizedBox(width: _tileWidth, child: beacon(context)),
          ),
        ),
      ),
  ];
}

/// The bell of a story: off or [watching], [busy] while its own action runs,
/// and [plus] for the Plus badge.
class _Watch {
  const new({this.watching = false, this.busy = false, this.plus = false});

  final bool watching;
  final bool busy;
  final bool plus;
}

String _watchLabel(
  BuildContext context, {
  required bool watching,
  required bool plus,
}) {
  final label = watching
      ? context.sample(
          en: 'Stop telling me when it is free',
          es: 'Dejar de avisarme cuando esté libre',
        )
      : context.sample(
          en: 'Tell me when it is free',
          es: 'Avísame cuando esté libre',
        );
  return plus ? '$label, ${_plusLabel(context)}' : label;
}

String _plusLabel(BuildContext context) =>
    context.sample(en: 'Plus', es: 'Plus');

String _busyLabel(BuildContext context) =>
    context.sample(en: 'Updating', es: 'Actualizando');

Widget _free(BuildContext context, ItemBeaconSize size, {bool busy = false}) {
  final large = size == ItemBeaconSize.large;
  final name = context.sample(en: 'Oven', es: 'Horno');
  return ItemBeacon(
    item: ItemView(id: 'oven', name: name, icon: AppIcons.oven),
    status: ItemStatus.free,
    statusLabel: large
        ? context.sample(en: 'Free', es: 'Libre')
        : context.sample(en: 'free', es: 'libre'),
    semanticLabel: context.sample(en: 'Oven, free', es: 'Horno, libre'),
    onTap: () {},
    onLongPress: () {},
    onAction: () {},
    actionSemanticLabel: context.sample(
      en: 'Start Oven. Hold to choose for how long.',
      es: 'Encender Horno. Mantén pulsado para elegir cuánto tiempo.',
    ),
    busy: busy,
    busySemanticLabel: busy ? _busyLabel(context) : null,
    size: size,
    caption: context.sample(en: 'Usually 20 min', es: 'Suele durar 20 min'),
    actionLabel: context.sample(en: 'Start', es: 'Encender'),
  );
}

Widget _mine(BuildContext context, ItemBeaconSize size, {bool busy = false}) {
  final large = size == ItemBeaconSize.large;
  return ItemBeacon(
    item: ItemView(
      id: 'washer',
      name: context.sample(en: 'Washer', es: 'Lavadora'),
      icon: AppIcons.washer,
    ),
    status: ItemStatus.mine,
    statusLabel: large
        ? context.sample(en: 'min left', es: 'min restantes')
        : context.sample(en: 'You, 12 min', es: 'Tú, 12 min'),
    semanticLabel: context.sample(
      en: 'Washer, in use by you, 12 minutes left',
      es: 'Lavadora, en uso por ti, quedan 12 minutos',
    ),
    onTap: () {},
    onAction: () {},
    actionSemanticLabel: context.sample(
      en: 'Finish Washer',
      es: 'Terminar Lavadora',
    ),
    busy: busy,
    busySemanticLabel: busy ? _busyLabel(context) : null,
    size: size,
    numeral: '12',
    level: 0.4,
    holder: _you(context),
    actionLabel: context.sample(en: 'Finish', es: 'Terminar'),
  );
}

Widget _others(
  BuildContext context,
  ItemBeaconSize size, {
  bool busy = false,
  _Watch? watch,
}) {
  final large = size == ItemBeaconSize.large;
  return ItemBeacon(
    item: ItemView(
      id: 'washer',
      name: context.sample(en: 'Washer', es: 'Lavadora'),
      icon: AppIcons.washer,
    ),
    status: ItemStatus.others,
    statusLabel: large
        ? context.sample(
            en: 'Carlos · 24 min left',
            es: 'Carlos · quedan 24 min',
          )
        : context.sample(en: '34 min', es: '34 min'),
    semanticLabel: context.sample(
      en: 'Washer, in use by Carlos, 24 minutes left',
      es: 'Lavadora, en uso por Carlos, quedan 24 minutos',
    ),
    onTap: () {},
    onAction: () {},
    actionSemanticLabel: context.sample(
      en: 'Nudge Carlos about the washer',
      es: 'Avisar a Carlos sobre la lavadora',
    ),
    busy: busy,
    busySemanticLabel: busy ? _busyLabel(context) : null,
    size: size,
    level: 0.5,
    holder: _carlos,
    actionLabel: context.sample(en: 'Nudge', es: 'Avisar'),
    onWatch: watch == null ? null : () {},
    watching: watch?.watching ?? false,
    watchBusy: watch?.busy ?? false,
    watchSemanticLabel: watch == null
        ? null
        : _watchLabel(context, watching: watch.watching, plus: watch.plus),
    watchBusySemanticLabel: watch != null && watch.busy
        ? _busyLabel(context)
        : null,
    watchPlusLabel: watch != null && watch.plus ? _plusLabel(context) : null,
  );
}

Widget _overdue(BuildContext context, ItemBeaconSize size, {_Watch? watch}) {
  final large = size == ItemBeaconSize.large;
  return ItemBeacon(
    item: ItemView(
      id: 'dryer',
      name: context.sample(en: 'Dryer', es: 'Secadora'),
      icon: AppIcons.dryer,
    ),
    status: ItemStatus.others,
    statusLabel: large
        ? 'Marta'
        : context.sample(en: '1 h 5 min', es: '1 h 5 min'),
    semanticLabel: context.sample(
      en: 'Dryer, in use by Marta, should have finished by now',
      es: 'Secadora, en uso por Marta, ya debería haber terminado',
    ),
    onTap: () {},
    onAction: () {},
    actionSemanticLabel: context.sample(
      en: 'Nudge Marta about the dryer',
      es: 'Avisar a Marta sobre la secadora',
    ),
    size: size,
    level: 0,
    holder: _marta,
    actionLabel: context.sample(en: 'Nudge', es: 'Avisar'),
    overdueLabel: context.sample(
      en: 'Should have finished by now',
      es: 'Ya debería haber terminado',
    ),
    onWatch: watch == null ? null : () {},
    watching: watch?.watching ?? false,
    watchBusy: watch?.busy ?? false,
    watchSemanticLabel: watch == null
        ? null
        : _watchLabel(context, watching: watch.watching, plus: watch.plus),
    watchBusySemanticLabel: watch != null && watch.busy
        ? _busyLabel(context)
        : null,
    watchPlusLabel: watch != null && watch.plus ? _plusLabel(context) : null,
  );
}

Widget _untracked(BuildContext context, ItemBeaconSize size) {
  final name = context.sample(en: 'Dishwasher', es: 'Lavavajillas');
  final words = context.sample(
    en: 'No usage tracking',
    es: 'Sin seguimiento de uso',
  );
  return ItemBeacon(
    item: ItemView(id: 'dishwasher', name: name, icon: AppIcons.dishwasher),
    status: ItemStatus.free,
    statusLabel: words,
    semanticLabel: '$name, $words',
    onTap: () {},
    size: size,
    tracked: false,
    floating: true,
  );
}

const MemberView _marta = MemberView(
  id: 'marta',
  name: 'Marta',
  initials: 'M',
  joinOrder: 2,
  semanticLabel: 'Marta',
);

MemberView _you(BuildContext context) => MemberView(
  id: 'ana',
  name: context.sample(en: 'Ana (you)', es: 'Ana (tú)'),
  initials: 'A',
  joinOrder: 0,
  semanticLabel: context.sample(en: 'Ana, you', es: 'Ana, tú'),
  isYou: true,
);

const MemberView _carlos = MemberView(
  id: 'carlos',
  name: 'Carlos',
  initials: 'C',
  joinOrder: 1,
  semanticLabel: 'Carlos',
);

/// Every prop of [ItemBeacon] as a knob: the item (its name and glyph), who
/// has it, the status line, the spoken label, whether a long press is wired,
/// whether the pill is a button of its own and its spoken label, the busy state
/// with its announced label, the size, and the props of the tile (caption,
/// numeral, liquid level, holder, pill, overdue words, and the untracked row
/// and its material), and the watch bell of a tile held by someone else
/// (enabled, watching, busy, its spoken labels and the Plus word). The
/// callbacks are plumbing: the story owns them, and a long press and the pill's
/// action are "enabled" switches because null means there is none. A used chip
/// or a busy one breathes and a tile's liquid waves unless the system reduces
/// motion.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final name = context.textKnob(
        'name',
        context.sample(en: 'Washer', es: 'Lavadora'),
      );
      final icon = context.enumKnob(
        'icon',
        AppIcons.values,
        initial: AppIcons.washer,
      );
      final status = context.enumKnob(
        'status',
        ItemStatus.values,
        initial: ItemStatus.free,
        description: 'Who has it: nobody, you, or someone else',
      );
      final statusLabel = context.textKnob(
        'statusLabel',
        context.sample(en: 'free', es: 'libre'),
      );
      final sampleLabel = context.sample(
        en: 'Washer, free',
        es: 'Lavadora, libre',
      );
      final typedLabel = context.textKnob(
        'semanticLabel',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final size = context.enumKnob(
        'size',
        ItemBeaconSize.values,
        description: 'Regular: the chip of a room. Large: the liquid tile',
      );
      final longPressEnabled = context.knobs.boolean(
        label: 'longPressEnabled',
        description: 'onLongPress is set: null means no secondary action',
      );
      final actionEnabled = context.knobs.boolean(
        label: 'actionEnabled',
        description:
            'onAction is set: the pill of a tile is a button of its own, and '
            'the body tap is apart from it',
      );
      final sampleActionLabel = context.sample(
        en: 'Start Washer',
        es: 'Encender Lavadora',
      );
      final typedActionLabel = context.textKnob(
        'actionSemanticLabel',
        sampleActionLabel,
        description:
            'Must not be empty with onAction: empty falls back to the sample',
      );
      final busy = context.knobs.boolean(
        label: 'busy',
        description: 'An action is running: a ring, and every tap is ignored',
      );
      final sampleBusyLabel = _busyLabel(context);
      final typedBusyLabel = context.textKnob(
        'busySemanticLabel',
        sampleBusyLabel,
        description:
            'Must not be empty while busy: empty falls back to the sample',
      );
      final caption = context.textKnobOrNull(
        'caption',
        context.sample(en: 'Usually 20 min', es: 'Suele durar 20 min'),
        description: 'Tile only: the line under the name of a free item',
      );
      final numeral = context.textKnobOrNull(
        'numeral',
        '12',
        description: 'Tile only: the large number of your running item',
      );
      final liquid = context.knobs.boolean(
        label: 'liquid',
        description: 'Tile only: a running item shows its level as a liquid',
        initialValue: true,
      );
      final rawLevel = context.knobs.double.slider(
        label: 'level',
        description: 'Tile only: remaining time over the usual duration',
        initialValue: 0.5,
        max: 1,
        precision: 2,
      );
      final level = rawLevel.isFinite ? rawLevel.clamp(0.0, 1.0) : 0.0;
      final holder = context.knobs.boolean(
        label: 'holder',
        description: 'Tile only: the orb of who has a running item',
        initialValue: true,
      );
      final actionLabel = context.textKnobOrNull(
        'actionLabel',
        context.sample(en: 'Start', es: 'Encender'),
        description: 'Tile only: the word of the pill, null draws none',
      );
      final tracked = context.knobs.boolean(
        label: 'tracked',
        description: 'Tile only: off is the row of an untracked item',
        initialValue: true,
      );
      final floating = context.knobs.boolean(
        label: 'floating',
        description: 'Untracked row only: on is Glass, off is Clay',
      );
      final overdueLabel = context.textKnobOrNull(
        'overdueLabel',
        null,
        description: 'Tile only: set on a running item that is overdue',
      );

      final watchEnabled = context.knobs.boolean(
        label: 'watchEnabled',
        description:
            'onWatch is set: the bell of a large tracked tile held by someone '
            'else. Null draws none',
      );
      final watching = context.knobs.boolean(
        label: 'watching',
        description: 'The bell is on: a filled check instead of the bell',
      );
      final watchBusy = context.knobs.boolean(
        label: 'watchBusy',
        description: "The bell's own action is running; the tile stays active",
      );
      final sampleWatchLabel = _watchLabel(
        context,
        watching: false,
        plus: false,
      );
      final typedWatchLabel = context.textKnob(
        'watchSemanticLabel',
        sampleWatchLabel,
        description:
            'Must not be empty with the bell: empty falls back to the sample',
      );
      final typedWatchBusyLabel = context.textKnob(
        'watchBusySemanticLabel',
        sampleBusyLabel,
        description:
            'Must not be empty while the bell is busy: empty falls back to '
            'the sample',
      );
      final watchPlusLabel = context.textKnobOrNull(
        'watchPlusLabel',
        null,
        description: 'The word of the badge under the bell, null draws none',
      );

      final beacon = ItemBeacon(
        item: ItemView(id: 'playground', name: name, icon: icon),
        status: status,
        statusLabel: statusLabel,
        semanticLabel: typedLabel.isEmpty ? sampleLabel : typedLabel,
        onTap: () {},
        onLongPress: longPressEnabled ? () {} : null,
        onAction: actionEnabled ? () {} : null,
        actionSemanticLabel: typedActionLabel.isEmpty
            ? sampleActionLabel
            : typedActionLabel,
        busy: busy,
        busySemanticLabel: typedBusyLabel.isEmpty
            ? sampleBusyLabel
            : typedBusyLabel,
        size: size,
        caption: caption,
        numeral: numeral,
        level: liquid ? level : null,
        holder: holder ? _carlos : null,
        actionLabel: actionLabel,
        overdueLabel: overdueLabel,
        tracked: tracked,
        floating: floating,
        onWatch: watchEnabled ? () {} : null,
        watching: watching,
        watchBusy: watchBusy,
        watchSemanticLabel: typedWatchLabel.isEmpty
            ? sampleWatchLabel
            : typedWatchLabel,
        watchBusySemanticLabel: typedWatchBusyLabel.isEmpty
            ? sampleBusyLabel
            : typedWatchBusyLabel,
        watchPlusLabel: watchPlusLabel == '' ? null : watchPlusLabel,
      );
      return useCaseFrame(
        child: size == ItemBeaconSize.large
            ? SizedBox(width: _tileWidth, child: beacon)
            : Align(alignment: AlignmentDirectional.centerStart, child: beacon),
      );
    },
  );
}
