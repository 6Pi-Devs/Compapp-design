import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bar_host.dart';
import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/painted_pixels.dart';
import '../helpers/word_breaks.dart';

void _noop() {}

const _me = MemberView(
  id: 'ana',
  name: 'Ana (you)',
  initials: 'A',
  joinOrder: 0,
  semanticLabel: 'Ana, you, at home',
  isYou: true,
);

AppTopBar _home({
  String title = 'Calle Luna 12',
  String? subtitle = '2 home · 1 away',
  int unread = 3,
  VoidCallback? onActivity = _noop,
  VoidCallback? onAccount = _noop,
}) => AppTopBar.home(
  title: title,
  subtitle: subtitle,
  activityLabel: 'Activity, $unread unread',
  unreadCount: unread,
  onActivity: onActivity ?? _noop,
  me: _me,
  accountLabel: 'Your account',
  onAccount: onAccount ?? _noop,
);

AppTopBar _pushed({
  String title = 'Activity',
  String? actionLabel = 'Mark all as read',
  VoidCallback? onAction = _noop,
  VoidCallback onBack = _noop,
}) => AppTopBar.pushed(
  title: title,
  backLabel: 'Back',
  onBack: onBack,
  actionLabel: actionLabel,
  onAction: onAction,
);

Finder _key(String part) => find.byKey(Key('topBar.$part'));

SemanticsNode _node(WidgetTester tester, String part) =>
    tester.getSemantics(_key(part));

void main() {
  group('home', () {
    testWidgets('shows the title, the subtitle, the bell and the account', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_home()));

      expect(find.text('Calle Luna 12'), findsOneWidget);
      expect(find.text('2 home · 1 away'), findsOneWidget);
      expect(_key('activity'), findsOneWidget);
      expect(_key('account'), findsOneWidget);
      expect(find.byType(AppPebble), findsOneWidget);
      expect(_key('back'), findsNothing);
      expect(_key('action'), findsNothing);
    });

    testWidgets('a null or empty subtitle leaves the line out', (tester) async {
      for (final subtitle in <String?>[null, '']) {
        await tester.pumpWidget(barHost(_home(subtitle: subtitle)));

        expect(_key('subtitle'), findsNothing, reason: '"$subtitle"');
      }
    });

    testWidgets('the bell badge shows the count and is gone at zero', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_home()));
      expect(tester.widget<AppBadge>(find.byType(AppBadge)).count, 3);

      await tester.pumpWidget(barHost(_home(unread: 120)));
      expect(find.text('99+'), findsOneWidget);

      await tester.pumpWidget(barHost(_home(unread: 0)));
      expect(find.byType(AppBadge), findsNothing);
    });

    testWidgets('the bell and the back button are Glass, Clay under reduce '
        'transparency', (tester) async {
      for (final bar in [_home(), _pushed()]) {
        final round = bar.variant == AppTopBarVariant.home
            ? _key('activity')
            : _key('back');
        await tester.pumpWidget(barHost(bar));
        expect(
          find.descendant(of: round, matching: find.byType(BackdropFilter)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(AppTopBar),
            matching: find.byType(AppGlassGroup),
          ),
          findsOneWidget,
          reason: 'the round buttons share one backdrop',
        );

        await tester.pumpWidget(
          barHost(AppAccessibilityScope(reduceTransparency: true, child: bar)),
        );
        expect(
          find.descendant(of: round, matching: find.byType(BackdropFilter)),
          findsNothing,
        );
      }
    });

    testWidgets('rejects a negative unread count in debug', (tester) async {
      expect(() => _home(unread: -1), throwsAssertionError);
    });

    testWidgets('the bell and the account call their callbacks', (
      tester,
    ) async {
      var bell = 0;
      var account = 0;
      await tester.pumpWidget(
        barHost(_home(onActivity: () => bell++, onAccount: () => account++)),
      );

      await tester.tap(_key('activity'));
      await tester.tap(_key('account'));

      expect((bell, account), (1, 1));
    });
  });

  group('pushed', () {
    testWidgets('shows the back button, the title and the action', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_pushed()));

      expect(_key('back'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('Mark all as read'), findsOneWidget);
      expect(_key('activity'), findsNothing);
      expect(_key('account'), findsNothing);
    });

    testWidgets('hugs its content instead of filling the height', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_pushed()));
      expect(tester.getSize(find.byType(AppTopBar)).height, lessThan(200));

      await tester.pumpWidget(barHost(_home()));
      expect(tester.getSize(find.byType(AppTopBar)).height, lessThan(200));
    });

    testWidgets('a null or empty actionLabel leaves the action out', (
      tester,
    ) async {
      for (final label in <String?>[null, '']) {
        await tester.pumpWidget(barHost(_pushed(actionLabel: label)));

        expect(_key('action'), findsNothing, reason: '"$label"');
      }
    });

    testWidgets('the text action is iris-deep, readable on every Air light', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_pushed()));

      final action = tester.renderObject<RenderParagraph>(
        find.text('Mark all as read'),
      );
      expect(action.text.style?.color, AppColors.light.irisDeep);
    });

    testWidgets('a null onAction disables the action', (tester) async {
      await tester.pumpWidget(barHost(_pushed(onAction: null)));

      expect(tester.widget<TextButton>(_key('action')).onPressed, isNull);
      expect(
        _node(tester, 'action'),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
    });

    testWidgets('the back button draws the back glyph and the bell its own', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_pushed()));
      expect(
        tester
            .widget<AppIcon>(
              find.descendant(of: _key('back'), matching: find.byType(AppIcon)),
            )
            .icon,
        AppIcons.back,
      );

      await tester.pumpWidget(barHost(_home()));
      expect(
        tester
            .widget<AppIcon>(
              find.descendant(
                of: _key('activity'),
                matching: find.byType(AppIcon),
              ),
            )
            .icon,
        AppIcons.bell,
      );
    });

    testWidgets('back and action call their callbacks', (tester) async {
      var back = 0;
      var action = 0;
      await tester.pumpWidget(
        barHost(_pushed(onBack: () => back++, onAction: () => action++)),
      );

      await tester.tap(_key('back'));
      await tester.tap(_key('action'));

      expect((back, action), (1, 1));
    });
  });

  group('semantics', () {
    testWidgets('the title names the route only when asked to', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (bar, label) in [(_home(), 'home'), (_pushed(), 'pushed')]) {
        await tester.pumpWidget(barHost(bar));
        final title = find.byKey(const Key('topBar.title'));

        expect(
          tester.getSemantics(title).flagsCollection.namesRoute,
          isFalse,
          reason: label,
        );
      }

      await tester.pumpWidget(
        barHost(
          AppTopBar.home(
            title: 'Calle Luna 12',
            activityLabel: 'Activity',
            unreadCount: 0,
            onActivity: () {},
            me: _me,
            accountLabel: 'Your account',
            onAccount: () {},
            namesRoute: true,
          ),
        ),
      );
      final home = tester.getSemantics(find.byKey(const Key('topBar.title')));
      expect(home.flagsCollection.namesRoute, isTrue);
      expect(home.flagsCollection.isHeader, isTrue);

      await tester.pumpWidget(
        barHost(
          AppTopBar.pushed(
            title: 'Activity',
            backLabel: 'Back',
            onBack: () {},
            namesRoute: true,
          ),
        ),
      );
      final pushed = tester.getSemantics(find.byKey(const Key('topBar.title')));
      expect(pushed.flagsCollection.namesRoute, isTrue);
      expect(pushed.label, 'Activity');
      handle.dispose();
    });

    testWidgets('the title is a heading and the subtitle is plain text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_home()));

      expect(
        tester.getSemantics(find.text('Calle Luna 12')),
        isSemantics(label: 'Calle Luna 12', isHeader: true),
      );
      final subtitle = tester.getSemantics(find.text('2 home · 1 away'));
      expect(subtitle.label, '2 home · 1 away');
      expect(subtitle.flagsCollection.isHeader, isFalse);
      handle.dispose();
    });

    testWidgets('the pushed title is a heading too', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_pushed()));

      expect(
        tester.getSemantics(find.text('Activity')),
        isSemantics(label: 'Activity', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('the bell is one focusable button that reads the count once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_home()));

      final node = _node(tester, 'activity');
      expect(
        node,
        isSemantics(
          label: 'Activity, 3 unread',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      final spoken = labeledNodes(tester).map((n) => n.label).toList();
      expect(spoken.where((label) => label.contains('3')), [
        'Activity, 3 unread',
      ], reason: 'the badge text is not a second node');
      expect(spoken, isNot(contains('3')));
      handle.dispose();
    });

    testWidgets('the account is one focusable button named by its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_home()));

      expect(
        _node(tester, 'account'),
        isSemantics(
          label: 'Your account',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      expect(
        labeledNodes(tester).where((n) => n.label == 'Your account'),
        hasLength(1),
        reason: 'the pebble image is merged into the button, not a sibling',
      );
      handle.dispose();
    });

    testWidgets('the button reads the action, not the member', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_home()));

      final spoken = [for (final n in labeledNodes(tester)) n.label];
      expect(spoken, contains('Your account'));
      expect(spoken, isNot(contains(_me.semanticLabel)));
      expect(spoken, isNot(contains(_me.name)));
      handle.dispose();
    });

    testWidgets('back and action are focusable buttons named by their text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_pushed()));

      expect(
        _node(tester, 'back'),
        isSemantics(
          label: 'Back',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      expect(
        _node(tester, 'action'),
        isSemantics(
          label: 'Mark all as read',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a bar passes the Flutter tap target guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final bar in [_home(), _pushed()]) {
        await tester.pumpWidget(barHost(bar));

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });
  });

  group('targets', () {
    testWidgets('every button has a 48 hit area around 44 drawn', (
      tester,
    ) async {
      for (final (bar, parts) in [
        (_home(), ['activity', 'account']),
        (_pushed(), ['back', 'action']),
      ]) {
        await tester.pumpWidget(barHost(bar));

        for (final part in parts) {
          // The button is padded to 48 for the hit area; the Material inside
          // it is the drawn shape.
          final drawn = tester.getSize(
            find
                .descendant(of: _key(part), matching: find.byType(Material))
                .first,
          );
          expect(
            drawn.width,
            greaterThanOrEqualTo(AppSizes.minDrawn),
            reason: part,
          );
          expect(
            drawn.height,
            greaterThanOrEqualTo(AppSizes.minDrawn),
            reason: part,
          );
          final semantics = _node(tester, part).rect;
          expect(
            semantics.width,
            greaterThanOrEqualTo(AppSizes.minTarget),
            reason: '$part hit width',
          );
          expect(
            semantics.height,
            greaterThanOrEqualTo(AppSizes.minTarget),
            reason: '$part hit height',
          );
        }
      }
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      test('text reaches 4.5:1 and boundaries 3:1 ($name)', () {
        final scheme = theme.colorScheme;
        expectContrast(
          {
            'title/ground': (scheme.onSurface, scheme.surface),
            'subtitle/ground': (scheme.onSurfaceVariant, scheme.surface),
            'bell glyph/surface': (
              scheme.onSurface,
              scheme.surfaceContainerLowest,
            ),
            'back glyph/ground': (scheme.onSurface, scheme.surface),
            'action/ground': (scheme.primary, scheme.surface),
          },
          minimum: 4.5,
          reason: name,
        );
        expectContrast(
          {
            'bell boundary/ground': (scheme.outline, scheme.surface),
            'focus ring/ground': (scheme.onSurface, scheme.surface),
          },
          minimum: 3,
          reason: name,
        );
      });

      testWidgets('the painted title and subtitle keep it ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(barHost(_home(), theme: theme));
        final scheme = theme.colorScheme;

        final title = tester.widget<Text>(find.text('Calle Luna 12'));
        final subtitle = tester.widget<Text>(find.text('2 home · 1 away'));
        expect(title.style!.color, scheme.onSurface);
        expect(subtitle.style!.color, scheme.onSurfaceVariant);
      });
    }
  });

  group('right to left', () {
    testWidgets(
      'the home bar mirrors: title at the right, account at the left',
      (tester) async {
        await tester.pumpWidget(barHost(_home()));
        final ltrTitle = tester.getCenter(find.text('Calle Luna 12')).dx;
        final ltrAccount = tester.getCenter(_key('account')).dx;
        final ltrBell = tester.getCenter(_key('activity')).dx;

        await tester.pumpWidget(barHost(_home(), direction: TextDirection.rtl));

        expect(
          tester.getTopRight(find.text('Calle Luna 12')).dx,
          greaterThan(180),
        );
        expect(ltrTitle, lessThan(180));
        expect(tester.getCenter(_key('account')).dx, lessThan(180));
        expect(ltrAccount, greaterThan(180));
        expect(
          tester.getCenter(_key('activity')).dx,
          lessThan(tester.getCenter(find.text('Calle Luna 12')).dx),
        );
        expect(ltrBell, lessThan(ltrAccount));
        expect(
          tester.getCenter(_key('activity')).dx,
          greaterThan(tester.getCenter(_key('account')).dx),
          reason: 'the bell stays next to the title, the account at the end',
        );
      },
    );

    testWidgets(
      'the pushed bar mirrors: back at the right, action at the left',
      (tester) async {
        await tester.pumpWidget(barHost(_pushed()));
        expect(tester.getCenter(_key('back')).dx, lessThan(180));
        expect(tester.getCenter(_key('action')).dx, greaterThan(180));

        await tester.pumpWidget(
          barHost(_pushed(), direction: TextDirection.rtl),
        );

        expect(tester.getCenter(_key('back')).dx, greaterThan(180));
        expect(tester.getCenter(_key('action')).dx, lessThan(180));
      },
    );

    testWidgets('the back arrow points the other way', (tester) async {
      final flipped = find.descendant(
        of: _key('back'),
        matching: find.byWidgetPredicate(
          (widget) => widget is Transform && widget.transform.storage[0] == -1,
        ),
      );
      await tester.pumpWidget(barHost(_pushed()));
      expect(flipped, findsNothing);

      await tester.pumpWidget(barHost(_pushed(), direction: TextDirection.rtl));

      expect(flipped, findsOneWidget);
    });

    testWidgets(
      'the badge hangs at the top end of the bell in both directions',
      (tester) async {
        await tester.pumpWidget(barHost(_home()));
        final ltrBell = tester.getRect(_key('activity'));
        expect(
          tester.getCenter(find.byType(AppBadge)).dx,
          greaterThan(ltrBell.center.dx),
        );

        await tester.pumpWidget(barHost(_home(), direction: TextDirection.rtl));
        final rtlBell = tester.getRect(_key('activity'));

        expect(
          tester.getCenter(find.byType(AppBadge)).dx,
          lessThan(rtlBell.center.dx),
        );
      },
    );
  });

  group('semantics under a grouping parent', () {
    // A `Card`, a list item and a `Semantics(container: true)` all group what
    // is inside them. The bar must keep its heading and its buttons apart.
    final parents = <String, Widget Function(Widget)>{
      'a Card': (bar) => Card(child: bar),
      'a ListView item': (bar) =>
          SizedBox(height: 400, child: ListView(children: [bar])),
      'a Semantics container': (bar) => Semantics(container: true, child: bar),
      'a Column': (bar) => Column(children: [bar]),
    };

    for (final MapEntry(key: name, value: wrap) in parents.entries) {
      testWidgets('the home title stays a heading of its own in $name', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(barHost(wrap(_home())));

        final heading = tester.getSemantics(find.text('Calle Luna 12'));
        expect(heading.label, 'Calle Luna 12', reason: 'not merged with more');
        expect(heading.flagsCollection.isHeader, isTrue);
        expect(heading.childrenCount, 0);
        expect(
          tester.getSemantics(find.text('2 home · 1 away')).label,
          '2 home · 1 away',
        );
        expect(
          _node(tester, 'activity').getSemanticsData().label,
          'Activity, 3 unread',
        );
        expect(
          _node(tester, 'activity').getSemanticsData().flagsCollection.isHeader,
          isFalse,
        );
        handle.dispose();
      });

      testWidgets('the pushed title is a heading and the buttons are not its '
          'children in $name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(barHost(wrap(_pushed())));

        final heading = tester.getSemantics(find.text('Activity'));
        expect(heading.label, 'Activity');
        expect(heading.flagsCollection.isHeader, isTrue);
        expect(heading.childrenCount, 0);
        for (final part in ['back', 'action']) {
          final node = _node(tester, part);
          final data = node.getSemanticsData();
          expect(data.flagsCollection.isButton, isTrue, reason: part);
          expect(data.flagsCollection.isHeader, isFalse, reason: part);
          var ancestor = node.parent;
          while (ancestor != null) {
            expect(ancestor.flagsCollection.isHeader, isFalse, reason: part);
            ancestor = ancestor.parent;
          }
        }
        handle.dispose();
      });
    }

    testWidgets('the pushed bar reads the heading before the buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_pushed()));

      final group = tester.getSemantics(find.text('Activity')).parent!;
      final order = [
        for (final node in group.debugListChildrenInOrder(
          DebugSemanticsDumpOrder.traversalOrder,
        ))
          node.getSemanticsData().label,
      ];

      expect(order, ['Activity', 'Back', 'Mark all as read']);
      handle.dispose();
    });
  });

  group('painted glyphs and borders', () {
    for (final (name, theme) in themes) {
      testWidgets('the back glyph is ink, not the primary green ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(barHost(_pushed(), theme: theme));
        await tester.pumpAndSettle();
        final icon = find.descendant(
          of: _key('back'),
          matching: find.byType(AppIcon),
        );

        final pixels = await paintedPixels(
          tester,
          barBoundaryKey,
          region: inBarHost(tester, icon),
        );

        expect(
          countPixels(pixels, theme.colorScheme.onSurface),
          greaterThan(3),
          reason: name,
        );
        expect(countPixels(pixels, theme.colorScheme.primary), 0, reason: name);
      });

      testWidgets('the bell glyph is ink ($name)', (tester) async {
        await tester.pumpWidget(barHost(_home(unread: 0), theme: theme));
        await tester.pumpAndSettle();
        final scheme = theme.colorScheme;
        final icon = find.descendant(
          of: _key('activity'),
          matching: find.byType(AppIcon),
        );

        final glyph = await paintedPixels(
          tester,
          barBoundaryKey,
          region: inBarHost(tester, icon),
        );

        expect(countPixels(glyph, scheme.onSurface), greaterThan(3));
        expect(countPixels(glyph, scheme.primary), 0, reason: name);
      });
    }

    testWidgets('the pushed action label is font.label-sm: 14 and 700', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_pushed()));

      final style = tester
          .renderObject<RenderParagraph>(find.text('Mark all as read'))
          .text
          .style!;
      expect(style.fontSize, AppTypography.labelSm.fontSize);
      expect(style.fontSize, 14);
      expect(style.fontWeight, FontWeight.w700);
    });
  });

  group('inset and asserts', () {
    testWidgets('both bars start below the status bar inset', (tester) async {
      for (final bar in [_home(), _pushed()]) {
        await tester.pumpWidget(barHost(bar));
        final plain = tester.getSize(find.byType(AppTopBar)).height;
        final plainTitle = tester.getTopLeft(_key('title')).dy;

        await tester.pumpWidget(
          barHost(bar, padding: const EdgeInsets.only(top: 40)),
        );

        expect(tester.getSize(find.byType(AppTopBar)).height, plain + 40);
        expect(tester.getTopLeft(_key('title')).dy, plainTitle + 40);
      }
    });

    testWidgets('the account pebble is drawn from the member', (tester) async {
      const other = MemberView(
        id: 'bo',
        name: 'Bo',
        initials: 'BO',
        joinOrder: 3,
        semanticLabel: 'Bo',
      );
      AppTopBar bar(MemberView me) => AppTopBar.home(
        title: 'T',
        activityLabel: 'Activity',
        unreadCount: 0,
        onActivity: _noop,
        me: me,
        accountLabel: 'Your account',
        onAccount: _noop,
      );

      await tester.pumpWidget(barHost(bar(_me)));
      var pebble = tester.widget<AppPebble>(find.byType(AppPebble));
      expect(
        (pebble.initials, pebble.joinOrder, pebble.isYou),
        ('A', 0, false),
      );

      await tester.pumpWidget(barHost(bar(other)));
      pebble = tester.widget<AppPebble>(find.byType(AppPebble));
      expect(
        (pebble.initials, pebble.joinOrder, pebble.isYou),
        ('BO', 3, false),
      );
      expect(pebble.semanticLabel, 'Your account');
    });

    testWidgets('a spoken label is never empty', (tester) async {
      expect(
        () => AppTopBar.home(
          title: 'T',
          activityLabel: 'Activity',
          unreadCount: 0,
          onActivity: _noop,
          me: _me,
          accountLabel: '',
          onAccount: _noop,
        ),
        throwsAssertionError,
      );
      expect(
        () => AppTopBar.home(
          title: 'T',
          activityLabel: '',
          unreadCount: 0,
          onActivity: _noop,
          me: _me,
          accountLabel: 'Your account',
          onAccount: _noop,
        ),
        throwsAssertionError,
      );
      expect(
        () => AppTopBar.pushed(title: 'T', backLabel: '', onBack: _noop),
        throwsAssertionError,
      );
    });
  });

  group('last fixes', () {
    setUpAll(loadBundledFonts);

    testWidgets(
      'hugs its content in a bounded parent at 1.0x, 1.31x and 2.0x',
      (tester) async {
        final parents = <String, Widget Function(Widget)>{
          'Align': (bar) => Align(alignment: Alignment.topLeft, child: bar),
          'Stack': (bar) => Stack(children: [bar]),
          'Column': (bar) => Column(children: [bar]),
          'SafeArea + Align': (bar) => SafeArea(
            child: Align(alignment: Alignment.topLeft, child: bar),
          ),
        };
        for (final MapEntry(key: name, value: wrap) in parents.entries) {
          for (final scale in [1.0, 1.31, 2.0]) {
            for (final bar in [_home(), _pushed()]) {
              await tester.pumpWidget(barHost(wrap(bar), textScale: scale));

              final height = tester.getSize(find.byType(AppTopBar)).height;
              expect(
                height,
                lessThan(500),
                reason: '$name ${bar.variant.name} at ${scale}x',
              );
              expect(tester.takeException(), isNull);
            }
          }
        }
      },
    );

    testWidgets('the home bar reads title, subtitle, bell, account in order', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final subtitle in ['2 home', 'Todos fuera', 'Solo tú']) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            barHost(
              Card(child: _home(subtitle: subtitle)),
              direction: direction,
            ),
          );

          final group = tester.getSemantics(_key('title')).parent!;
          final order = [
            for (final node in group.debugListChildrenInOrder(
              DebugSemanticsDumpOrder.traversalOrder,
            ))
              node.getSemanticsData().label,
          ];

          expect(order, [
            'Calle Luna 12',
            subtitle,
            'Activity, 3 unread',
            'Your account',
          ], reason: '$subtitle $direction');
        }
      }
      handle.dispose();
    });

    testWidgets('a loose text beside the bar in a Card does not swallow the '
        'subtitle', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        barHost(Card(child: Column(children: [_home(), const Text('Loose')]))),
      );

      expect(
        tester.getSemantics(find.text('2 home · 1 away')).label,
        '2 home · 1 away',
      );
      expect(tester.getSemantics(find.text('Loose')).label, 'Loose');
      handle.dispose();
    });

    for (final (name, theme) in themes) {
      testWidgets('the account pebble paints no "you" ring ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(barHost(_home(), theme: theme));
        await tester.pumpAndSettle();
        final colors = theme.extension<AppColors>()!;
        final pebble = inBarHost(tester, find.byType(AppPebble));

        // The ring of an `isYou` orb sits 2 px inside the edge: the pixels
        // there are the member light, not the dark ring. The trailing side,
        // past the highlight of the Light, is the plain colour.
        final band = await paintedPixels(
          tester,
          barBoundaryKey,
          region: Rect.fromLTWH(pebble.right - 4, pebble.center.dy, 2, 1),
        );

        expect(tester.widget<AppPebble>(find.byType(AppPebble)).isYou, isFalse);
        expect(countPixels(band, colors.onLight), 0, reason: name);
        expect(countPixels(band, colors.lightAt(0)), band.length, reason: name);
      });
    }
  });

  group('pushed title beside the action', () {
    setUpAll(loadBundledFonts);

    for (final (name, theme) in [
      ('light', CompappTheme.light),
      ('dark', CompappTheme.dark),
    ]) {
      testWidgets('"Invitations" beside "Invite" is one line at 390 ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          barHost(
            _pushed(title: 'Invitations', actionLabel: 'Invite'),
            theme: theme,
            width: 390,
          ),
        );

        final title = tester.getSize(_key('title'));
        final single = (TextPainter(
          text: TextSpan(
            text: 'Invitations',
            style: tester.widget<Text>(_key('title')).style,
          ),
          textDirection: TextDirection.ltr,
        )..layout()).height;
        expect(title.height, single);
        expectNoMidWordBreaks(tester, _key('title'));
        expect(
          tester.getRect(_key('title')).right,
          lessThanOrEqualTo(tester.getRect(_key('action')).left),
        );
      });
    }

    testWidgets('a long title beside an action wraps at word boundaries', (
      tester,
    ) async {
      await tester.pumpWidget(
        barHost(
          _pushed(
            title: 'What the flat did over this long week',
            actionLabel: 'Mark everything as read',
          ),
          width: 390,
        ),
      );

      expect(tester.takeException(), isNull);
      expectNoMidWordBreaks(tester, _key('title'));
      expectNoMidWordBreaks(
        tester,
        find.descendant(of: _key('action'), matching: find.byType(Text)),
      );
      expect(tester.getSize(_key('title')).height, greaterThan(36));
    });
  });

  group('pushed title under the back button', () {
    setUpAll(loadBundledFonts);

    const title = 'Invitar a una persona';

    AppTopBar bar({
      String title = title,
      String? actionLabel,
      List<TopBarAction> actions = const [],
    }) => AppTopBar.pushed(
      title: title,
      backLabel: 'Atrás',
      onBack: _noop,
      actionLabel: actionLabel,
      onAction: _noop,
      actions: actions,
    );

    const invite = TopBarAction(
      id: 'invite',
      icon: AppIcons.invite,
      semanticLabel: 'Invitaciones',
      onPressed: _noop,
    );

    void expectUnderBack(WidgetTester tester, {required String reason}) {
      expectNoMidWordBreaks(tester, _key('title'), reason: reason);
      expect(
        tester.getRect(_key('title')).top,
        greaterThanOrEqualTo(tester.getRect(_key('back')).bottom),
        reason: reason,
      );
      expect(tester.takeException(), isNull, reason: reason);
    }

    testWidgets('at 2.0 and 390 the title takes the full width and breaks '
        'only between words', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          barHost(bar(), width: 390, textScale: 2, direction: direction),
        );

        expectUnderBack(tester, reason: '$direction');
        expect(
          tester.getSize(_key('title')).width,
          390 - AppSpacing.md - AppSpacing.sm,
        );
        // The side padding of the bar does not mirror.
        final back = tester.getRect(_key('back'));
        direction == TextDirection.ltr
            ? expect(back.left, AppSpacing.md)
            : expect(back.right, 390 - AppSpacing.sm);
      }
    });

    testWidgets('a text action stays beside the back button', (tester) async {
      await tester.pumpWidget(
        barHost(bar(actionLabel: 'Invitar'), width: 390, textScale: 2),
      );

      expectUnderBack(tester, reason: 'text action');
      expect(
        tester.getCenter(_key('action')).dy,
        tester.getCenter(_key('back')).dy,
      );
      expect(tester.getRect(_key('action')).right, 390 - AppSpacing.sm);
    });

    testWidgets('round actions stay under the title', (tester) async {
      await tester.pumpWidget(
        barHost(bar(actions: [invite]), width: 390, textScale: 2),
      );

      expectUnderBack(tester, reason: 'round action');
      expect(
        tester.getRect(_key('action.invite')).top,
        greaterThanOrEqualTo(tester.getRect(_key('title')).bottom),
      );
    });

    testWidgets('at the default scale the title stays beside the back button', (
      tester,
    ) async {
      for (final actionLabel in [null, 'Invitar']) {
        await tester.pumpWidget(
          barHost(bar(actionLabel: actionLabel), width: 390),
        );

        final back = tester.getRect(_key('back'));
        final text = tester.getRect(_key('title'));
        expect(text.left, back.right + 12, reason: '$actionLabel');
        expect(text.center.dy, back.center.dy, reason: '$actionLabel');
        expectNoMidWordBreaks(tester, _key('title'));
      }
    });

    testWidgets('no word breaks at any width that holds it, also in bold', (
      tester,
    ) async {
      for (final bold in [false, true]) {
        for (var width = 420.0; width <= 480; width += 4) {
          for (final actionLabel in [null, 'Invitar']) {
            await tester.pumpWidget(
              barHost(
                Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(boldText: bold),
                    child: bar(actionLabel: actionLabel),
                  ),
                ),
                width: width,
                textScale: 2,
              ),
            );

            expectNoMidWordBreaks(
              tester,
              _key('title'),
              bold: bold,
              reason: '$width $bold $actionLabel',
            );
          }
        }
      }
    });

    // The width on screen over the width of layout: 1 for a title that is not
    // scaled.
    double shrink(WidgetTester tester) =>
        tester.getRect(_key('title')).width /
        tester.getSize(_key('title')).width;

    void expectFillsBar(
      WidgetTester tester, {
      required double width,
      required double end,
      required String reason,
    }) {
      expectUnderBack(tester, reason: reason);
      expect(shrink(tester), lessThan(1), reason: reason);
      final text = tester.getRect(_key('title'));
      expect(
        text.left,
        moreOrLessEquals(AppSpacing.md, epsilon: 1),
        reason: reason,
      );
      expect(
        text.right,
        moreOrLessEquals(width - end, epsilon: 1),
        reason: reason,
      );
    }

    testWidgets('a word wider than the whole bar shrinks to fill it', (
      tester,
    ) async {
      await tester.pumpWidget(
        barHost(bar(title: 'Electrodomésticos'), width: 320, textScale: 2),
      );

      expectFillsBar(
        tester,
        width: 320,
        end: AppSpacing.sm,
        reason: 'one word',
      );
    });

    testWidgets('at 3.1 and 390 a long word shrinks the title, and it breaks '
        'only between words', (tester) async {
      for (final direction in TextDirection.values) {
        for (final (actionLabel, actions, end) in [
          (null, const <TopBarAction>[], AppSpacing.sm),
          ('Invitar', const <TopBarAction>[], AppSpacing.sm),
          (null, [invite], AppSpacing.md),
        ]) {
          await tester.pumpWidget(
            barHost(
              bar(
                title: 'Sorteo de habitaciones',
                actionLabel: actionLabel,
                actions: actions,
              ),
              width: 390,
              textScale: 3.1,
              direction: direction,
            ),
          );

          expectFillsBar(
            tester,
            width: 390,
            end: end,
            reason: '$direction $actionLabel ${actions.length}',
          );
        }
      }
    });

    testWidgets('a title whose words fit is not scaled', (tester) async {
      for (final textScale in [1.0, 2.0]) {
        await tester.pumpWidget(
          barHost(bar(), width: 390, textScale: textScale),
        );

        expect(shrink(tester), 1, reason: '$textScale');
      }
    });

    testWidgets(
      'a word a fraction of a pixel short of the bar keeps its size',
      (tester) async {
        const word = 'Electrodomésticos';
        await tester.pumpWidget(
          barHost(bar(title: word), width: 800, textScale: 2),
        );
        final longest = tester
            .renderObject<RenderBox>(_key('title'))
            .getMaxIntrinsicWidth(double.infinity);

        await tester.pumpWidget(
          barHost(
            bar(title: word),
            width: longest + AppSpacing.md + AppSpacing.sm,
            textScale: 2,
          ),
        );

        expect(shrink(tester), 1);
        expectNoMidWordBreaks(tester, _key('title'));
      },
    );

    testWidgets('the intrinsic height is the laid out height', (tester) async {
      for (final textScale in [1.0, 2.0, 3.1]) {
        for (final (actionLabel, actions) in [
          (null, const <TopBarAction>[]),
          ('Invitar', const <TopBarAction>[]),
          (null, [invite]),
        ]) {
          await tester.pumpWidget(
            barHost(
              bar(
                title: textScale > 2 ? 'Sorteo de habitaciones' : title,
                actionLabel: actionLabel,
                actions: actions,
              ),
              width: 390,
              textScale: textScale,
            ),
          );

          final box = tester.renderObject<RenderBox>(find.byType(AppTopBar));
          final reason = '$textScale $actionLabel ${actions.length}';
          expect(
            box.getMinIntrinsicHeight(390),
            box.size.height,
            reason: reason,
          );
          expect(
            box.getMaxIntrinsicHeight(390),
            box.size.height,
            reason: reason,
          );
          expect(
            box.getDryLayout(const BoxConstraints(maxWidth: 390)).height,
            box.size.height,
            reason: reason,
          );
        }
      }
    });
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const longTitle =
        'El piso compartido de la calle Doctor Fleming, número doce';
    const longSubtitle = '2 personas en casa y 1 persona fuera hasta mañana';

    testWidgets('the home bar grows and nothing overflows or clips', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_home()));
      final base = tester.getSize(find.byType(AppTopBar));

      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          barHost(
            _home(title: longTitle, subtitle: longSubtitle, unread: 120),
            textScale: 2,
            direction: direction,
          ),
        );

        expect(tester.takeException(), isNull, reason: '$direction');
        final bar = tester.getRect(find.byType(AppTopBar));
        expect(bar.height, greaterThan(base.height));
        expect(bar.width, 360);
        for (final text in [longTitle, longSubtitle]) {
          final rect = tester.getRect(find.text(text));
          expect(bar.contains(rect.topLeft), isTrue, reason: text);
          expect(bar.contains(rect.bottomRight), isTrue, reason: text);
        }
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(longTitle),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(
          tester.getRect(find.text(longTitle)).right,
          lessThanOrEqualTo(tester.getRect(_key('activity')).left + 360),
        );
      }
    });

    testWidgets('a long name in the greeting shrinks it instead of '
        'breaking, and the buttons stay', (tester) async {
      const greeting = 'Buenas noches, Bartholomew';
      double shrink() =>
          tester.getRect(_key('title')).width /
          tester.getSize(_key('title')).width;

      for (final textScale in [1.15, 1.29, 3.1]) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            barHost(
              _home(title: greeting),
              width: 320,
              textScale: textScale,
              direction: direction,
            ),
          );

          final reason = '$textScale $direction';
          final title = tester.getRect(_key('title'));
          final bell = tester.getRect(_key('activity'));
          expect(tester.takeException(), isNull, reason: reason);
          expectNoMidWordBreaks(tester, _key('title'), reason: reason);
          expect(shrink(), lessThan(1), reason: reason);
          expect(
            bell.top,
            textScale < 1.3
                ? lessThan(title.bottom)
                : greaterThanOrEqualTo(title.bottom),
            reason: reason,
          );
          expect(title.overlaps(bell), isFalse, reason: reason);
        }
      }

      await tester.pumpWidget(barHost(_home(title: 'Hola, Ana'), width: 320));

      expect(shrink(), 1);
    });

    testWidgets(
      'no word of the title or subtitle breaks at 1.0x, 1.3x or 2.0x',
      (tester) async {
        for (final scale in [1.0, 1.3, 2.0]) {
          for (final direction in TextDirection.values) {
            await tester.pumpWidget(
              barHost(
                _home(title: longTitle, subtitle: longSubtitle, unread: 150),
                textScale: scale,
                direction: direction,
              ),
            );

            expectNoMidWordBreaks(
              tester,
              find.text(longTitle),
              reason: '$scale $direction',
            );
            expectNoMidWordBreaks(
              tester,
              find.text(longSubtitle),
              reason: '$scale $direction',
            );
            expect(tester.takeException(), isNull);
          }
        }
      },
    );

    testWidgets('the buttons share the row below 1.3x and drop below from it', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_home(), textScale: 1.29));
      expect(
        tester.getRect(_key('activity')).top,
        lessThan(tester.getRect(_key('title')).bottom),
        reason: 'beside the title at 1.29x',
      );

      for (final scale in [1.3, 1.31, 1.5]) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            barHost(_home(), textScale: scale, direction: direction),
          );

          expect(
            tester.getRect(_key('activity')).top,
            greaterThanOrEqualTo(
              tester.getRect(find.text('2 home · 1 away')).bottom,
            ),
            reason: 'below the title at ${scale}x, $direction',
          );
          final bar = tester.getRect(find.byType(AppTopBar));
          expect(
            bar.contains(tester.getRect(_key('account')).bottomRight),
            isTrue,
          );
        }
      }
    });

    testWidgets('a 99+ badge stays clear of the bell glyph at 2.0x', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          barHost(_home(unread: 150), textScale: 2, direction: direction),
        );

        final badge = tester.getRect(find.byType(AppBadge));
        final glyph = tester.getRect(
          find.descendant(of: _key('activity'), matching: find.byType(AppIcon)),
        );
        expect(badge.overlaps(glyph), isFalse, reason: '$direction');
        expect(
          tester.getRect(find.byType(AppTopBar)).contains(badge.topLeft),
          isTrue,
        );
        expect(
          tester.getRect(find.byType(AppTopBar)).contains(badge.bottomRight),
          isTrue,
          reason: 'the bell grew to hold it',
        );
        expect(
          tester
              .getRect(_key('activity'))
              .overlaps(tester.getRect(_key('account'))),
          isFalse,
        );
      }
    });

    testWidgets('a title whose words fit never scales down', (tester) async {
      await tester.pumpWidget(barHost(_pushed()));
      final base = tester.getSize(find.text('Activity')).height;

      await tester.pumpWidget(barHost(_pushed(), textScale: 2));

      expect(
        tester.getSize(find.text('Activity')).height,
        greaterThanOrEqualTo(base * 2 - 1),
      );
    });

    testWidgets('the pushed bar wraps a long title and a long action', (
      tester,
    ) async {
      await tester.pumpWidget(
        barHost(
          _pushed(
            title: 'Todo lo que ha pasado en el piso durante esta semana',
            actionLabel: 'Marcar todo como leído',
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      final bar = tester.getRect(find.byType(AppTopBar));
      for (final part in ['back', 'action']) {
        final rect = tester.getRect(_key(part));
        expect(bar.contains(rect.topLeft), isTrue, reason: part);
        expect(bar.contains(rect.bottomRight), isTrue, reason: part);
      }
      expect(
        tester.getRect(_key('back')).overlaps(tester.getRect(_key('action'))),
        isFalse,
      );
    });
  });

  group('tab', () {
    final calls = <String>[];
    AppTopBar tab({int actions = 2, String? subtitle = '3 in use'}) =>
        AppTopBar.tab(
          title: 'Tasks',
          subtitle: subtitle,
          actions: [
            for (final (id, icon, primary) in [
              ('history', AppIcons.history, false),
              ('archive', AppIcons.archive, false),
              ('add', AppIcons.add, true),
            ].take(actions))
              TopBarAction(
                id: id,
                icon: icon,
                semanticLabel: id,
                onPressed: () => calls.add(id),
                primary: primary,
              ),
          ],
        );

    testWidgets('shows the title, the subtitle and round buttons of 48: '
        'Glass, or iris when primary', (tester) async {
      calls.clear();
      await tester.pumpWidget(barHost(tab(actions: 3)));

      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('3 in use'), findsOneWidget);
      for (final id in ['history', 'archive', 'add']) {
        expect(
          tester.getSize(_key('action.$id')),
          const Size.square(AppSizes.floatButton),
        );
        await tester.tap(_key('action.$id'));
      }
      expect(calls, ['history', 'archive', 'add']);
      expect(
        find.descendant(
          of: _key('action.history'),
          matching: find.byType(BackdropFilter),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _key('action.add'),
          matching: find.byType(BackdropFilter),
        ),
        findsNothing,
      );
      expect(
        tester.getRect(_key('title')).right,
        lessThan(tester.getRect(_key('action.history')).left),
      );
    });

    testWidgets('a tab bar without actions or subtitle is only its title', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(tab(actions: 0, subtitle: null)));

      expect(find.byType(AppButton), findsNothing);
      expect(_key('subtitle'), findsNothing);
      expect(
        tester.widget<Text>(_key('title')).style!.fontSize,
        AppTypography.display.fontSize,
      );
    });

    testWidgets('rejects a fourth action in debug', (tester) async {
      expect(
        () => AppTopBar.tab(
          title: 'Tasks',
          actions: [
            for (var i = 0; i < 4; i++)
              TopBarAction(
                id: '$i',
                icon: AppIcons.add,
                semanticLabel: '$i',
                onPressed: _noop,
              ),
          ],
        ),
        throwsAssertionError,
      );
    });

    testWidgets('reads the title, the subtitle, then the buttons, and puts '
        'them under the title from 1.3', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(tab()));
      final group = tester.getSemantics(_key('title')).parent!;
      expect(
        [
          for (final node in group.debugListChildrenInOrder(
            DebugSemanticsDumpOrder.traversalOrder,
          ))
            node.getSemanticsData().label,
        ],
        ['Tasks', '3 in use', 'history', 'archive'],
      );

      await tester.pumpWidget(barHost(tab(), textScale: 1.5));
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(_key('action.history')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('3 in use')).bottom),
      );
      handle.dispose();
    });

    group('a long word of the title or subtitle', () {
      setUpAll(loadBundledFonts);

      testWidgets('of the subtitle moves the buttons under it too', (
        tester,
      ) async {
        await tester.pumpWidget(
          barHost(
            AppTopBar.tab(
              title: 'Tasks',
              subtitle: 'Electroencefalografistas',
              actions: [
                for (final id in ['0', '1'])
                  TopBarAction(
                    id: id,
                    icon: AppIcons.add,
                    semanticLabel: id,
                    onPressed: _noop,
                  ),
              ],
            ),
            width: 320,
            textScale: 1.29,
          ),
        );

        expectNoMidWordBreaks(tester, _key('subtitle'));
        expect(
          tester.getSize(_key('title')).width,
          lessThan(tester.getSize(_key('subtitle')).width),
          reason: 'the title alone would fit beside them',
        );
        expect(
          tester.getRect(_key('action.0')).top,
          greaterThanOrEqualTo(tester.getRect(_key('subtitle')).bottom),
        );
      });

      AppTopBar calendar({int actions = 0}) => AppTopBar.tab(
        title: 'Calendario',
        actions: [
          for (var i = 0; i < actions; i++)
            TopBarAction(
              id: '$i',
              icon: AppIcons.add,
              semanticLabel: '$i',
              onPressed: _noop,
            ),
        ],
      );

      double shrink(WidgetTester tester) =>
          tester.getRect(_key('title')).width /
          tester.getSize(_key('title')).width;

      testWidgets('shrinks to fit at the largest text, on one line', (
        tester,
      ) async {
        for (final width in [320.0, 390.0]) {
          for (final actions in [0, 1]) {
            for (final direction in TextDirection.values) {
              await tester.pumpWidget(
                barHost(
                  calendar(actions: actions),
                  width: width,
                  textScale: 3.1,
                  direction: direction,
                ),
              );

              final reason = '$width $actions $direction';
              expect(tester.takeException(), isNull, reason: reason);
              expectNoMidWordBreaks(tester, _key('title'), reason: reason);
              expect(shrink(tester), lessThan(1), reason: reason);
              expect(
                tester.getSize(_key('title')).height,
                moreOrLessEquals(
                  AppTypography.display.fontSize! *
                      AppTypography.display.height! *
                      3.1,
                  epsilon: 1,
                ),
                reason: reason,
              );
              expect(
                tester.getRect(_key('title')).width,
                moreOrLessEquals(width - 2 * AppSpacing.md, epsilon: 1),
                reason: reason,
              );
            }
          }
        }
      });

      testWidgets('moves the buttons under it instead of breaking or '
          'shrinking', (tester) async {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            barHost(calendar(actions: 1), width: 320, direction: direction),
          );

          expect(
            tester.getRect(_key('action.0')).top,
            lessThan(tester.getRect(_key('title')).bottom),
            reason: 'beside a title that fits, $direction',
          );

          for (final textScale in [1.15, 1.29]) {
            await tester.pumpWidget(
              barHost(
                calendar(actions: 1),
                width: 320,
                textScale: textScale,
                direction: direction,
              ),
            );

            final reason = '$textScale $direction';
            expect(tester.takeException(), isNull, reason: reason);
            expectNoMidWordBreaks(tester, _key('title'), reason: reason);
            expect(shrink(tester), 1, reason: reason);
            expect(
              tester.getRect(_key('action.0')).top,
              greaterThanOrEqualTo(tester.getRect(_key('title')).bottom),
              reason: reason,
            );
          }
        }
      });

      testWidgets('keeps its size while it fits', (tester) async {
        for (final textScale in [1.0, 1.3]) {
          await tester.pumpWidget(
            barHost(calendar(), width: 390, textScale: textScale),
          );

          expect(shrink(tester), 1, reason: '$textScale');
        }
      });
    });
  });

  group('pushed actions', () {
    setUpAll(loadBundledFonts);

    final calls = <String>[];

    List<TopBarAction> actions([int count = 2]) => [
      for (final (id, icon, label) in [
        ('draw', AppIcons.draw, 'Room draws'),
        ('invite', AppIcons.invite, 'Invitations'),
        ('add', AppIcons.add, 'Add'),
      ].take(count))
        TopBarAction(
          id: id,
          icon: icon,
          semanticLabel: label,
          onPressed: () => calls.add(id),
        ),
    ];

    AppTopBar pushed({
      String title = 'Members',
      int count = 2,
      String? actionLabel,
    }) => AppTopBar.pushed(
      title: title,
      backLabel: 'Back',
      onBack: _noop,
      actionLabel: actionLabel,
      actions: actions(count),
    );

    testWidgets('draws one or two round Glass buttons at the end, under one '
        'backdrop with back', (tester) async {
      for (final count in [1, 2]) {
        calls.clear();
        await tester.pumpWidget(barHost(pushed(count: count), width: 390));

        final ids = ['draw', 'invite'].take(count).toList();
        for (final id in ids) {
          final button = _key('action.$id');
          expect(
            tester.getSize(button),
            const Size.square(AppSizes.floatButton),
          );
          expect(
            find.descendant(of: button, matching: find.byType(BackdropFilter)),
            findsOneWidget,
          );
          expect(
            tester.getCenter(button).dy,
            tester.getCenter(_key('back')).dy,
          );
          await tester.tap(button);
        }
        expect(calls, ids);
        expect(tester.getRect(_key('action.${ids.last}')).right, 390 - 16);
        expect(
          tester.getRect(_key('title')).right,
          lessThanOrEqualTo(tester.getRect(_key('action.draw')).left - 12),
        );
        expect(find.byType(AppGlassGroup), findsOneWidget);
      }
    });

    testWidgets('takes an empty actionLabel as no text action', (tester) async {
      await tester.pumpWidget(barHost(pushed(actionLabel: '')));

      expect(tester.takeException(), isNull);
      expect(_key('action'), findsNothing);
      expect(_key('action.draw'), findsOneWidget);
    });

    testWidgets('rejects a third action in debug', (tester) async {
      await tester.pumpWidget(barHost(pushed(count: 3)));

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('rejects a text action beside round ones in debug', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(pushed(actionLabel: 'Invite')));

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('each button is named once and the order is title, back, '
        'actions', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(pushed()));

      for (final (id, label) in [
        ('draw', 'Room draws'),
        ('invite', 'Invitations'),
      ]) {
        final data = _node(tester, 'action.$id').getSemanticsData();
        expect(data.label, label);
        expect(data.tooltip, isEmpty, reason: 'the label is read once');
        expect(
          _node(tester, 'action.$id'),
          isSemantics(isButton: true, isFocusable: true, hasTapAction: true),
        );
      }
      final group = tester.getSemantics(_key('title')).parent!;
      expect(
        [
          for (final node in group.debugListChildrenInOrder(
            DebugSemanticsDumpOrder.traversalOrder,
          ))
            node.getSemanticsData().label,
        ],
        ['Members', 'Back', 'Room draws', 'Invitations'],
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('a long press shows the label of an action of the pushed and '
        'the tab bar as a tooltip', (tester) async {
      for (final bar in [
        pushed(),
        AppTopBar.tab(title: 'Tasks', actions: actions()),
      ]) {
        await tester.pumpWidget(barHost(bar));
        expect(find.text('Room draws'), findsNothing);

        await tester.longPress(_key('action.draw'));
        await tester.pumpAndSettle();

        final tooltip = find.text('Room draws');
        expect(tooltip, findsOneWidget, reason: bar.variant.name);
        expect(
          tester.getRect(tooltip).top,
          greaterThan(tester.getRect(_key('action.draw')).bottom),
        );
        Tooltip.dismissAllToolTips();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('mirrors in right-to-left text', (tester) async {
      await tester.pumpWidget(barHost(pushed(), width: 390));
      final ltr = [
        for (final part in ['back', 'action.draw', 'action.invite'])
          tester.getCenter(_key(part)).dx,
      ];

      await tester.pumpWidget(
        barHost(pushed(), width: 390, direction: TextDirection.rtl),
      );

      expect(
        [
          for (final part in ['back', 'action.draw', 'action.invite'])
            tester.getCenter(_key(part)).dx,
        ],
        [for (final x in ltr) 390 - x],
      );
      expect(
        tester.getRect(_key('title')).right,
        lessThan(tester.getRect(_key('back')).left),
      );
    });

    testWidgets('a one-word title never breaks to make room for the '
        'actions', (tester) async {
      for (final title in ['Members', 'Miembros']) {
        for (final width in [360.0, 390.0]) {
          await tester.pumpWidget(barHost(pushed(title: title), width: width));

          expectNoMidWordBreaks(tester, _key('title'), reason: '$width');
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('the actions go under the title when its longest word does '
        'not fit beside them', (tester) async {
      await tester.pumpWidget(barHost(pushed(title: 'Sorteos'), width: 800));
      expect(
        tester.getRect(_key('action.draw')).top,
        lessThan(tester.getRect(_key('title')).bottom),
      );

      await tester.pumpWidget(barHost(pushed(title: 'Habitaciones')));

      expect(
        tester.getRect(_key('action.draw')).top,
        greaterThanOrEqualTo(tester.getRect(_key('title')).bottom),
      );
      expect(tester.getRect(_key('action.invite')).right, 360 - 16);
      expectNoMidWordBreaks(tester, _key('title'));
    });

    testWidgets('from 1.3 they go under the title, and a long title neither '
        'overflows nor clips', (tester) async {
      const title = 'Everyone who lives in the flat on Fleming street';
      // Tall enough for every line at 2.0: a page scrolls its bar.
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (name, theme) in themes) {
        for (final scale in [1.3, 2.0]) {
          for (final direction in TextDirection.values) {
            final reason = '$name $scale $direction';
            await tester.pumpWidget(
              barHost(
                pushed(title: title),
                theme: theme,
                textScale: scale,
                direction: direction,
              ),
            );

            expect(tester.takeException(), isNull, reason: reason);
            final bar = tester.getRect(find.byType(AppTopBar));
            final text = tester.getRect(_key('title'));
            expect(bar.contains(text.topLeft), isTrue, reason: reason);
            expect(bar.contains(text.bottomRight), isTrue, reason: reason);
            expect(
              tester
                  .renderObject<RenderParagraph>(find.text(title))
                  .didExceedMaxLines,
              isFalse,
            );
            for (final part in ['action.draw', 'action.invite']) {
              final button = tester.getRect(_key(part));
              expect(button.top, greaterThanOrEqualTo(text.bottom));
              expect(bar.contains(button.bottomRight), isTrue);
              expect(bar.contains(button.topLeft), isTrue);
            }
          }
        }
      }
    });
  });

  group('home caption', () {
    testWidgets('sits over the title in the muted ink and is read first', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        barHost(
          const AppTopBar.home(
            caption: 'Calle Luna 12',
            title: 'Evening, Ana',
            activityLabel: 'Activity',
            unreadCount: 0,
            onActivity: _noop,
            me: _me,
            accountLabel: 'Your account',
            onAccount: _noop,
          ),
        ),
      );

      expect(
        tester.getRect(_key('caption')).bottom,
        lessThanOrEqualTo(tester.getRect(_key('title')).top),
      );
      expect(
        tester.widget<Text>(_key('caption')).style!.color,
        CompappTheme.light.colorScheme.onSurfaceVariant,
      );
      final group = tester.getSemantics(_key('title')).parent!;
      expect(
        group
            .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
            .first
            .getSemanticsData()
            .label,
        'Calle Luna 12',
      );
      handle.dispose();
    });
  });

  group('caption button', () {
    AppTopBar captioned({
      String caption = 'Casa',
      String? captionLabel = 'Home options',
      VoidCallback? onCaption = _noop,
    }) => AppTopBar.home(
      caption: caption,
      captionLabel: captionLabel,
      onCaption: onCaption,
      title: 'Evening, Ana',
      activityLabel: 'Activity, 3 unread',
      unreadCount: 3,
      onActivity: _noop,
      me: _me,
      accountLabel: 'Your account',
      onAccount: _noop,
    );

    testWidgets('a caption without a label stays plain text', (tester) async {
      await tester.pumpWidget(
        barHost(captioned(captionLabel: null, onCaption: null)),
      );

      expect(find.text('Casa'), findsOneWidget);
      expect(
        find.ancestor(of: find.text('Casa'), matching: find.byType(TextButton)),
        findsNothing,
      );
    });

    testWidgets('the caption button calls back on a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(barHost(captioned(onCaption: () => taps++)));

      await tester.tap(_key('caption'));

      expect(taps, 1);
      expect(
        find.descendant(of: _key('caption'), matching: find.byType(AppIcon)),
        findsOneWidget,
      );
    });

    testWidgets('a null onCaption shows it disabled and ignores taps', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(captioned(onCaption: null)));

      await tester.tap(_key('caption'), warnIfMissed: false);

      expect(
        _node(tester, 'caption'),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('is one button read as the caption with its hint, first', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(Card(child: captioned())));

      final node = _node(tester, 'caption');
      final data = node.getSemanticsData();
      expect(data.label, 'Casa');
      expect(data.hint, 'Home options');
      expect(
        node,
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );

      final group = tester.getSemantics(_key('title')).parent!;
      final order = [
        for (final child in group.debugListChildrenInOrder(
          DebugSemanticsDumpOrder.traversalOrder,
        ))
          child.getSemanticsData().label,
      ];
      expect(order.first, 'Casa');
      expect(order[1], 'Evening, Ana');
      handle.dispose();
    });

    testWidgets('has a 48 hit area', (tester) async {
      await tester.pumpWidget(barHost(captioned()));

      expect(
        tester.getSize(_key('caption')).height,
        greaterThanOrEqualTo(AppSizes.minTarget),
      );
    });

    testWidgets('wraps at 2.0x and puts the chevron after the name in both '
        'directions', (tester) async {
      const long = 'The shared flat on Doctor Fleming street, number twelve';
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          barHost(captioned(caption: long), textScale: 2, direction: direction),
        );

        expect(tester.takeException(), isNull, reason: '$direction');
        final bar = tester.getRect(find.byType(AppTopBar));
        final text = tester.getRect(find.text(long));
        expect(bar.contains(text.topLeft), isTrue, reason: '$direction');
        expect(bar.contains(text.bottomRight), isTrue, reason: '$direction');
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(long))
              .didExceedMaxLines,
          isFalse,
        );
        final chevron = tester.getCenter(
          find.descendant(of: _key('caption'), matching: find.byType(AppIcon)),
        );
        expect(
          direction == TextDirection.ltr
              ? chevron.dx > text.right - 1
              : chevron.dx < text.left + 1,
          isTrue,
          reason: '$direction',
        );
      }
    });

    testWidgets('rejects a callback without a label, or an empty label', (
      tester,
    ) async {
      expect(() => captioned(captionLabel: null), throwsAssertionError);
      expect(() => captioned(captionLabel: ''), throwsAssertionError);
    });
  });
}
