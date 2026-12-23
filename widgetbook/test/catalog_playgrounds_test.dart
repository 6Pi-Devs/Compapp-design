import 'dart:convert';
import 'dart:io';

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/catalog.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/catalog_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import 'helpers/playground_knob_cases.dart';

const _knobsGroup = 'knobs';

String _route(String path, Map<String, String> knobs, {bool preview = true}) {
  return Uri(
    path: '/',
    queryParameters: {
      'path': path,
      if (preview) 'preview': '',
      if (knobs.isNotEmpty) _knobsGroup: FieldCodec.encodeQueryGroup(knobs),
    },
  ).toString();
}

/// Opens [path] in preview mode with [knobs] in the URL, as Widgetbook does
/// when a link carries knob values. The app is keyed by the route, so a second
/// call in the same test navigates.
Future<void> _open(
  WidgetTester tester,
  String path, {
  Map<String, String> knobs = const {},
}) async {
  final route = _route(path, knobs);
  await tester.pumpWidget(
    CatalogApp(key: ValueKey(route), initialRoute: route),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Sets a knob the way the knobs panel does and rebuilds the use case.
Future<void> _setKnob(
  WidgetTester tester,
  Finder anchor,
  String knob,
  String value,
) async {
  WidgetbookState.of(tester.element(anchor))
      .updateQueryField(group: _knobsGroup, field: knob, value: value);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Set<String> _registeredKnobs(WidgetTester tester, Finder anchor) =>
    WidgetbookState.of(tester.element(anchor)).knobs.keys.toSet();

/// A generic component is found whatever its type arguments are.
Finder _byClassName(String className) => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString().split('<').first == className,
);

String _pathOf(String component) =>
    collectPlaygrounds(buildCatalog()).entries
        .firstWhere((entry) => entry.key.endsWith('/$component/playground'))
        .value
        .path;

void main() {
  final manifest =
      (jsonDecode(File('../components.json').readAsStringSync())
              as Map<String, dynamic>)['components']
          as List<dynamic>;
  final playgrounds = collectPlaygrounds(buildCatalog());
  final classes = [
    for (final entry in manifest.cast<Map<String, dynamic>>())
      entry['class'] as String,
  ];

  group('every playground builds with its default knobs', () {
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final className = entry['class'] as String;
      final path = entry['playground'] as String;

      testWidgets('$path shows $className', (tester) async {
        await _open(tester, playgrounds[path]!.path);

        expect(_byClassName(className), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('the full catalog builds a knobs panel for every playground', () {
    for (final path in playgrounds.keys) {
      testWidgets(path, (tester) async {
        tester.view.physicalSize = const Size(1600, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          CatalogApp(
            initialRoute: _route(playgrounds[path]!.path, {}, preview: false),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(tester.takeException(), isNull);
        expect(find.text('No Knobs available'), findsNothing);
        expect(find.text('Knobs'), findsWidgets);
      });
    }
  });

  group('every knob is connected to its component', () {
    test('the table covers every component', () {
      expect(playgroundKnobCases.keys.toSet(), classes.toSet());
    });

    for (final MapEntry(key: className, value: cases)
        in playgroundKnobCases.entries) {
      testWidgets('$className registers exactly the knobs the table covers', (
        tester,
      ) async {
        await _open(tester, _pathOf(className));

        expect(
          _registeredKnobs(tester, _byClassName(className)),
          cases.map((knobCase) => knobCase.knob).toSet(),
          reason: 'a knob without a table row, or a row without a knob',
        );
      });

      for (final knobCase in cases) {
        testWidgets(
          '$className knob "${knobCase.knob}" reaches the component',
          (tester) async {
            await _open(tester, _pathOf(className));
            expect(
              () => knobCase.check(tester),
              throwsA(isA<TestFailure>()),
              reason: 'the default must not already satisfy the check',
            );

            await _open(
              tester,
              _pathOf(className),
              knobs: {...knobCase.also, knobCase.knob: knobCase.value},
            );
            knobCase.check(tester);
            expect(tester.takeException(), isNull);

            await _open(tester, _pathOf(className));
            final anchor = _byClassName(className);
            await _setKnob(tester, anchor, knobCase.knob, knobCase.value);
            for (final MapEntry(:key, :value) in knobCase.also.entries) {
              await _setKnob(tester, anchor, key, value);
            }
            knobCase.check(tester);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });

  group('hand-edited values cannot trip a component assert', () {
    for (final (component, knobs) in [
      ('AppCodeInput', {'length': '0'}),
      ('AppCodeInput', {'length': '99'}),
      ('AppBadge', {'count': '-3'}),
      ('AppPebble', {'joinOrder': '-1'}),
      ('AppPebble', {'semanticLabel': ''}),
      ('AppProgressRing', {'value': 'NaN'}),
      ('AppProgressRing', {'value': '7', 'size': '1000'}),
      ('AppFreshnessBar', {'ageDays': '-5'}),
      ('AppIcon', {'size': '0'}),
      ('AppListTransition', {'items': '-3'}),
      ('AppListTransition', {'items': '99'}),
      ('MemberRow', {'joinOrder': '-1'}),
      ('MemberRow', {'semanticLabel': ''}),
      ('EventRibbon', {'semanticLabel': '', 'kind': 'other'}),
      ('TaskRow', {'logAgainSemanticLabel': '', 'ageDays': '-5'}),
      ('RoomChip', {'semanticLabel': ''}),
      (
        'RoomTile',
        {
          'semanticLabel': '',
          'occupants': '9',
          'beacons': '9',
          'tappable': 'true',
        },
      ),
      ('ItemBeacon', {'semanticLabel': '', 'status': 'mine'}),
      ('AppTopBar', {'unreadCount': '-3'}),
      ('AppTopBar', {'accountLabel': ''}),
      ('AppTopBar', {'activityLabel': ''}),
      ('AppTopBar', {'backLabel': '', 'form': 'pushed'}),
      ('AppNavBar', {'selectedIndex': '9'}),
      ('AppNavBar', {'selectedIndex': '4', 'destinations': '2'}),
      ('AppNavBar', {'badgeCount': '-3'}),
      ('AppNavBar', {'label': ''}),
      ('SheetHeader', {'closeLabel': ''}),
      ('AppSnackbar', {'message': ''}),
      ('AppNavBar', {'destinationSemanticLabel': ''}),
      ('AppNavBar', {'destinations': '9'}),
      ('ActivityRow', {'semanticLabel': ''}),
      (
        'ActivityList',
        {
          'unreadEntries': '-3',
          'earlierEntries': '99',
          'moreUnread': '-4',
          'unreadTitle': '',
          'unreadSemanticLabel': '',
          'earlierTitle': '',
          'markAllReadLabel': '',
          'emptyTitle': '',
          'emptyBody': '',
        },
      ),
      (
        'PresencePanel',
        {
          'homeMembers': '-3',
          'awayMembers': '99',
          'invitedMembers': '99',
          'homeTitle': '',
          'awayTitle': '',
          'invitedTitle': '',
          'knockLabel': '',
          'cooldown': 'true',
          'remaining': 'NaN',
          'cooldownLabel': '',
          'remainingLabel': '',
          'cooldownSemanticLabel': '',
        },
      ),
      (
        'PresencePanel',
        {
          'homeMembers': '0',
          'awayMembers': '0',
          'emptyHomeLabel': '',
          'awayEmptyLabel': 'Nobody away',
          'invitedEmptyLabel': 'Nobody invited',
        },
      ),
      (
        'CalendarStrip',
        {
          'startOffset': '-5',
          'todayIndex': '99',
          'events': '9',
          'todayLabel': '',
          'firstEventTitle': '',
          'firstEventLabel': '',
        },
      ),
      (
        'CalendarStrip',
        {'startOffset': '999', 'todayIndex': '-9', 'events': '-2'},
      ),
      (
        'TaskComposer',
        {
          'suggestions': '9',
          'rooms': '-3',
          'items': '99',
          'linkedKind': 'room',
          'linkedIndex': '2',
          'query': '',
          'label': '',
          'suggestionsLabel': '',
          'targetsLabel': '',
          'submitLabel': '',
          'submitting': 'true',
          'helperText': '',
        },
      ),
      (
        'TaskComposer',
        {'rooms': '0', 'items': '0', 'linkedKind': 'item', 'suggestions': '0'},
      ),
      (
        'ShoppingAddField',
        {
          'nameLabel': '',
          'quantityLabel': '',
          'addLabel': '',
          'helperText': '',
          'submitting': 'true',
        },
      ),
      ('ShoppingListSkeleton', {'label': '', 'rows': '99'}),
      ('ShoppingListSkeleton', {'rows': '-3'}),
      (
        'AppFormPage',
        {
          'title': '',
          'backLabel': '',
          'submitLabel': '',
          'submittingLabel': '',
          'submitting': 'true',
        },
      ),
      ('AppFormPage', {'fields': '99'}),
      ('AppFormPage', {'fields': '-3'}),
      ('AppFormPage', {'fields': '0'}),
      ('AppFormPage', {'fields': '0', 'nameError': 'Zed'}),
      ('AppFormPage', {'fields': '1', 'nameError': ''}),
      ('AppFormPage', {'secondaryActions': '99'}),
      ('AppFormPage', {'secondaryActions': '-3'}),
      ('AppFormPage', {'hasBack': 'false', 'backLabel': ''}),
      ('AppFormPage', {'intro': ''}),
      ('AppFormPage', {'intro': 'Zed', 'secondaryActions': '3'}),
      (
        'AppHomeShell',
        {
          'title': '',
          'activityLabel': '',
          'accountLabel': '',
          'navigationLabel': '',
          'subtitle': '',
        },
      ),
      (
        'AppHomeShell',
        {'header': 'tab', 'title': '', 'subtitle': '', 'actions': '0'},
      ),
      ('AppHomeShell', {'header': 'tab', 'actions': '3'}),
      ('AppHomeShell', {'destinations': '99', 'selectedIndex': '99'}),
      ('AppHomeShell', {'destinations': '-3', 'selectedIndex': '-3'}),
      ('AppHomeShell', {'destinations': '2', 'selectedIndex': '3'}),
      ('AppHomeShell', {'unreadCount': '999', 'calendarBadgeCount': '999'}),
      ('AppSheet', {'title': '', 'closeLabel': '', 'primaryLabel': ''}),
      ('AppSheet', {'bodyParagraphs': '99', 'actions': '99'}),
      ('AppSheet', {'bodyParagraphs': '-3', 'actions': '-3'}),
      ('AppSheet', {'secondaryLabel': '', 'actions': '2'}),
      (
        'ItemSheet',
        {
          'memberJoinOrder': '99',
          'title': '',
          'confirmLabel': '',
          'closeLabel': '',
          'memberName': '',
          'memberSemanticLabel': '',
          'usageSubtitle': '',
        },
      ),
      ('ItemSheet', {'mode': 'cooldown', 'message': ''}),
      ('ItemSheet', {'memberIsYou': 'true'}),
      ('ItemSheet', {'memberIsYou': 'true', 'mode': 'cooldown'}),
      ('ItemSheet', {'memberIsYou': 'true', 'mode': 'start'}),
      (
        'RoomEditor',
        {
          'bedrooms': '99',
          'commonAreas': '99',
          'archived': '99',
          'occupants': '99',
          'assignOptions': '99',
          'bedroomsTitle': '',
          'commonAreasTitle': '',
          'archivedTitle': '',
          'addLabel': '',
          'assignLabel': '',
          'editLabel': '',
          'archiveLabel': '',
          'roomAssignLabel': '',
          'subtitle': '',
          'archivedSubtitle': '',
          'restoreLabel': '',
          'assignOpen': 'true',
          'limitMessage': 'The home is full',
        },
      ),
      ('RoomEditor', {'bedrooms': '-3', 'commonAreas': '0', 'archived': '0'}),
      ('RoomEditor', {'bedrooms': '0', 'occupants': '0', 'assignOptions': '0'}),
      (
        'RoomDrawBoard',
        {
          'bedrooms': '99',
          'groupInFourth': '99',
          'statusLabel': '',
          'drawId': '',
          'firstCaption': '',
          'drawAgainLabel': '',
          'applyLabel': '',
          'readOnlyNote': '',
          'isAdmin': 'false',
        },
      ),
      ('RoomDrawBoard', {'bedrooms': '-3', 'groupInFourth': '-4'}),
      ('RoomDrawBoard', {'status': 'applied', 'canDrawAgain': 'false'}),
      (
        'ActivityList',
        {
          'unreadEntries': '0',
          'earlierEntries': '0',
          'emptyTitle': '',
          'emptyBody': '',
        },
      ),
      (
        'CodeCard',
        {
          'code': '',
          'label': '',
          'copyLabel': '',
          'copiedLabel': '',
          'shareLabel': '',
        },
      ),
      (
        'KnockButton',
        {
          'label': '',
          'cooldown': 'true',
          'remaining': 'NaN',
          'cooldownLabel': '',
          'remainingLabel': '',
          'cooldownSemanticLabel': '',
        },
      ),
      (
        'PresenceSwitch',
        {'semanticLabel': '', 'homeLabel': '', 'awayLabel': ''},
      ),
    ]) {
      testWidgets('$component $knobs', (tester) async {
        await _open(tester, _pathOf(component), knobs: knobs);

        expect(_byClassName(component), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('an empty pebble label falls back to the sample', (
      tester,
    ) async {
      await _open(tester, _pathOf('AppPebble'), knobs: {'semanticLabel': ''});

      expect(
        tester.widget<AppPebble>(find.byType(AppPebble)).semanticLabel,
        'Ana',
      );
    });
  });

  group('hand-edited values are normalized, not just accepted', () {
    testWidgets('a member row falls back to the sample label and clamps the '
        'join order', (tester) async {
      await _open(
        tester,
        _pathOf('MemberRow'),
        knobs: {'semanticLabel': '', 'joinOrder': '-1'},
      );
      var row = tester.widget<MemberRow>(find.byType(MemberRow));
      expect(row.member.semanticLabel, 'Ana, you, at home');
      expect(row.member.joinOrder, 0);

      await _open(tester, _pathOf('MemberRow'), knobs: {'joinOrder': '99'});
      row = tester.widget<MemberRow>(find.byType(MemberRow));
      expect(row.member.joinOrder, 7);
    });

    testWidgets('a room tile falls back to the sample label and clamps its '
        'counts', (tester) async {
      await _open(
        tester,
        _pathOf('RoomTile'),
        knobs: {'semanticLabel': '', 'occupants': '9', 'beacons': '-4'},
      );
      final tile = tester.widget<RoomTile>(find.byType(RoomTile));
      expect(tile.semanticLabel, "Ana's room, Ana is home");
      expect(tile.occupants, hasLength(3));
      expect(tile.beacons, isEmpty);

      await _open(tester, _pathOf('RoomTile'), knobs: {'beacons': '9'});
      expect(
        tester.widget<RoomTile>(find.byType(RoomTile)).beacons,
        hasLength(3),
      );
    });

    testWidgets('a draw tile has no beacons and its label holds its name', (
      tester,
    ) async {
      await _open(
        tester,
        _pathOf('RoomTile'),
        knobs: {'draw': 'true', 'beacons': '2', 'semanticLabel': 'Carlos'},
      );
      final tile = tester.widget<RoomTile>(find.byType(RoomTile));
      expect(tile.draw, isTrue);
      expect(tile.beacons, isEmpty);
      expect(tile.semanticLabel, "Ana's room, Carlos");
      expect(tester.takeException(), isNull);
    });

    testWidgets('a task row falls back to the sample label and clamps the '
        'age', (tester) async {
      await _open(
        tester,
        _pathOf('TaskRow'),
        knobs: {'logAgainSemanticLabel': '', 'ageDays': '-5'},
      );
      var row = tester.widget<TaskRow>(find.byType(TaskRow));
      expect(row.logAgainSemanticLabel, 'Log Clean the kitchen again');
      expect(row.task.ageDays, 0);

      await _open(tester, _pathOf('TaskRow'), knobs: {'ageDays': '99'});
      row = tester.widget<TaskRow>(find.byType(TaskRow));
      expect(row.task.ageDays, 30);
    });

    testWidgets('an event ribbon falls back to the sample spoken label', (
      tester,
    ) async {
      await _open(tester, _pathOf('EventRibbon'), knobs: {'semanticLabel': ''});

      expect(
        tester.widget<EventRibbon>(find.byType(EventRibbon)).semanticLabel,
        'Visit, Marta, Saturday',
      );
    });

    testWidgets('an activity row falls back to the sample spoken label', (
      tester,
    ) async {
      await _open(tester, _pathOf('ActivityRow'), knobs: {'semanticLabel': ''});

      expect(
        tester.widget<ActivityRow>(find.byType(ActivityRow)).semanticLabel,
        'Unread. Carlos finished your washer',
      );
    });

    testWidgets('a presence switch falls back to the sample texts', (
      tester,
    ) async {
      await _open(
        tester,
        _pathOf('PresenceSwitch'),
        knobs: {'semanticLabel': '', 'homeLabel': '', 'awayLabel': ''},
      );

      final switcher = tester.widget<PresenceSwitch>(
        find.byType(PresenceSwitch),
      );
      expect(switcher.semanticLabel, 'Your presence');
      expect(switcher.homeLabel, "I'm home");
      expect(switcher.awayLabel, "I'm away");
    });

    testWidgets('a knock button falls back to the sample texts and keeps '
        'the share in range', (tester) async {
      await _open(
        tester,
        _pathOf('KnockButton'),
        knobs: {
          'label': '',
          'cooldown': 'true',
          'remaining': '7',
          'cooldownLabel': '',
          'remainingLabel': '',
          'cooldownSemanticLabel': '',
        },
      );

      final button = tester.widget<KnockButton>(find.byType(KnockButton));
      expect(button.label, "Who's home?");
      expect(button.cooldown!.label, 'Asked');
      expect(button.cooldown!.remainingLabel, '11 min');
      expect(
        button.cooldown!.semanticLabel,
        "Asked who's home. You can ask again in 11 minutes",
      );
      expect(button.cooldown!.ringValue, 1);
    });

    testWidgets('a code card falls back to the sample texts', (tester) async {
      await _open(
        tester,
        _pathOf('CodeCard'),
        knobs: {
          'code': '',
          'label': '',
          'copyLabel': '',
          'copiedLabel': '',
          'shareLabel': '',
          'hint': '',
          'regenerateLabel': '',
        },
      );

      final card = tester.widget<CodeCard>(find.byType(CodeCard));
      expect(card.code, 'K7M4 QX2P');
      expect(card.label, 'Your personal code');
      expect(card.copyLabel, 'Copy code');
      expect(card.copiedLabel, 'Copied');
      expect(card.shareLabel, 'Share code');
      expect(card.hint, isNull, reason: 'an empty hint leaves it out');
      expect(card.regenerateLabel, isNull);
    });

    testWidgets('an item beacon falls back to the sample spoken label', (
      tester,
    ) async {
      await _open(tester, _pathOf('ItemBeacon'), knobs: {'semanticLabel': ''});

      expect(
        tester.widget<ItemBeacon>(find.byType(ItemBeacon)).semanticLabel,
        'Washer, free',
      );
    });
  });

  group('knobs drive the component', () {
    testWidgets('a pebble below s44 takes the badge knobs but draws none', (
      tester,
    ) async {
      await _open(
        tester,
        _pathOf('AppPebble'),
        knobs: {'size': 's36', 'isAdmin': 'true', 'status': 'away'},
      );

      final pebble = tester.widget<AppPebble>(find.byType(AppPebble));
      expect(pebble.size, AppPebbleSize.s36);
      expect(pebble.isAdmin, isTrue);
      expect(find.byType(AppIcon), findsNothing, reason: 'no badges below s44');

      await _setKnob(tester, find.byType(AppPebble), 'size', 's44');

      expect(find.byType(AppIcon), findsWidgets, reason: 'badges from s44 up');
    });

    testWidgets('a badge tone follows its form until the knob is set', (
      tester,
    ) async {
      await _open(tester, _pathOf('AppBadge'), knobs: {'form': 'label'});

      expect(
        tester.widget<AppBadge>(find.byType(AppBadge)).tone,
        AppBadgeTone.soft,
      );
    });

    testWidgets('a freshness age reads right for one day and for many', (
      tester,
    ) async {
      await _open(tester, _pathOf('AppFreshnessBar'), knobs: {'ageDays': '1'});
      expect(find.text('1 day ago'), findsOneWidget);

      await _setKnob(tester, find.byType(AppFreshnessBar), 'ageDays', '4');
      expect(find.text('4 days ago'), findsOneWidget);
    });
  });

  group('stateful atoms stay interactive', () {
    testWidgets('a switch toggles when tapped', (tester) async {
      await _open(tester, _pathOf('AppSwitch'));
      bool value() => tester.widget<AppSwitch>(find.byType(AppSwitch)).value;
      expect(value(), isFalse);

      await tester.tap(find.byType(AppSwitch));
      await tester.pump();

      expect(value(), isTrue);
    });

    testWidgets('a switch knob set before any tap shows at once', (
      tester,
    ) async {
      await _open(tester, _pathOf('AppSwitch'));

      await _setKnob(tester, find.byType(AppSwitch), 'value', 'true');

      expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isTrue);
    });

    testWidgets('a presence switch changes side when tapped', (tester) async {
      await _open(tester, _pathOf('PresenceSwitch'));
      Presence? value() =>
          tester.widget<PresenceSwitch>(find.byType(PresenceSwitch)).value;
      expect(value(), Presence.home);

      await tester.tap(find.byKey(const Key('presence.switch.away')));
      await tester.pump(const Duration(milliseconds: 100));

      expect(value(), Presence.away);
    });

    testWidgets('a presence switch knob set before any tap shows at once', (
      tester,
    ) async {
      await _open(tester, _pathOf('PresenceSwitch'));

      await _setKnob(tester, find.byType(PresenceSwitch), 'value', 'away');

      expect(
        tester.widget<PresenceSwitch>(find.byType(PresenceSwitch)).value,
        Presence.away,
      );
    });

    testWidgets('a code card shows copied when its copy button is tapped', (
      tester,
    ) async {
      await _open(tester, _pathOf('CodeCard'));
      bool copied() => tester.widget<CodeCard>(find.byType(CodeCard)).copied;
      expect(copied(), isFalse);

      await tester.tap(find.byKey(const Key('account.code.copy')));
      await tester.pump();

      expect(copied(), isTrue);
      expect(find.text('Copied'), findsOneWidget);
    });

    testWidgets('a chip selects when tapped', (tester) async {
      await _open(tester, _pathOf('AppChip'));
      bool selected() => tester.widget<AppChip>(find.byType(AppChip)).selected;
      expect(selected(), isFalse);

      await tester.tap(find.byType(AppChip));
      await tester.pump();

      expect(selected(), isTrue);
    });

    testWidgets('a text field takes typing', (tester) async {
      await _open(tester, _pathOf('AppTextField'));

      await tester.enterText(find.byType(EditableText), 'ana@compapp.test');
      await tester.pump();

      expect(find.text('ana@compapp.test'), findsOneWidget);
    });

    testWidgets('a code input takes digits and follows its length knob', (
      tester,
    ) async {
      await _open(tester, _pathOf('AppCodeInput'), knobs: {'length': '4'});
      expect(find.byKey(const Key('codeInput.digit.3')), findsOneWidget);
      expect(find.byKey(const Key('codeInput.digit.4')), findsNothing);

      await tester.enterText(find.byType(EditableText), '12');
      await tester.pump();

      expect(
        find.descendant(
          of: find.byKey(const Key('codeInput.digit.1')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
    });
  });

  group('editing the text knob keeps focus in the knobs panel', () {
    for (final (component, knob) in [
      ('AppTextField', 'text'),
      ('AppCodeInput', 'code'),
    ]) {
      testWidgets('$component with autofocus off', (tester) async {
        tester.view.physicalSize = const Size(1600, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          CatalogApp(
            initialRoute: _route(_pathOf(component), {}, preview: false),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final panelField = find.ancestor(
          of: find.text(knob),
          matching: find.byType(Column),
        );
        final editable = find.descendant(
          of: panelField.first,
          matching: find.byType(EditableText),
        );
        expect(editable, findsOneWidget, reason: 'the "$knob" knob field');

        await tester.enterText(editable, '1');
        await tester.pump();
        await tester.enterText(editable, '12');
        await tester.pump();

        expect(
          tester.widget<EditableText>(editable).focusNode.hasFocus,
          isTrue,
          reason: 'the next keystroke still goes to the knob field',
        );
        final controller = component == 'AppTextField'
            ? tester.widget<AppTextField>(find.byType(AppTextField)).controller
            : tester.widget<AppCodeInput>(find.byType(AppCodeInput)).controller;
        expect(controller!.text, '12', reason: 'the preview shows the text');
      });
    }
  });
}
