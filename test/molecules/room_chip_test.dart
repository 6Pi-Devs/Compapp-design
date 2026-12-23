import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';

const _marta = MemberView(
  id: 'marta',
  name: 'Marta',
  initials: 'M',
  joinOrder: 2,
  semanticLabel: 'Marta',
);

RoomChip _chip({
  String name = 'Kitchen',
  MemberView? occupant,
  String? takenLabel,
  bool selected = false,
  AppIcons? icon = AppIcons.oven,
  String label = 'Kitchen, free. Tap to use it.',
  VoidCallback? onTap,
  bool enabled = true,
}) => RoomChip(
  room: RoomView(id: 'kitchen', name: name),
  occupant: occupant,
  takenLabel: takenLabel,
  freeLabel: 'free',
  icon: icon,
  selected: selected,
  semanticLabel: label,
  onTap: enabled ? (onTap ?? () {}) : null,
);

Finder get _key => find.byKey(const Key('room.chip.kitchen'));

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(of: _key, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('content', () {
    testWidgets('a free room shows its glyph, its name, a dot and the word', (
      tester,
    ) async {
      await tester.pumpWidget(host(_chip()));

      expect(tester.widget<AppIcon>(find.byType(AppIcon)).icon, AppIcons.oven);
      expect(find.text('Kitchen'), findsOneWidget);
      expect(find.text('free'), findsOneWidget);
      expect(
        tester.widget<AppStatusDot>(find.byType(AppStatusDot)).status,
        AppDotStatus.home,
      );
      expect(find.byType(AppPebble), findsNothing);
    });

    testWidgets('an occupied room shows the orb of who is in it', (
      tester,
    ) async {
      await tester.pumpWidget(host(_chip(occupant: _marta)));
      final orb = tester.widget<AppPebble>(find.byType(AppPebble));

      expect(orb.initials, 'M');
      expect(orb.joinOrder, 2);
      expect(orb.size, AppPebbleSize.s28);
      expect(find.text('free'), findsNothing);
      expect(find.byType(AppStatusDot), findsNothing);
      expect(
        tester.getRect(find.byType(AppPebble)).left,
        greaterThan(tester.getRect(find.text('Kitchen')).right),
      );
    });

    testWidgets('a taken room with nobody drawn shows the taken word alone', (
      tester,
    ) async {
      await tester.pumpWidget(host(_chip(takenLabel: 'In use')));

      expect(find.text('Kitchen'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('In use')).style!.fontSize,
        AppTypography.caption.fontSize,
      );
      expect(find.text('free'), findsNothing);
      expect(find.byType(AppStatusDot), findsNothing);
      expect(find.byType(AppPebble), findsNothing);
    });

    testWidgets('an occupant wins over the taken word', (tester) async {
      await tester.pumpWidget(
        host(_chip(occupant: _marta, takenLabel: 'In use')),
      );

      expect(find.byType(AppPebble), findsOneWidget);
      expect(find.text('In use'), findsNothing);
    });

    testWidgets('without a glyph it starts with the name', (tester) async {
      await tester.pumpWidget(host(_chip(icon: null)));

      expect(find.byType(AppIcon), findsNothing);
    });

    testWidgets('is a pill at least 48 tall, as wide as its content', (
      tester,
    ) async {
      await tester.pumpWidget(host(Align(child: _chip())));
      final size = tester.getSize(_key);

      expect(size.height, AppSizes.minTarget);
      expect(size.width, lessThan(hostWidth));
    });
  });

  group('look', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;

      testWidgets('is Clay, and iris with the glow when selected ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(host(_chip(), theme: theme));
        final clay = _decoration(tester);
        expect(clay.color, scheme.surfaceContainerLowest);
        expect(clay.boxShadow, AppShadows.clayFor(theme.brightness));
        expect(
          clay.borderRadius,
          const BorderRadius.all(Radius.circular(AppRadius.pill)),
        );
        expect(
          tester.widget<Text>(find.text('Kitchen')).style!.color,
          scheme.onSurface,
        );

        await tester.pumpWidget(host(_chip(selected: true), theme: theme));
        final iris = _decoration(tester);
        expect(iris.color, scheme.primary);
        expect(iris.boxShadow, AppShadows.navActive);
        for (final text in ['Kitchen', 'free']) {
          expect(
            tester.widget<Text>(find.text(text)).style!.color,
            scheme.onPrimary,
          );
        }
      });

      testWidgets('the taken word is muted, and on iris when selected '
          '($name)', (tester) async {
        Color color() => tester.widget<Text>(find.text('In use')).style!.color!;

        await tester.pumpWidget(
          host(_chip(takenLabel: 'In use'), theme: theme),
        );
        expect(color(), scheme.onSurfaceVariant);

        await tester.pumpWidget(
          host(_chip(takenLabel: 'In use', selected: true), theme: theme),
        );
        expect(color(), scheme.onPrimary);
      });

      test('its texts reach 4.5:1 ($name)', () {
        expectContrast(
          {
            'name/clay': (scheme.onSurface, scheme.surfaceContainerLowest),
            'free/clay': (
              scheme.onSurfaceVariant,
              scheme.surfaceContainerLowest,
            ),
            'selected': (scheme.onPrimary, scheme.primary),
          },
          minimum: 4.5,
          reason: name,
        );
      });
    }
  });

  group('interaction', () {
    testWidgets('a tap, Enter and Space call onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(_chip(onTap: () => taps++)));

      await tester.tap(_key);
      await tester.pumpAndSettle();
      expect(taps, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(taps, 3);
    });

    testWidgets('a press scales it, a disabled chip does not', (tester) async {
      await tester.pumpWidget(host(_chip()));
      expect(tester.widget<PressFeedback>(_key).enabled, isTrue);

      await tester.pumpWidget(host(_chip(enabled: false)));
      expect(tester.widget<PressFeedback>(_key).enabled, isFalse);
    });
  });

  group('semantics', () {
    testWidgets('is one button named by the label, selected when it is', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _chip(
            occupant: _marta,
            selected: true,
            label: 'Kitchen, in use by Marta',
          ),
        ),
      );

      expect(semanticsLabels(tester), ['Kitchen, in use by Marta']);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Kitchen, in use by Marta')),
        isSemantics(
          label: 'Kitchen, in use by Marta',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a disabled chip is a disabled button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_chip(enabled: false)));

      final data = tester
          .getSemantics(find.bySemanticsLabel('Kitchen, free. Tap to use it.'))
          .getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    test('needs a spoken label', () {
      expect(() => _chip(label: ''), throwsAssertionError);
    });
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    testWidgets('a long name wraps at 2.0 and the chip grows', (tester) async {
      await tester.pumpWidget(
        host(
          _chip(name: 'Sala de estar y comedor', occupant: _marta),
          textScale: 2,
          width: 220,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_key).height, greaterThan(AppSizes.minTarget));
      expect(tester.getSize(_key).width, lessThanOrEqualTo(220));
      expect(
        tester.getRect(find.byType(AppPebble)).bottom,
        lessThanOrEqualTo(tester.getRect(_key).bottom),
      );
    });

    testWidgets('a long taken word wraps at 2.0 and the chip grows', (
      tester,
    ) async {
      const word = 'Ocupada ahora mismo';
      await tester.pumpWidget(
        host(
          _chip(name: 'Sala de estar y comedor', takenLabel: word),
          textScale: 2,
          width: 220,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_key).height, greaterThan(AppSizes.minTarget));
      expect(tester.getSize(_key).width, lessThanOrEqualTo(220));
      expect(
        tester.getRect(find.text(word)).right,
        lessThanOrEqualTo(tester.getRect(_key).right),
      );
      expect(
        tester.getRect(find.text(word)).bottom,
        lessThanOrEqualTo(tester.getRect(_key).bottom),
      );
    });

    testWidgets('mirrors in right to left', (tester) async {
      await tester.pumpWidget(
        host(Align(child: _chip()), direction: TextDirection.rtl),
      );

      expect(
        tester.getRect(find.byType(AppIcon)).left,
        greaterThan(tester.getRect(find.text('Kitchen')).right),
      );
    });
  });
}
