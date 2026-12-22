import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per bar and text: the plain bar and one with long Spanish-like
/// text that has to wrap, a pushed bar whose short title sits beside its
/// action and a pushed bar with round actions, each over the four Air lights so
/// its Glass buttons show.
WidgetbookComponent buildAppTopBar() {
  return WidgetbookComponent(
    name: 'AppTopBar',
    useCases: [
      _playground(),
      for (final variant in AppTopBarVariant.values)
        for (final (state, long) in const [
          ('default', false),
          ('long-text', true),
        ])
          WidgetbookUseCase(
            name: '${variant.name}-$state',
            builder: (context) => _onAir(_bar(context, variant, long: long)),
          ),
      WidgetbookUseCase(
        name: 'pushed-short-title-action',
        builder: (context) => _onAir(_shortTitleAction(context)),
      ),
      for (final (state, long) in const [
        ('actions', false),
        ('actions-long-text', true),
      ])
        WidgetbookUseCase(
          name: 'pushed-$state',
          builder: (context) => _onAir(_pushedActionsBar(context, long: long)),
        ),
      for (final (state, enabled) in const [
        ('caption-button', true),
        ('caption-disabled', false),
      ])
        WidgetbookUseCase(
          name: 'home-$state',
          builder: (context) => _onAir(_captionBar(context, enabled: enabled)),
        ),
    ],
  );
}

void _noop() {}

/// [bar] across the four Air lights, edge to edge.
Widget _onAir(Widget bar) => barFrame(
  child: AirLightsBackdrop(padding: EdgeInsets.zero, child: bar),
);

/// The round buttons of the tab bar of the Tasks artboard, and the add button
/// of the Items one, which is primary.
List<TopBarAction> _actions(BuildContext context, int count) => [
  TopBarAction(
    id: 'history',
    icon: AppIcons.history,
    semanticLabel: context.sample(en: 'History', es: 'Historial'),
    onPressed: _noop,
  ),
  TopBarAction(
    id: 'archive',
    icon: AppIcons.archive,
    semanticLabel: context.sample(en: 'Archived', es: 'Archivadas'),
    onPressed: _noop,
  ),
  TopBarAction(
    id: 'add',
    icon: AppIcons.add,
    semanticLabel: context.sample(en: 'Add a task', es: 'Añadir una tarea'),
    onPressed: _noop,
    primary: true,
  ),
].take(count).toList();

/// The round buttons of the pushed bar of the Members screen.
List<TopBarAction> _pushedActions(BuildContext context) => [
  TopBarAction(
    id: 'draw',
    icon: AppIcons.draw,
    semanticLabel: context.sample(
      en: 'Room draws',
      es: 'Sorteos de habitaciones',
    ),
    onPressed: _noop,
  ),
  TopBarAction(
    id: 'invite',
    icon: AppIcons.invite,
    semanticLabel: context.sample(en: 'Invitations', es: 'Invitaciones'),
    onPressed: _noop,
  ),
];

Widget _pushedActionsBar(BuildContext context, {required bool long}) =>
    AppTopBar.pushed(
      title: long
          ? context.sample(
              en: 'All of us who live in the flat on Oak Lane',
              es: 'Todas las personas que viven en el piso',
            )
          : context.sample(en: 'Members', es: 'Miembros'),
      backLabel: context.sample(en: 'Back', es: 'Atrás'),
      onBack: _noop,
      actions: _pushedActions(context),
    );

/// The member behind the account pebble. The bar reads only the initials and
/// the join order, so the other fields are plumbing the story owns.
MemberView _member(
  BuildContext context, {
  required String initials,
  required int joinOrder,
}) => MemberView(
  id: 'me',
  name: context.sample(en: 'Ana (you)', es: 'Ana (tú)'),
  initials: initials,
  joinOrder: joinOrder,
  semanticLabel: context.sample(
    en: 'Ana, you, at home',
    es: 'Ana, tú, en casa',
  ),
  isYou: true,
);

/// The home bar whose caption, the home's name, opens the home's options;
/// disabled while the home is being left.
Widget _captionBar(
  BuildContext context, {
  required bool enabled,
}) => AppTopBar.home(
  caption: context.sample(en: 'Calle Luna 12', es: 'Calle Luna 12'),
  captionLabel: context.sample(en: 'Home options', es: 'Opciones del hogar'),
  onCaption: enabled ? _noop : null,
  title: context.sample(en: 'Evening, Ana', es: 'Buenas noches, Ana'),
  subtitle: context.sample(en: '2 home · 1 away', es: '2 en casa · 1 fuera'),
  activityLabel: context.sample(
    en: 'Activity, 3 unread',
    es: 'Actividad, 3 sin leer',
  ),
  unreadCount: 3,
  onActivity: _noop,
  me: _member(context, initials: 'A', joinOrder: 0),
  accountLabel: context.sample(en: 'Your account', es: 'Tu cuenta'),
  onAccount: _noop,
);

/// A title that fits beside a short action: both stay on one line.
Widget _shortTitleAction(BuildContext context) => AppTopBar.pushed(
  title: context.sample(en: 'Invitations', es: 'Invitaciones'),
  backLabel: context.sample(en: 'Back', es: 'Atrás'),
  onBack: _noop,
  actionLabel: context.sample(en: 'Invite', es: 'Invitar'),
  onAction: _noop,
);

Widget _bar(
  BuildContext context,
  AppTopBarVariant variant, {
  required bool long,
}) {
  return switch (variant) {
    AppTopBarVariant.home => AppTopBar.home(
      caption: context.sample(en: 'Calle Luna 12', es: 'Calle Luna 12'),
      title: long
          ? context.sample(
              en: 'The shared flat on Doctor Fleming street, number twelve',
              es: 'El piso compartido de la calle Doctor Fleming, número doce',
            )
          : context.sample(en: 'Evening, Ana', es: 'Buenas noches, Ana'),
      subtitle: long
          ? context.sample(
              en: '2 people at home and 1 person away until tomorrow',
              es: '2 personas en casa y 1 persona fuera hasta mañana',
            )
          : context.sample(en: '2 home · 1 away', es: '2 en casa · 1 fuera'),
      activityLabel: context.sample(
        en: 'Activity, ${long ? 120 : 3} unread',
        es: 'Actividad, ${long ? 120 : 3} sin leer',
      ),
      unreadCount: long ? 120 : 3,
      onActivity: _noop,
      me: _member(context, initials: 'A', joinOrder: 0),
      accountLabel: context.sample(en: 'Your account', es: 'Tu cuenta'),
      onAccount: _noop,
    ),
    AppTopBarVariant.pushed => AppTopBar.pushed(
      title: long
          ? context.sample(
              en: 'Everything that happened in the flat this week',
              es: 'Todo lo que ha pasado en el piso durante esta semana',
            )
          : context.sample(en: 'Activity', es: 'Actividad'),
      backLabel: context.sample(en: 'Back', es: 'Atrás'),
      onBack: _noop,
      actionLabel: long
          ? context.sample(
              en: 'Mark everything as read',
              es: 'Marcar todo como leído',
            )
          : context.sample(en: 'Mark all as read', es: 'Marcar como leído'),
      onAction: _noop,
    ),
    AppTopBarVariant.tab => AppTopBar.tab(
      title: long
          ? context.sample(
              en: 'Everything the flat has to do',
              es: 'Todo lo que hay que hacer en el piso',
            )
          : context.sample(en: 'Tasks', es: 'Tareas'),
      subtitle: long
          ? context.sample(
              en: 'Three tasks waiting since yesterday afternoon',
              es: 'Tres tareas esperando desde ayer por la tarde',
            )
          : context.sample(en: '3 waiting', es: '3 pendientes'),
      actions: _actions(context, long ? 3 : 2),
    ),
  };
}

const _maxPlaygroundUnread = 150;

/// A tab bar holds at most three round buttons.
const _maxActions = 3;
const _maxPlaygroundJoinOrder = 10;

/// Every prop of [AppTopBar] as a knob, `me` through the three fields the bar
/// reads and `actions` through how many of the sample buttons show. The form
/// picks the home, the pushed or the tab constructor, and only the knobs of
/// that form show an effect. All knobs are registered in every form. The
/// callbacks are plumbing the story owns.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final form = context.enumKnob('form', AppTopBarVariant.values);
      final home = form == AppTopBarVariant.home;
      final title = context.textKnob(
        'title',
        home
            ? 'Calle Luna 12'
            : context.sample(en: 'Activity', es: 'Actividad'),
        description: 'Every form',
      );
      final caption = context.textKnobOrNull(
        'caption',
        'Calle Luna 12',
        description: 'Home form. Empty leaves the line out',
      );
      final captionHint = context.textKnobOrNull(
        'captionLabel',
        null,
        description:
            'Home form. The hint of the caption button; null or '
            'empty keeps the caption plain text',
      );
      final captionLabel = captionHint == null || captionHint.isEmpty
          ? null
          : captionHint;
      final captionEnabled = context.knobs.boolean(
        label: 'captionEnabled',
        description:
            'Home form, with a captionLabel. Off means a null '
            'onCaption',
        initialValue: true,
      );
      final actionCount = context.knobs.int
          .slider(
            label: 'actions',
            description:
                'Tab form, at most three, and pushed form while actionLabel '
                'is empty, at most two. How many round buttons',
            initialValue: 2,
            max: _maxActions,
            divisions: _maxActions,
          )
          .clamp(0, _maxActions);
      final subtitle = context.textKnobOrNull(
        'subtitle',
        context.sample(en: '2 home · 1 away', es: '2 en casa · 1 fuera'),
        description: 'Home and tab forms. Empty leaves the line out',
      );
      final activitySample = context.sample(
        en: 'Activity, 3 unread',
        es: 'Actividad, 3 sin leer',
      );
      final activityLabel = _nonEmpty(
        context.textKnob(
          'activityLabel',
          activitySample,
          description: 'Home form. An empty text falls back to the sample',
        ),
        activitySample,
      );
      final unreadCount = context.knobs.int
          .slider(
            label: 'unreadCount',
            description: 'Home form. 0 draws no badge, past 99 shows 99+',
            initialValue: 3,
            max: _maxPlaygroundUnread,
            divisions: _maxPlaygroundUnread,
          )
          .clamp(0, _maxPlaygroundUnread);
      final initials = context.textKnob(
        'meInitials',
        'A',
        description: 'Home form. Initials of the member in the account pebble',
      );
      final joinOrder = context.knobs.int
          .slider(
            label: 'meJoinOrder',
            description: 'Home form. Picks the pebble color',
            max: _maxPlaygroundJoinOrder,
            divisions: _maxPlaygroundJoinOrder,
          )
          .clamp(0, _maxPlaygroundJoinOrder);
      final accountLabel = _nonEmpty(
        context.textKnob(
          'accountLabel',
          context.sample(en: 'Your account', es: 'Tu cuenta'),
          description: 'Home form. An empty text falls back to the sample',
        ),
        context.sample(en: 'Your account', es: 'Tu cuenta'),
      );
      final backSample = context.sample(en: 'Back', es: 'Atrás');
      final backLabel = _nonEmpty(
        context.textKnob(
          'backLabel',
          backSample,
          description: 'Pushed form. An empty text falls back to the sample',
        ),
        backSample,
      );
      final actionLabel = context.textKnobOrNull(
        'actionLabel',
        context.sample(en: 'Mark all as read', es: 'Marcar como leído'),
        description:
            'Pushed form. Empty leaves the text action out and shows the '
            'round ones',
      );
      final actionEnabled = context.knobs.boolean(
        label: 'actionEnabled',
        description: 'Pushed form. Off means a null onAction',
        initialValue: true,
      );
      final namesRoute = context.knobs.boolean(
        label: 'namesRoute',
        description: 'Every form. The title names the route that shows it',
      );

      return _onAir(switch (form) {
        AppTopBarVariant.home => AppTopBar.home(
          caption: caption,
          captionLabel: captionLabel,
          onCaption: captionLabel != null && captionEnabled ? _noop : null,
          title: title,
          subtitle: subtitle,
          activityLabel: activityLabel,
          unreadCount: unreadCount,
          onActivity: _noop,
          me: _member(context, initials: initials, joinOrder: joinOrder),
          accountLabel: accountLabel,
          onAccount: _noop,
          namesRoute: namesRoute,
        ),
        AppTopBarVariant.pushed => AppTopBar.pushed(
          title: title,
          backLabel: backLabel,
          onBack: _noop,
          actionLabel: actionLabel,
          onAction: actionEnabled ? _noop : null,
          actions: actionLabel == null || actionLabel.isEmpty
              ? _pushedActions(context).take(actionCount).toList()
              : const [],
          namesRoute: namesRoute,
        ),
        AppTopBarVariant.tab => AppTopBar.tab(
          title: title,
          subtitle: subtitle,
          actions: _actions(context, actionCount),
          namesRoute: namesRoute,
        ),
      });
    },
  );
}

/// The pebble asserts a spoken label, so a hand-edited empty one falls back.
String _nonEmpty(String value, String fallback) =>
    value.isEmpty ? fallback : value;
