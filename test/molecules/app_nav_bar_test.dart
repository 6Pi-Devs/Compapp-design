import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bar_host.dart';
import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/painted_color.dart';
import '../helpers/word_breaks.dart';

const _destinations = [
  NavDestinationView(id: 'home', icon: AppIcons.floorplan, label: 'Home'),
  NavDestinationView(id: 'things', icon: AppIcons.washer, label: 'Things'),
  NavDestinationView(id: 'tasks', icon: AppIcons.tasks, label: 'Tasks'),
  NavDestinationView(
    id: 'calendar',
    icon: AppIcons.calendar,
    label: 'Calendar',
    badgeCount: 2,
    semanticLabel: 'Calendar, 2 new events',
  ),
];

AppNavBar _bar({
  List<NavDestinationView> destinations = _destinations,
  int selected = 0,
  ValueChanged<int>? onSelected,
}) => AppNavBar(
  destinations: destinations,
  selectedIndex: selected,
  onSelected: onSelected ?? (_) {},
  semanticLabel: 'Main',
);

Finder _destination(String id) => find.byKey(Key('nav.$id'));

Finder _glyph(String id) =>
    find.descendant(of: _destination(id), matching: find.byType(AppIcon));

Finder _label(String id, String label) =>
    find.descendant(of: _destination(id), matching: find.text(label));

double _width(WidgetTester tester, String id) =>
    tester.getSize(_destination(id)).width;

SemanticsNode _node(WidgetTester tester, String id) =>
    tester.getSemantics(_destination(id));

Color _labelColor(WidgetTester tester, String id, String label) =>
    tester.widget<Text>(_label(id, label)).style!.color!;

void main() {
  setUpAll(loadBundledFonts);

  group('destinations', () {
    testWidgets('shows an icon and a label for each, keyed by its id', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_bar()));

      for (final destination in _destinations) {
        expect(_destination(destination.id), findsOneWidget);
        expect(_label(destination.id, destination.label), findsOneWidget);
        expect(
          tester.widget<AppIcon>(_glyph(destination.id)).icon,
          destination.icon,
        );
      }
    });

    testWidgets('keys follow the id, not the position', (tester) async {
      await tester.pumpWidget(
        barHost(_bar(destinations: _destinations.reversed.toList())),
      );

      expect(_destination('home'), findsOneWidget);
      expect(
        tester.getCenter(_destination('home')).dx,
        greaterThan(tester.getCenter(_destination('calendar')).dx),
      );
    });

    testWidgets('the selected tab is 1.7 times as wide as the others', (
      tester,
    ) async {
      for (var selected = 0; selected < _destinations.length; selected++) {
        await tester.pumpWidget(barHost(_bar(selected: selected)));
        await tester.pumpAndSettle();
        final widths = [for (final d in _destinations) _width(tester, d.id)];
        final unit = widths[(selected + 1) % widths.length];

        for (final (index, width) in widths.indexed) {
          expect(
            width / unit,
            closeTo(index == selected ? AppNavBar.activeFlex : 1, 0.01),
            reason: 'selected $selected, tab $index',
          );
        }
      }
    });

    testWidgets('a tap calls onSelected with the index, selected or not', (
      tester,
    ) async {
      final taps = <int>[];
      await tester.pumpWidget(barHost(_bar(selected: 1, onSelected: taps.add)));

      await tester.tap(_destination('calendar'));
      await tester.tap(_destination('things'));
      await tester.tap(_destination('home'));

      expect(taps, [3, 1, 0]);
    });

    testWidgets('the bar rejects no destinations and a stray index', (
      tester,
    ) async {
      expect(() => _bar(destinations: const []), throwsAssertionError);
      expect(() => _bar(selected: 4), throwsAssertionError);
      expect(() => _bar(selected: -1), throwsAssertionError);
    });
  });

  group('material', () {
    testWidgets('the bar is one Glass surface, floating 16 from the edges', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_bar()));

      expect(find.byType(GlassSurface), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      final bar = inBarHost(tester, find.byType(AppNavBar));
      final glass = inBarHost(tester, find.byType(GlassSurface));
      expect(glass.left - bar.left, AppSpacing.md);
      expect(bar.right - glass.right, AppSpacing.md);
      expect(bar.bottom - glass.bottom, AppSpacing.md);
      expect(glass.top - bar.top, AppSpacing.sm);
      expect(
        glass.height,
        AppSizes.navTab + 2 * AppSizes.navInset,
        reason: 'a 56 tab inside the 6 inset',
      );
    });

    testWidgets('reduce transparency and high contrast make it Clay', (
      tester,
    ) async {
      for (final scope in [
        (Widget child) =>
            AppAccessibilityScope(reduceTransparency: true, child: child),
        (Widget child) =>
            AppAccessibilityScope(highContrast: true, child: child),
      ]) {
        await tester.pumpWidget(barHost(scope(_bar())));

        expect(find.byType(BackdropFilter), findsNothing);
        expect(find.byType(GlassSurface), findsOneWidget);
      }
    });
  });

  group('selected look', () {
    for (final (name, theme) in themes) {
      testWidgets('an iris pill lies under the selected tab only ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(barHost(_bar(selected: 1), theme: theme));
        await tester.pumpAndSettle();
        final scheme = theme.colorScheme;

        Future<Color> beside(String id) {
          final tab = inBarHost(tester, _destination(id));
          return paintedColorAt(
            tester,
            barBoundaryKey,
            Offset(tab.left + AppSpacing.md, tab.center.dy),
          );
        }

        expect(await beside('things'), isSameColorAs(scheme.primary));
        for (final id in ['home', 'tasks', 'calendar']) {
          expect(
            await beside(id),
            isNot(isSameColorAs(scheme.primary)),
            reason: id,
          );
        }
      });

      testWidgets('on-iris on the pill and ink-muted off it ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(barHost(_bar(selected: 1), theme: theme));
        await tester.pumpAndSettle();
        final scheme = theme.colorScheme;

        expect(_labelColor(tester, 'things', 'Things'), scheme.onPrimary);
        expect(
          tester.widget<AppIcon>(_glyph('things')).color,
          scheme.onPrimary,
        );
        expect(_labelColor(tester, 'home', 'Home'), scheme.onSurfaceVariant);
        expect(
          tester.widget<AppIcon>(_glyph('home')).color,
          scheme.onSurfaceVariant,
        );
      });
    }

    testWidgets('the selected tab differs by shape, not only by colour', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_bar(selected: 1)));

      // The selected label sits beside its icon, in the 14 px label style.
      final glyph = tester.getRect(_glyph('things'));
      final label = tester.getRect(_label('things', 'Things'));
      expect(label.left, greaterThan(glyph.right));
      expect(label.center.dy, closeTo(glyph.center.dy, 1));
      expect(
        tester.widget<Text>(_label('things', 'Things')).style!.fontSize,
        AppTypography.labelSm.fontSize,
      );

      // The others put it under the icon, in the 12 px nav label style.
      final otherGlyph = tester.getRect(_glyph('home'));
      final otherLabel = tester.getRect(_label('home', 'Home'));
      expect(otherLabel.top, greaterThan(otherGlyph.bottom));
      expect(otherLabel.center.dx, closeTo(otherGlyph.center.dx, 1));
      expect(
        tester.widget<Text>(_label('home', 'Home')).style!.fontSize,
        AppTypography.navLabel.fontSize,
      );
    });
  });

  group('motion', () {
    testWidgets('the pill slides and widens under the new tab', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_bar()));
      final unit = _width(tester, 'tasks');
      final total = tester.getSize(find.byType(AppNavBar)).width;

      await tester.pumpWidget(barHost(_bar(selected: 1)));
      await tester.pump(const Duration(milliseconds: 60));

      final home = _width(tester, 'home');
      final things = _width(tester, 'things');
      expect(home, inExclusiveRange(unit, unit * AppNavBar.activeFlex));
      expect(things, inExclusiveRange(unit, unit * AppNavBar.activeFlex));
      expect(
        home + things,
        closeTo(unit * (1 + AppNavBar.activeFlex), 0.01),
        reason: 'the extra width passes from one tab to the other',
      );
      expect(_node(tester, 'things'), isSemantics(isSelected: true));

      await tester.pumpAndSettle();
      expect(_width(tester, 'home'), closeTo(unit, 0.01));
      expect(
        _width(tester, 'things'),
        closeTo(unit * AppNavBar.activeFlex, 0.01),
      );
      expect(tester.getSize(find.byType(AppNavBar)).width, total);
      handle.dispose();
    });

    testWidgets('the colour of a tab follows the pill', (tester) async {
      final scheme = CompappTheme.light.colorScheme;
      await tester.pumpWidget(barHost(_bar()));

      await tester.pumpWidget(barHost(_bar(selected: 1)));
      await tester.pump(const Duration(milliseconds: 60));

      final color = _labelColor(tester, 'things', 'Things');
      expect(color, isNot(scheme.onPrimary));
      expect(color, isNot(scheme.onSurfaceVariant));
    });

    testWidgets('with reduce motion the pill jumps', (tester) async {
      await tester.pumpWidget(barHost(_bar(), disableAnimations: true));
      final unit = _width(tester, 'tasks');

      await tester.pumpWidget(
        barHost(_bar(selected: 3), disableAnimations: true),
      );
      await tester.pump();

      expect(_width(tester, 'home'), closeTo(unit, 0.01));
      expect(
        _width(tester, 'calendar'),
        closeTo(unit * AppNavBar.activeFlex, 0.01),
      );
    });
  });

  group('badge', () {
    testWidgets('draws the count of the destination that has one', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_bar()));

      final badge = find.descendant(
        of: _destination('calendar'),
        matching: find.byType(AppBadge),
      );
      expect(tester.widget<AppBadge>(badge).count, 2);
      expect(find.byType(AppBadge), findsOneWidget);
    });

    testWidgets('past 99 it shows 99+ and zero draws nothing', (tester) async {
      await tester.pumpWidget(
        barHost(
          _bar(
            destinations: [
              _destinations[0],
              const NavDestinationView(
                id: 'calendar',
                icon: AppIcons.calendar,
                label: 'Calendar',
                badgeCount: 120,
              ),
            ],
          ),
        ),
      );
      expect(find.text('99+'), findsOneWidget);

      await tester.pumpWidget(
        barHost(
          _bar(
            destinations: [
              for (final d in _destinations)
                NavDestinationView(id: d.id, icon: d.icon, label: d.label),
            ],
          ),
        ),
      );
      expect(find.byType(AppBadge), findsNothing);
    });

    testWidgets('sits at the top end of the icon, clear of it and the label', (
      tester,
    ) async {
      for (final selected in [0, 3]) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            barHost(_bar(selected: selected), direction: direction),
          );
          final badge = tester.getRect(find.byType(AppBadge));
          final icon = tester.getRect(_glyph('calendar'));
          final label = tester.getRect(_label('calendar', 'Calendar'));
          final reason = 'selected $selected, $direction';

          expect(badge.overlaps(icon), isFalse, reason: reason);
          expect(badge.overlaps(label), isFalse, reason: reason);
          expect(badge.top, closeTo(icon.top, 0.5), reason: reason);
          if (direction == TextDirection.ltr) {
            expect(badge.left, closeTo(icon.right, 0.5), reason: reason);
          } else {
            expect(badge.right, closeTo(icon.left, 0.5), reason: reason);
          }
        }
      }
    });
  });

  group('semantics', () {
    testWidgets('the bar is a navigation landmark with a name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_bar()));

      final landmark = labeledNodes(tester).singleWhere(
        (node) => node.getSemanticsData().role == SemanticsRole.navigation,
      );
      expect(landmark.label, 'Main');
      handle.dispose();
    });

    testWidgets(
      'each destination is a focusable button with a selected state',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(barHost(_bar(selected: 1)));

        for (final (index, d) in _destinations.indexed) {
          expect(
            _node(tester, d.id),
            isSemantics(
              label: d.semanticLabel ?? d.label,
              isButton: true,
              isFocusable: true,
              hasEnabledState: true,
              isEnabled: true,
              hasSelectedState: true,
              isSelected: index == 1,
              isInMutuallyExclusiveGroup: true,
              hasTapAction: true,
              hasFocusAction: true,
            ),
            reason: d.id,
          );
        }
        handle.dispose();
      },
    );

    testWidgets('a badge count is merged into its destination and read once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_bar()));

      final labels = [for (final n in labeledNodes(tester)) n.label];
      expect(labels, contains('Calendar, 2 new events'));
      expect(labels.where((label) => label.contains('2')), [
        'Calendar, 2 new events',
      ], reason: 'no separate node for the badge text');
      expect(
        labels.where((label) => label == 'Calendar'),
        isEmpty,
        reason: 'the visible label is not a second node either',
      );
      handle.dispose();
    });

    testWidgets('without a semanticLabel a destination reads its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_bar()));

      expect(_node(tester, 'home').label, 'Home');
      handle.dispose();
    });

    testWidgets('passes the Flutter tap target guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_bar()));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('the destinations can take keyboard focus in order', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_bar()));

      final order = <String>[];
      for (var i = 0; i < _destinations.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final primary = FocusManager.instance.primaryFocus!.context!;
        for (final d in _destinations) {
          final focused = find.descendant(
            of: _destination(d.id),
            matching: find.byElementPredicate((e) => identical(e, primary)),
          );
          if (focused.evaluate().isNotEmpty) order.add(d.id);
        }
      }

      expect(order, [for (final d in _destinations) d.id]);
    });
  });

  group('targets', () {
    testWidgets('every destination is at least 48 wide and 56 tall', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_bar()));

      for (final d in _destinations) {
        final size = tester.getSize(_destination(d.id));
        expect(size.width, greaterThanOrEqualTo(AppSizes.minTarget));
        expect(size.height, greaterThanOrEqualTo(AppSizes.navTab));
      }
    });

    testWidgets('the bar holds four destinations and no more', (tester) async {
      expect(AppNavBar.maxDestinations, 4);
      expect(
        () => _bar(
          destinations: [
            ..._destinations,
            const NavDestinationView(
              id: 'history',
              icon: AppIcons.history,
              label: 'History',
            ),
          ],
        ),
        throwsAssertionError,
      );
      await tester.pumpWidget(barHost(_bar()));
      expect(tester.takeException(), isNull);
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      test('the content of the pill keeps 4.5:1 on it ($name)', () {
        final scheme = theme.colorScheme;
        expectContrast(
          {'label/pill': (scheme.onPrimary, scheme.primary)},
          minimum: 4.5,
          reason: name,
        );
      });
    }
  });

  group('right to left', () {
    testWidgets('the order mirrors and the pill follows', (tester) async {
      await tester.pumpWidget(barHost(_bar(selected: 3)));
      final ltr = <double>[
        for (final d in _destinations) tester.getCenter(_destination(d.id)).dx,
      ];
      expect(ltr, orderedEquals(ltr.toList()..sort()));
      final calendar = inBarHost(tester, _destination('calendar'));
      expect(calendar.center.dx, greaterThan(180));
      expect(
        await paintedColorAt(
          tester,
          barBoundaryKey,
          Offset(calendar.left + AppSpacing.md, calendar.center.dy),
        ),
        isSameColorAs(CompappTheme.light.colorScheme.primary),
      );

      await tester.pumpWidget(
        barHost(_bar(selected: 3), direction: TextDirection.rtl),
      );
      await tester.pumpAndSettle();
      final rtl = <double>[
        for (final d in _destinations) tester.getCenter(_destination(d.id)).dx,
      ];

      expect(rtl, orderedEquals(rtl.toList()..sort((a, b) => b.compareTo(a))));
      final mirrored = inBarHost(tester, _destination('calendar'));
      expect(mirrored.center.dx, lessThan(180));
      expect(
        await paintedColorAt(
          tester,
          barBoundaryKey,
          Offset(mirrored.right - AppSpacing.md, mirrored.center.dy),
        ),
        isSameColorAs(CompappTheme.light.colorScheme.primary),
      );
    });
  });

  group('inset and asserts', () {
    testWidgets('the bottom inset replaces the margin when it is larger', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_bar()));
      final plain = tester.getSize(find.byType(AppNavBar)).height;

      await tester.pumpWidget(
        barHost(_bar(), padding: const EdgeInsets.only(bottom: 8)),
      );
      expect(
        tester.getSize(find.byType(AppNavBar)).height,
        plain,
        reason: 'an inset under 16 is inside the margin',
      );

      await tester.pumpWidget(
        barHost(_bar(), padding: const EdgeInsets.only(bottom: 34)),
      );
      final bar = inBarHost(tester, find.byType(AppNavBar));
      final glass = inBarHost(tester, find.byType(GlassSurface));
      expect(bar.height, plain - AppSpacing.md + 34);
      expect(bar.bottom - glass.bottom, 34, reason: 'clear of the indicator');
    });

    testWidgets('a label is never empty and a count never negative', (
      tester,
    ) async {
      expect(
        () => NavDestinationView(id: 'a', icon: AppIcons.add, label: ''),
        throwsAssertionError,
      );
      expect(
        () => NavDestinationView(
          id: 'a',
          icon: AppIcons.add,
          label: 'A',
          semanticLabel: '',
        ),
        throwsAssertionError,
      );
      expect(
        () => NavDestinationView(
          id: 'a',
          icon: AppIcons.add,
          label: 'A',
          badgeCount: -1,
        ),
        throwsAssertionError,
      );
    });

    test('a destination compares by value', () {
      const a = NavDestinationView(id: 'a', icon: AppIcons.add, label: 'A');
      const b = NavDestinationView(id: 'a', icon: AppIcons.add, label: 'A');
      const c = NavDestinationView(id: 'a', icon: AppIcons.add, label: 'B');

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });
  });

  group('large text', () {
    const long = [
      NavDestinationView(id: 'home', icon: AppIcons.floorplan, label: 'Casa'),
      NavDestinationView(id: 'things', icon: AppIcons.washer, label: 'Cosas'),
      NavDestinationView(
        id: 'tasks',
        icon: AppIcons.tasks,
        label: 'Tareas de hoy',
      ),
      NavDestinationView(
        id: 'calendar',
        icon: AppIcons.calendar,
        label: 'Calendario común',
        badgeCount: 120,
        semanticLabel: 'Calendario común, 120 eventos nuevos',
      ),
    ];

    testWidgets('labels wrap inside their destination and nothing overflows', (
      tester,
    ) async {
      for (final selected in [0, 3]) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            barHost(
              _bar(destinations: long, selected: selected),
              textScale: 2,
              direction: direction,
            ),
          );

          final reason = 'selected $selected, $direction';
          expect(tester.takeException(), isNull, reason: reason);
          for (final d in long) {
            final cell = tester.getRect(_destination(d.id));
            final text = tester.getRect(_label(d.id, d.label));
            expect(text.left, greaterThanOrEqualTo(cell.left), reason: d.id);
            expect(text.right, lessThanOrEqualTo(cell.right), reason: d.id);
            expect(text.bottom, lessThanOrEqualTo(cell.bottom), reason: d.id);
            final paragraph = tester.renderObject<RenderParagraph>(
              _label(d.id, d.label),
            );
            expect(paragraph.didExceedMaxLines, isFalse, reason: d.id);
          }
        }
      }
    });

    testWidgets('labels grow up to 1.3x and stop there, the semantics stay', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Future<double> labelHeight(double scale) async {
        await tester.pumpWidget(
          barHost(_bar(destinations: long), textScale: scale),
        );
        return tester.getSize(_label('things', 'Cosas')).height;
      }

      final base = await labelHeight(1);
      final capped = await labelHeight(AppNavBar.maxLabelTextScale);
      final doubled = await labelHeight(2);

      expect(AppNavBar.maxLabelTextScale, 1.3);
      expect(capped, closeTo(base * 1.3, 1));
      expect(doubled, capped, reason: 'the one documented cap');
      expect(
        _node(tester, 'calendar').label,
        'Calendario común, 120 eventos nuevos',
      );
      handle.dispose();
    });

    testWidgets('no label breaks inside a word at 1.0x, 1.3x or 2.0x', (
      tester,
    ) async {
      const english = [
        NavDestinationView(id: 'home', icon: AppIcons.floorplan, label: 'Home'),
        NavDestinationView(
          id: 'things',
          icon: AppIcons.washer,
          label: 'Things',
        ),
        NavDestinationView(id: 'tasks', icon: AppIcons.tasks, label: 'Tasks'),
        NavDestinationView(
          id: 'calendar',
          icon: AppIcons.calendar,
          label: 'Calendar',
        ),
      ];
      const spanish = [
        NavDestinationView(id: 'home', icon: AppIcons.floorplan, label: 'Casa'),
        NavDestinationView(id: 'things', icon: AppIcons.washer, label: 'Cosas'),
        NavDestinationView(id: 'tasks', icon: AppIcons.tasks, label: 'Tareas'),
        NavDestinationView(
          id: 'calendar',
          icon: AppIcons.calendar,
          label: 'Calendario',
        ),
      ];

      for (final destinations in [english, spanish, long]) {
        for (var selected = 0; selected < destinations.length; selected++) {
          for (final scale in [1.0, 1.3, 2.0]) {
            for (final direction in TextDirection.values) {
              await tester.pumpWidget(
                barHost(
                  _bar(destinations: destinations, selected: selected),
                  textScale: scale,
                  direction: direction,
                ),
              );

              for (final d in destinations) {
                expectNoMidWordBreaks(
                  tester,
                  _label(d.id, d.label),
                  reason: '$selected $scale $direction',
                );
              }
              expect(tester.takeException(), isNull);
            }
          }
        }
      }
    });

    testWidgets('a 99+ badge stays clear of the glyph and inside the bar', (
      tester,
    ) async {
      final heavy = [
        for (final d in long)
          NavDestinationView(
            id: d.id,
            icon: d.icon,
            label: d.label,
            badgeCount: 150,
            semanticLabel: '${d.label}, 150',
          ),
      ];

      for (final selected in [0, 3]) {
        for (final scale in [1.0, 2.0]) {
          for (final direction in TextDirection.values) {
            await tester.pumpWidget(
              barHost(
                _bar(destinations: heavy, selected: selected),
                textScale: scale,
                direction: direction,
              ),
            );

            final bar = tester.getRect(find.byType(GlassSurface));
            final badges = find.byType(AppBadge);
            expect(badges, findsNWidgets(4));
            for (final d in heavy) {
              final badge = tester.getRect(
                find.descendant(
                  of: _destination(d.id),
                  matching: find.byType(AppBadge),
                ),
              );
              final reason = '$selected $scale $direction ${d.id}';
              expect(
                badge.overlaps(tester.getRect(_glyph(d.id))),
                isFalse,
                reason: reason,
              );
              expect(bar.contains(badge.topLeft), isTrue, reason: reason);
              expect(bar.contains(badge.bottomRight), isTrue, reason: reason);
            }
          }
        }
      }
    });

    testWidgets('icons of the other tabs stay on one line when labels wrap', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_bar(destinations: long), textScale: 2));

      final tops = {
        for (final d in long.skip(1)) tester.getTopLeft(_glyph(d.id)).dy,
      };
      expect(tops, hasLength(1));
    });

    testWidgets('every destination keeps a 48 wide, 56 tall target', (
      tester,
    ) async {
      for (final selected in [0, 3]) {
        await tester.pumpWidget(
          barHost(_bar(destinations: long, selected: selected), textScale: 2),
        );

        for (final d in long) {
          final size = tester.getSize(_destination(d.id));
          expect(size.width, greaterThanOrEqualTo(AppSizes.minTarget));
          expect(size.height, greaterThanOrEqualTo(AppSizes.navTab));
        }
      }
    });
  });
}
