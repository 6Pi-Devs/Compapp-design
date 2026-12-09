import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/empty_illustration.dart';
import 'package:compapp_design/src/foundation/empty_illustration_painter.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bar_host.dart';
import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';

AppEmptyState _state({
  String? actionLabel = 'Add a thing',
  VoidCallback? onAction = _noop,
  String title = 'No shared things yet',
  String body =
      'Add the washer, the oven or anything the house takes turns '
      'with.',
  AppEmptyIllustration? illustration,
  String? illustrationLabel,
}) => illustration == null
    ? AppEmptyState(
        title: title,
        body: body,
        actionLabel: actionLabel,
        onAction: onAction,
        illustrationLabel: illustrationLabel,
      )
    : AppEmptyState(
        title: title,
        body: body,
        actionLabel: actionLabel,
        onAction: onAction,
        illustration: illustration,
        illustrationLabel: illustrationLabel,
      );

void _noop() {}

/// The title and the body, read together.
const _text =
    'No shared things yet\n'
    'Add the washer, the oven or anything the house takes turns with.';

final Finder _title = find.byKey(const Key('emptyState.title'));
final Finder _body = find.byKey(const Key('emptyState.body'));
final Finder _action = find.byKey(const Key('emptyState.action'));
final Finder _illustration = find.byKey(const Key('emptyState.illustration'));

EmptyIllustrationPainter _painter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: _illustration,
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!
        as EmptyIllustrationPainter;

void main() {
  group('content', () {
    testWidgets('shows the illustration, the title, the body and the action '
        'in order', (tester) async {
      await tester.pumpWidget(barHost(_state()));

      expect(find.text('No shared things yet'), findsOneWidget);
      expect(find.text('Add a thing'), findsOneWidget);
      final tops = [
        tester.getRect(_illustration).top,
        tester.getRect(_title).top,
        tester.getRect(_body).top,
        tester.getRect(_action).top,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(tops.toSet(), hasLength(4));
    });

    testWidgets('the illustration is 300 by 150 and shrinks to fit a narrower '
        'panel', (tester) async {
      await tester.pumpWidget(barHost(_state(), width: 390));
      expect(
        tester.getSize(_illustration),
        const Size(AppSizes.illustrationWidth, AppSizes.illustrationHeight),
      );

      await tester.pumpWidget(barHost(_state(), width: 280));
      final size = tester.getSize(_illustration);
      expect(size.width, lessThanOrEqualTo(280 - 40));
      expect(size.aspectRatio, closeTo(2, 0.01));
    });

    testWidgets('draws the scene of its illustration, rooms by default', (
      tester,
    ) async {
      await tester.pumpWidget(barHost(_state()));
      expect(_painter(tester).illustration, EmptyIllustration.rooms);

      for (final illustration in AppEmptyIllustration.values) {
        await tester.pumpWidget(barHost(_state(illustration: illustration)));
        expect(
          _painter(tester).illustration,
          EmptyIllustration.of(illustration),
          reason: illustration.name,
        );
      }
    });

    testWidgets('is static: nothing ticks', (tester) async {
      await tester.pumpWidget(
        barHost(_state(illustration: AppEmptyIllustration.items)),
      );

      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('everything is centered', (tester) async {
      await tester.pumpWidget(barHost(_state()));
      final center = tester.getCenter(find.byType(AppEmptyState)).dx;

      for (final finder in [_illustration, _title, _action]) {
        expect(tester.getCenter(finder).dx, closeTo(center, 0.5));
      }
      expect(tester.widget<Text>(_title).textAlign, TextAlign.center);
      expect(tester.widget<Text>(_body).textAlign, TextAlign.center);
    });

    testWidgets('a null or empty actionLabel leaves the action out', (
      tester,
    ) async {
      for (final label in <String?>[null, '']) {
        await tester.pumpWidget(barHost(_state(actionLabel: label)));

        expect(_action, findsNothing, reason: '"$label"');
      }
    });

    testWidgets('the action calls onAction and a null one disables it', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(barHost(_state(onAction: () => taps++)));
      await tester.tap(_action);
      expect(taps, 1);

      await tester.pumpWidget(barHost(_state(onAction: null)));
      expect(tester.widget<AppButton>(_action).onPressed, isNull);
    });

    testWidgets('the action is the primary medium button', (tester) async {
      await tester.pumpWidget(barHost(_state()));

      final button = tester.widget<AppButton>(_action);
      expect(button.variant, AppButtonVariant.primary);
      expect(button.size, AppButtonSize.md);
    });
  });

  group('look', () {
    for (final (name, theme) in themes) {
      testWidgets('text colors ($name)', (tester) async {
        await tester.pumpWidget(barHost(_state(), theme: theme));
        final scheme = theme.colorScheme;

        expect(tester.widget<Text>(_title).style!.color, scheme.onSurface);
        expect(
          tester.widget<Text>(_body).style!.color,
          scheme.onSurfaceVariant,
        );
        expect(tester.widget<Text>(_title).style!.fontSize, 18);
      });
    }

    testWidgets('the panel is Glass with radius 36', (tester) async {
      await tester.pumpWidget(barHost(_state()));

      final glass = tester.widget<GlassSurface>(find.byType(GlassSurface));
      expect(glass.borderRadius, BorderRadius.circular(AppRadius.sheet));
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(
        tester.getRect(find.byType(GlassSurface)),
        tester.getRect(find.byType(AppEmptyState)),
        reason: 'the panel adds no margin of its own',
      );
    });

    for (final (setting, scope) in [
      (
        'reduce transparency',
        (Widget child) =>
            AppAccessibilityScope(reduceTransparency: true, child: child),
      ),
      (
        'high contrast',
        (Widget child) =>
            AppAccessibilityScope(highContrast: true, child: child),
      ),
    ]) {
      testWidgets('the panel is Clay with $setting', (tester) async {
        await tester.pumpWidget(barHost(scope(_state())));

        expect(find.byType(BackdropFilter), findsNothing);
        final clay = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(GlassSurface),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final decoration = clay.decoration as BoxDecoration;
        expect(decoration.color, CompappTheme.light.colorScheme.surface);
        expect(decoration.borderRadius, BorderRadius.circular(AppRadius.sheet));
      });
    }

    testWidgets('a state that does not float is Clay', (tester) async {
      await tester.pumpWidget(
        barHost(
          const AppEmptyState(title: 'Empty', body: 'Nothing', floating: false),
        ),
      );

      expect(find.byType(GlassSurface), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);
      final decoration =
          tester
                  .widget<DecoratedBox>(find.byType(DecoratedBox).first)
                  .decoration
              as BoxDecoration;
      expect(decoration.color, CompappTheme.light.colorScheme.surface);
      expect(decoration.boxShadow, AppShadows.clay);
    });

    for (final (name, theme) in themes) {
      testWidgets('the illustration follows the theme ($name)', (tester) async {
        await tester.pumpWidget(barHost(_state(), theme: theme));

        expect(_painter(tester).palette.stroke, theme.colorScheme.primary);
      });
    }
  });

  group('semantics', () {
    testWidgets('title and body are one node and the action another', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_state()));

      final labels = [for (final n in labeledNodes(tester)) n.label];
      expect(labels, [_text, 'Add a thing']);
      handle.dispose();
    });

    testWidgets('the text is plain text, not a heading or a button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_state()));

      final text = tester.getSemantics(_title);
      expect(text.flagsCollection.isHeader, isFalse);
      expect(text.flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('the action is a focusable button named by its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_state()));

      expect(
        tester.getSemantics(
          find.descendant(of: _action, matching: find.byType(FilledButton)),
        ),
        isSemantics(
          label: 'Add a thing',
          isButton: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('the illustration is excluded and no action leaves one node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_state(actionLabel: null)));

      expect(labeledNodes(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('an empty illustrationLabel keeps the illustration '
        'decorative', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        barHost(_state(actionLabel: null, illustrationLabel: '')),
      );

      expect(labeledNodes(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('an illustrationLabel names the illustration, an image read '
        'first', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        barHost(_state(illustrationLabel: 'A washer and an oven')),
      );

      final nodes = labeledNodes(tester);
      expect(nodes.map((n) => n.label).toList(), [
        'A washer and an oven',
        _text,
        'Add a thing',
      ]);
      expect(nodes.first.flagsCollection.isImage, isTrue);
      handle.dispose();
    });

    testWidgets('passes the Flutter tap target guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_state()));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });

  group('targets', () {
    testWidgets('the action is 44 drawn with a 48 hit area', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(barHost(_state()));

      final button = find.descendant(
        of: _action,
        matching: find.byType(FilledButton),
      );
      expect(
        tester.getSize(button).height,
        greaterThanOrEqualTo(AppSizes.minDrawn),
      );
      expect(
        tester.getSemantics(button).rect.height,
        greaterThanOrEqualTo(AppSizes.minTarget),
      );
      handle.dispose();
    });
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      test('title and body 4.5:1 on the page ($name)', () {
        final scheme = theme.colorScheme;
        expectContrast(
          {
            'title/ground': (scheme.onSurface, scheme.surface),
            'body/ground': (scheme.onSurfaceVariant, scheme.surface),
            'action/primary': (scheme.onPrimary, scheme.primary),
          },
          minimum: 4.5,
          reason: name,
        );
      });
    }
  });

  group('right to left', () {
    testWidgets('stays centered and builds without errors', (tester) async {
      await tester.pumpWidget(barHost(_state()));
      final center = tester.getCenter(find.byType(AppEmptyState)).dx;

      await tester.pumpWidget(barHost(_state(), direction: TextDirection.rtl));

      expect(tester.getCenter(_title).dx, closeTo(center, 0.5));
      expect(tester.getCenter(_action).dx, closeTo(center, 0.5));
      expect(tester.takeException(), isNull);
    });
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const title = 'Todavía no hay cosas compartidas en la casa';
    const body =
        'Añade la lavadora, el horno o cualquier cosa que la casa se turne '
        'para usar entre todas las personas que viven aquí.';
    const action = 'Añadir una cosa compartida';

    // At 2.0x the state is taller than the 600 high test screen. It is meant
    // for a scrollable screen, so the tests give it one.
    Widget scrolling(Widget child) => SingleChildScrollView(child: child);

    testWidgets('wraps, grows and never clips or overflows', (tester) async {
      await tester.pumpWidget(
        barHost(
          scrolling(_state(title: title, body: body, actionLabel: action)),
        ),
      );
      final base = tester.getSize(find.byType(AppEmptyState)).height;

      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          barHost(
            scrolling(_state(title: title, body: body, actionLabel: action)),
            textScale: 2,
            direction: direction,
          ),
        );

        expect(tester.takeException(), isNull, reason: '$direction');
        final state = tester.getRect(find.byType(AppEmptyState));
        expect(state.height, greaterThan(base));
        for (final finder in [_title, _body, _action]) {
          final rect = tester.getRect(finder);
          expect(state.contains(rect.topLeft), isTrue);
          expect(state.contains(rect.bottomRight), isTrue);
        }
        for (final finder in [_title, _body]) {
          expect(
            tester.renderObject<RenderParagraph>(finder).didExceedMaxLines,
            isFalse,
          );
        }
        expect(
          tester.getRect(_title).bottom,
          lessThanOrEqualTo(tester.getRect(_body).top),
        );
        expect(
          tester.getRect(_body).bottom,
          lessThanOrEqualTo(tester.getRect(_action).top),
        );
      }
    });

    testWidgets('the text is never scaled down', (tester) async {
      await tester.pumpWidget(barHost(_state(title: 'Hola')));
      final base = tester.getSize(_title).height;

      await tester.pumpWidget(barHost(_state(title: 'Hola'), textScale: 2));

      expect(tester.getSize(_title).height, closeTo(base * 2, 1));
    });
  });
}
