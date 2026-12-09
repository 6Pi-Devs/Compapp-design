import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/equal_pair.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';
import '../helpers/painted_color.dart';
import '../helpers/painted_pixels.dart';
import '../helpers/word_breaks.dart';

const _code = '4829 1736';
const _label = 'Your personal code';
const _hint = 'Give it to whoever manages a home';

/// The width of the card on a 390 phone, inside the 16 of the page on each
/// side, as on the artboards.
const _phone = 358.0;

/// A sheen that stands off the card: no band, and no ticker.
const _off = AlwaysStoppedAnimation<double>(1);

CodeCard _card({
  String code = _code,
  String label = _label,
  String copy = 'Copy',
  String copied = 'Copied',
  String share = 'Share',
  String? hint,
  String? regenerate,
  bool isCopied = false,
  VoidCallback? onCopy,
  VoidCallback? onShare,
  VoidCallback? onRegenerate,
  ValueListenable<double>? sheen = _off,
}) => CodeCard(
  code: code,
  label: label,
  copyLabel: copy,
  copiedLabel: copied,
  shareLabel: share,
  copied: isCopied,
  hint: hint,
  regenerateLabel: regenerate,
  onRegenerate: onRegenerate,
  sheenPosition: sheen,
  onCopy: onCopy ?? () {},
  onShare: onShare ?? () {},
);

Widget _reduced(Widget child) =>
    AppAccessibilityScope(reduceMotion: true, child: child);

Finder get _root => find.byKey(const Key('account.code'));
Finder get _value => find.byKey(const Key('account.code.value'));
Finder get _copy => find.byKey(const Key('account.code.copy'));
Finder get _share => find.byKey(const Key('account.code.share'));
Finder get _regenerate => find.byKey(const Key('account.code.regenerate'));

/// The Material button inside an `AppButton`: the node assistive technology
/// sees.
Finder _node(Finder button) => find.descendant(
  of: button,
  matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
);

Finder _icon(Finder button) =>
    find.descendant(of: button, matching: find.byType(AppIcon));

/// The plate under the code.
Finder get _plate =>
    find.ancestor(of: _value, matching: find.byType(DecoratedBox)).first;

/// The mean luminance of every pixel of the card.
Future<double> _brightness(WidgetTester tester) async {
  final pixels = await paintedPixels(tester, hostBoundaryKey);
  return pixels
          .map((pixel) => pixel.computeLuminance())
          .reduce((a, b) => a + b) /
      pixels.length;
}

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('content', () {
    testWidgets('shows the title, the code and the two buttons, and no hint '
        'or regenerate action unless given', (tester) async {
      await tester.pumpWidget(host(_card()));

      expect(find.text(_label), findsOneWidget);
      expect(find.text(_code), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      expect(_regenerate, findsNothing);
      expect(find.text(_hint), findsNothing);
      expect(tester.widget<AppIcon>(_icon(_copy)).icon, AppIcons.copy);
      expect(tester.widget<AppIcon>(_icon(_share)).icon, AppIcons.share);
      for (final key in [_copy, _share]) {
        final button = tester.widget<AppButton>(key);
        expect(button.variant, AppButtonVariant.secondary);
      }
    });

    testWidgets('shows the hint under the title and the regenerate action '
        'under the buttons, a ghost button with its glyph', (tester) async {
      await tester.pumpWidget(
        host(_card(hint: _hint, regenerate: 'New code', onRegenerate: () {})),
      );

      expect(find.text(_hint), findsOneWidget);
      expect(
        tester.getRect(find.text(_hint)).top,
        greaterThan(tester.getRect(find.text(_label)).bottom),
      );
      expect(
        tester.getRect(find.text(_hint)).bottom,
        lessThan(tester.getRect(_value).top),
      );
      final regenerate = tester.widget<AppButton>(_regenerate);
      expect(regenerate.label, 'New code');
      expect(regenerate.variant, AppButtonVariant.ghost);
      expect(regenerate.icon, AppIcons.regenerate);
      expect(
        tester.getRect(_regenerate).top,
        greaterThan(tester.getRect(_copy).bottom),
      );
      expect(
        tester.getCenter(_regenerate).dx,
        closeTo(tester.getCenter(_root).dx, 0.5),
      );
    });

    testWidgets('the code is the code style in ink, as written', (
      tester,
    ) async {
      await tester.pumpWidget(host(_card()));

      final style = tester.widget<Text>(_value).style!;
      expect(style.fontSize, AppTypography.code.fontSize);
      expect(style.letterSpacing, 3);
      expect(style.fontFamily, AppTypography.code.fontFamily);
      expect(style.fontFeatures, AppTypography.code.fontFeatures);
      expect(tester.widget<Text>(_value).data, _code);
    });

    testWidgets('copied says copiedLabel with a check on the copy button', (
      tester,
    ) async {
      await tester.pumpWidget(host(_card(isCopied: true)));

      expect(find.text('Copied'), findsOneWidget);
      expect(find.text('Copy'), findsNothing);
      expect(tester.widget<AppIcon>(_icon(_copy)).icon, AppIcons.check);
      expect(tester.widget<AppIcon>(_icon(_share)).icon, AppIcons.share);
      expect(find.text('Share'), findsOneWidget);
    });

    testWidgets('fills the width, with the buttons as equal halves inside '
        'the card', (tester) async {
      await tester.pumpWidget(host(_card(), width: _phone));
      final card = tester.getRect(_root);

      expect(card.width, _phone);
      expect(tester.getSize(_copy).width, tester.getSize(_share).width);
      expect(
        tester.getRect(_share).left - tester.getRect(_copy).right,
        AppSpacing.sm,
      );
      expect(tester.getRect(_copy).left, card.left + AppSpacing.md);
      expect(tester.getRect(_share).right, card.right - AppSpacing.md);
      expect(tester.getRect(_copy).top, tester.getRect(_share).top);
      expect(tester.getRect(_copy).bottom, card.bottom - AppSpacing.md);
      expect(
        tester.getRect(_copy).top - tester.getRect(_plate).bottom,
        AppSpacing.sm + AppSpacing.xs,
      );
    });

    testWidgets('the code sits on a plate as wide as the content', (
      tester,
    ) async {
      await tester.pumpWidget(host(_card()));
      final card = tester.getRect(_root);
      final plate = tester.getRect(_plate);

      expect(plate.left, card.left + AppSpacing.md);
      expect(plate.right, card.right - AppSpacing.md);
      expect(tester.getRect(_value).top - plate.top, AppSpacing.md);
      expect(plate.bottom - tester.getRect(_value).bottom, AppSpacing.md);
    });

    testWidgets('the buttons are at least 48 tall', (tester) async {
      await tester.pumpWidget(
        host(_card(regenerate: 'New code', onRegenerate: () {})),
      );

      for (final button in [_copy, _share, _regenerate]) {
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('can be measured by intrinsic sizing, as the goldens do', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          IntrinsicHeight(
            child: _card(hint: _hint, regenerate: 'New code'),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('needs every text it shows', (tester) async {
      expect(() => _card(code: ''), throwsAssertionError);
      expect(() => _card(label: ''), throwsAssertionError);
      expect(() => _card(copy: ''), throwsAssertionError);
      expect(() => _card(copied: ''), throwsAssertionError);
      expect(() => _card(share: ''), throwsAssertionError);
      expect(() => _card(hint: ''), throwsAssertionError);
      expect(() => _card(regenerate: ''), throwsAssertionError);
    });
  });

  group('actions', () {
    testWidgets('each button calls its own callback once per tap', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        host(
          _card(
            regenerate: 'New code',
            onCopy: () => calls.add('copy'),
            onShare: () => calls.add('share'),
            onRegenerate: () => calls.add('regenerate'),
          ),
        ),
      );

      await tester.tap(_copy);
      await tester.pump();
      expect(calls, ['copy']);

      await tester.tap(_share);
      await tester.pump();
      expect(calls, ['copy', 'share']);

      await tester.tap(_regenerate);
      await tester.pump();
      expect(calls, ['copy', 'share', 'regenerate']);
    });

    testWidgets('a null onRegenerate disables the action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_card(regenerate: 'New code')));

      expect(
        tester.getSemantics(_node(_regenerate)),
        isSemantics(label: 'New code', isButton: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('the copy button still copies after it was copied', (
      tester,
    ) async {
      var copies = 0;
      await tester.pumpWidget(
        host(_card(isCopied: true, onCopy: () => copies++)),
      );

      await tester.tap(_copy);
      await tester.pump();

      expect(copies, 1);
    });

    testWidgets('a tap on the code, the title or the card does nothing', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        host(_card(hint: _hint, onCopy: () => calls++, onShare: () => calls++)),
      );

      await tester.tap(_value);
      await tester.tap(find.text(_label));
      await tester.tap(find.text(_hint));
      await tester.pump();

      expect(calls, 0);
    });

    testWidgets('Tab visits copy, share and regenerate, and Enter and Space '
        'activate them', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        host(
          _card(
            regenerate: 'New code',
            onCopy: () => calls.add('copy'),
            onShare: () => calls.add('share'),
            onRegenerate: () => calls.add('regenerate'),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(calls, ['copy', 'share', 'regenerate']);
    });

    testWidgets('has two tab stops: the code and the card are not '
        'focusable', (tester) async {
      await tester.pumpWidget(host(_card(hint: _hint)));

      final focusable = FocusManager.instance.rootScope.traversalDescendants
          .where(
            (node) =>
                node is! FocusScopeNode &&
                node.canRequestFocus &&
                !node.skipTraversal,
          );
      expect(focusable, hasLength(2));
    });

    testWidgets('a semantic tap activates the button', (tester) async {
      final handle = tester.ensureSemantics();
      var shares = 0;
      await tester.pumpWidget(host(_card(onShare: () => shares++)));

      tester.semantics.tap(find.semantics.byLabel('Share'));
      await tester.pump();

      expect(shares, 1);
      handle.dispose();
    });
  });

  group('sheen', () {
    testWidgets('without a position it sweeps on a ticker, across the card '
        'in the first part of the loop, then rests off it', (tester) async {
      await tester.pumpWidget(host(_card(sheen: null)));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      final rest = await _brightness(tester);

      // Halfway through the sweep the band crosses the middle of the card.
      await tester.pump(AppMotion.sheen * (AppMotion.sheenSweep / 2));
      final crossing = await _brightness(tester);
      expect(crossing, greaterThan(rest));

      // After the sweep it rests off the card until the loop ends.
      await tester.pump(AppMotion.sheen * (AppMotion.sheenSweep / 2 + 0.1));
      expect(await _brightness(tester), closeTo(rest, 1e-6));

      // And crosses again in the next loop.
      await tester.pump(
        AppMotion.sheen * (1 - AppMotion.sheenSweep - 0.1) +
            AppMotion.sheen * (AppMotion.sheenSweep / 2),
      );
      expect(await _brightness(tester), closeTo(crossing, 1e-4));
    });

    testWidgets('a position stands the band there and runs no ticker', (
      tester,
    ) async {
      final position = ValueNotifier<double>(1);
      addTearDown(position.dispose);
      await tester.pumpWidget(host(_card(sheen: position)));
      expect(tester.binding.transientCallbackCount, 0);
      final off = await _brightness(tester);

      position.value = 0;
      await tester.pump();
      final middle = await _brightness(tester);
      expect(middle, greaterThan(off));

      position.value = -0.5;
      await tester.pump();
      expect(await _brightness(tester), isNot(closeTo(middle, 1e-6)));

      for (final outside in [-1.0, -3.0, 1.0, 3.0]) {
        position.value = outside;
        await tester.pump();
        expect(
          await _brightness(tester),
          closeTo(off, 1e-6),
          reason: '$outside is off the card',
        );
      }
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('a card that starts driven and is let go sweeps on its own, '
        'and stops ticking when driven again', (tester) async {
      await tester.pumpWidget(host(_card()));
      expect(tester.binding.transientCallbackCount, 0);

      await tester.pumpWidget(host(_card(sheen: null)));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.pumpWidget(host(_card()));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('reduce motion shows no sheen, driven or not, and runs no '
        'ticker', (tester) async {
      await tester.pumpWidget(host(_reduced(_card())));
      final off = await _brightness(tester);

      await tester.pumpWidget(host(_reduced(_card(sheen: null))));
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pump(AppMotion.sheen * (AppMotion.sheenSweep / 2));
      expect(await _brightness(tester), closeTo(off, 1e-6));

      await tester.pumpWidget(
        host(_reduced(_card(sheen: const AlwaysStoppedAnimation(0)))),
      );
      expect(await _brightness(tester), closeTo(off, 1e-6));
    });

    testWidgets('turning reduce motion on stops the ticker of a sweeping '
        'card', (tester) async {
      await tester.pumpWidget(host(_card(sheen: null)));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.pumpWidget(host(_reduced(_card(sheen: null))));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('with tickers off, as on a route below or another tab, it '
        'does not tick', (tester) async {
      await tester.pumpWidget(
        host(TickerMode(enabled: false, child: _card(sheen: null))),
      );

      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('the content is a repaint boundary of its own inside the '
        'card, so a moving band repaints only the foil', (tester) async {
      await tester.pumpWidget(host(_card()));

      final boundaries = find.ancestor(
        of: _plate,
        matching: find.byType(RepaintBoundary),
      );
      final inside = boundaries.evaluate().where(
        (element) => find
            .descendant(of: _root, matching: find.byWidget(element.widget))
            .evaluate()
            .isNotEmpty,
      );
      expect(inside, isNotEmpty);
      expect(
        tester.renderObject(_root),
        isA<RenderRepaintBoundary>(),
        reason: 'and the card is one too, so it does not repaint the page',
      );
    });
  });

  group('look', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;

      testWidgets('the foil runs from iris-soft at the top start to '
          'mint-soft at the bottom end ($name)', (tester) async {
        await tester.pumpWidget(
          host(_reduced(_card()), theme: theme, background: scheme.surface),
        );
        final card = tester
            .getRect(_root)
            .shift(-tester.getTopLeft(find.byKey(hostBoundaryKey)));
        const inset = AppRadius.tile;

        Future<List<Color>> around(Offset at) => paintedPixels(
          tester,
          hostBoundaryKey,
          region: Rect.fromCenter(center: at, width: 4, height: 4),
        );

        final start = await around(
          card.topLeft + const Offset(inset, inset / 2),
        );
        final end = await around(
          card.bottomRight - const Offset(inset, inset / 2),
        );
        final first = scheme.primaryContainer;
        final last = colors.mintSoft;

        expect(
          closestColorDistance(start, first),
          lessThan(closestColorDistance(start, last)),
        );
        expect(
          closestColorDistance(end, last),
          lessThan(closestColorDistance(end, first)),
        );
      });

      testWidgets('the title, the hint and the code are drawn in ink, the '
          'code on the plate ($name)', (tester) async {
        await tester.pumpWidget(
          host(
            _reduced(_card(label: 'Code', hint: 'Hint', code: 'Aa')),
            theme: theme,
            background: scheme.surface,
          ),
        );

        final box = tester.getTopLeft(find.byKey(hostBoundaryKey));
        // The title and the hint start at the start of their line; the
        // first glyph is a solid square in the test font.
        for (final text in [find.text('Code'), find.text('Hint')]) {
          final line = tester.getRect(text);
          expect(
            await paintedColorAt(
              tester,
              hostBoundaryKey,
              Offset(line.left + 2, line.center.dy) - box,
            ),
            isSameColorAs(scheme.onSurface),
          );
        }
        expect(
          await paintedColorAtCenter(tester, hostBoundaryKey, _value),
          isSameColorAs(scheme.onSurface),
        );
        final plate = tester.widget<DecoratedBox>(_plate).decoration;
        expect((plate as ShapeDecoration).color, colors.foilPlate);
      });

      testWidgets('the buttons are secondary buttons, and the copied label '
          'and check are drawn in ink ($name)', (tester) async {
        await tester.pumpWidget(
          host(
            _card(isCopied: true, copied: 'Done'),
            theme: theme,
            background: scheme.surface,
          ),
        );
        final box = tester.getRect(find.byKey(hostBoundaryKey));

        expect(
          await paintedColorAtCenter(
            tester,
            hostBoundaryKey,
            find.text('Done'),
          ),
          isSameColorAs(scheme.onSurface),
        );
        expect(
          closestColorDistance(
            await paintedPixels(
              tester,
              hostBoundaryKey,
              region: tester.getRect(_icon(_copy)).shift(-box.topLeft),
            ),
            scheme.onSurface,
          ),
          lessThan(0.25),
          reason: 'the check is drawn in ink, as dark as a thin stroke gets',
        );
      });

      testWidgets('is calm: no danger color is drawn ($name)', (tester) async {
        for (final isCopied in [false, true]) {
          await tester.pumpWidget(
            host(
              _card(
                isCopied: isCopied,
                regenerate: 'New code',
                sheen: const AlwaysStoppedAnimation(0),
              ),
              theme: theme,
              background: scheme.surface,
            ),
          );
          final pixels = await paintedPixels(tester, hostBoundaryKey);

          expect(countPixels(pixels, scheme.error), 0);
          expect(countPixels(pixels, scheme.errorContainer), 0);
        }
      });

      testWidgets('keyboard focus draws an ink ring around a button ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(_reduced(_card()), theme: theme, background: scheme.surface),
        );
        final box = tester.getRect(find.byKey(hostBoundaryKey));
        final button = tester.getRect(_copy);
        final probe = Offset(
          button.center.dx - box.left,
          button.bottom - box.top + 1,
        );
        expect(
          await paintedColorAt(tester, hostBoundaryKey, probe),
          isNot(isSameColorAs(scheme.onSurface)),
          reason: 'no ring before focus',
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          await paintedColorAt(tester, hostBoundaryKey, probe),
          isSameColorAs(scheme.onSurface),
        );
      });
    }
  });

  group('intrinsic sizes', () {
    setUpAll(loadBundledFonts);

    const label = 'Tu código personal de la casa';

    CodeCard longCard() => _card(
      label: label,
      copy: 'Copiar',
      copied: 'Copiado',
      share: 'Compartir',
    );

    Finder pair() => find.byWidgetPredicate((widget) => widget is EqualPair);

    for (final scale in [1.0, 2.0]) {
      for (final width in [232.0, 432.0]) {
        testWidgets('the pair answers its sizes as it lays out, at $width '
            'wide and ${scale}x', (tester) async {
          // A narrow column at 2.0x is taller than the default surface.
          tester.view.physicalSize *= 8;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            host(longCard(), width: width, textScale: scale),
          );
          final box = tester.renderObject<RenderBox>(pair());

          expect(box.getMinIntrinsicHeight(box.size.width), box.size.height);
          expect(box.getMaxIntrinsicHeight(box.size.width), box.size.height);
          expect(box.getDryLayout(box.constraints), box.size);
        });
      }
    }

    testWidgets('at its largest intrinsic width the buttons are side by side '
        'and nothing wraps: more room does not make it shorter', (
      tester,
    ) async {
      await tester.pumpWidget(host(longCard()));
      final widest = tester
          .renderObject<RenderBox>(_root)
          .getMaxIntrinsicWidth(double.infinity);

      await tester.pumpWidget(host(longCard(), width: widest));
      expect(tester.getRect(_copy).top, tester.getRect(_share).top);
      expect(
        tester.getRect(_copy).right,
        lessThan(tester.getRect(_share).left),
      );
      final snug = tester.getSize(_root).height;

      await tester.pumpWidget(host(longCard(), width: widest + 200));
      expect(tester.getSize(_root).height, snug);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('at its least intrinsic width no word is cut and the '
          'buttons stack, at ${scale}x', (tester) async {
        tester.view.physicalSize *= 8;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(host(longCard(), textScale: scale));
        final least = tester
            .renderObject<RenderBox>(_root)
            .getMinIntrinsicWidth(double.infinity);

        await tester.pumpWidget(
          host(longCard(), width: least, textScale: scale),
        );

        expect(tester.takeException(), isNull);
        expectNoMidWordBreaks(tester, find.text('Compartir'));
        expectNoMidWordBreaks(tester, find.text('Copiar'));
        expect(
          tester.getRect(_share).top,
          greaterThanOrEqualTo(tester.getRect(_copy).bottom),
        );
      });
    }
  });

  group('right to left', () {
    testWidgets('the copy button is at the start, the right', (tester) async {
      await tester.pumpWidget(host(_card(), direction: TextDirection.rtl));

      expect(
        tester.getRect(_copy).center.dx,
        greaterThan(tester.getRect(_share).center.dx),
      );
      expect(
        tester.getRect(_copy).right,
        tester.getRect(_root).right - AppSpacing.md,
      );
      expect(
        tester.getRect(_share).left,
        tester.getRect(_root).left + AppSpacing.md,
      );
    });

    testWidgets('the code still reads left to right and stays centered', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(host(_card(), direction: direction));

        expect(
          tester.renderObject<RenderParagraph>(_value).textDirection,
          TextDirection.ltr,
          reason: '$direction',
        );
        expect(
          tester.getRect(_value).center.dx,
          closeTo(tester.getRect(_plate).center.dx, 0.5),
        );
      }
    });

    testWidgets('the title and the hint follow the text direction, the glyph '
        'tile at the start', (tester) async {
      await tester.pumpWidget(
        host(_card(hint: _hint), direction: TextDirection.rtl),
      );

      for (final text in [_label, _hint]) {
        expect(
          tester.renderObject<RenderParagraph>(find.text(text)).textDirection,
          TextDirection.rtl,
        );
      }
      final tile = find.descendant(
        of: _root,
        matching: find.byWidgetPredicate(
          (widget) => widget is AppIcon && widget.icon == AppIcons.adminKey,
        ),
      );
      expect(
        tester.getCenter(tile).dx,
        greaterThan(tester.getRect(find.text(_label)).right),
      );
    });
  });

  group('semantics', () {
    testWidgets('the title, the hint and the code are one node named by the '
        'label with the code spelled out, and the buttons are their own', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(_card(hint: _hint, regenerate: 'New code', onRegenerate: () {})),
      );

      final data = tester.getSemantics(_value).getSemanticsData();
      expect(data.label, _label);
      expect(data.hint, _hint);
      expect(data.attributedValue.string, _code);
      expect(data.attributedValue.attributes, hasLength(1));
      final spell = data.attributedValue.attributes.single;
      expect(spell, isA<SpellOutStringAttribute>());
      expect(spell.range, const TextRange(start: 0, end: _code.length));
      expect(data.flagsCollection.isButton, isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);

      for (final (button, label) in [
        (_copy, 'Copy'),
        (_share, 'Share'),
        (_regenerate, 'New code'),
      ]) {
        expect(
          tester.getSemantics(_node(button)),
          isSemantics(
            label: label,
            isButton: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      expect(semanticsLabels(tester), [_label, 'Copy', 'Share', 'New code']);
      handle.dispose();
    });

    testWidgets('copied renames the copy button and nothing is said '
        'twice', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_card(isCopied: true)));

      expect(semanticsLabels(tester), [_label, 'Copied', 'Share']);
      handle.dispose();
    });

    testWidgets('the foil and the sheen add nothing', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(_card(sheen: const AlwaysStoppedAnimation(0))),
      );

      expect(semanticsLabels(tester), [_label, 'Copy', 'Share']);
      handle.dispose();
    });

    for (final (name, wrap) in <(String, Widget Function(Widget))>[
      (
        'a labeled container',
        (child) => Semantics(container: true, label: 'Account', child: child),
      ),
      (
        'a list view',
        (child) => SizedBox(height: 600, child: ListView(children: [child])),
      ),
      ('a card', (child) => Card(child: child)),
    ]) {
      testWidgets('keeps the code and the buttons apart under $name', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(host(wrap(_card())));

        expect(tester.getSemantics(_value).getSemanticsData().label, _label);
        expect(
          tester.getSemantics(_node(_copy)).getSemanticsData().label,
          'Copy',
        );
        expect(
          tester.getSemantics(_node(_share)).getSemanticsData().label,
          'Share',
        );
        expect(
          semanticsLabels(
            tester,
          ).where((label) => const {_label, 'Copy', 'Share'}.contains(label)),
          [_label, 'Copy', 'Share'],
          reason: 'each said once, none merged into the parent',
        );
        handle.dispose();
      });
    }
  });

  group('contrast', () {
    for (final (name, theme) in themes) {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;
      final foil = [
        scheme.primaryContainer,
        colors.foilSky,
        colors.emberSoft,
        colors.foilButter,
        colors.mintSoft,
      ];

      test('the title and the hint reach 4.5:1 on every foil stop, with the '
          'sheen over it or not, and the code on the plate ($name)', () {
        expectContrast(
          {
            for (final (i, stop) in foil.indexed) ...{
              'ink/stop $i': (scheme.onSurface, stop),
              'ink/stop $i under the sheen': (
                scheme.onSurface,
                Color.alphaBlend(colors.foilSheen, stop),
              ),
              'code/plate over stop $i': (
                scheme.onSurface,
                Color.alphaBlend(colors.foilPlate, stop),
              ),
              'regenerate/stop $i': (colors.irisDeep, stop),
            },
            'button label': (scheme.onSurface, scheme.surface),
          },
          minimum: 4.5,
          reason: name,
        );
      });

      test('the glyph of the tile and the focus ring reach 3:1 ($name)', () {
        expectContrast(
          {
            'glyph/tile': (scheme.onSurface, scheme.surface),
            for (final (i, stop) in foil.indexed)
              'focus ring/stop $i': (scheme.onSurface, stop),
          },
          minimum: 3,
          reason: name,
        );
      });
    }
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    const label = 'Tu código personal de la casa';
    const hint = 'Dáselo a quien gestiona una casa';

    CodeCard longCard({bool isCopied = false}) => _card(
      label: label,
      hint: hint,
      copy: 'Copiar',
      copied: 'Copiado',
      share: 'Compartir',
      regenerate: 'Generar otro código',
      isCopied: isCopied,
    );

    testWidgets('grows at 1.3, 1.5 and 2.0 without clipping or cutting a '
        'word', (tester) async {
      tester.view.physicalSize *= 4;
      addTearDown(tester.view.reset);
      for (final isCopied in [false, true]) {
        await tester.pumpWidget(
          host(longCard(isCopied: isCopied), width: _phone),
        );
        final base = tester.getSize(_value).height;

        for (final scale in [1.0, 1.3, 1.5, 2.0]) {
          await tester.pumpWidget(
            host(
              longCard(isCopied: isCopied),
              textScale: scale,
              width: _phone,
            ),
          );
          final reason = 'copied $isCopied at ${scale}x';
          final card = tester.getRect(_root);
          final plate = tester.getRect(_plate);
          final copy = tester.getRect(_copy);
          final share = tester.getRect(_share);

          expect(tester.takeException(), isNull, reason: reason);
          expect(
            tester.getSize(_value).height,
            greaterThanOrEqualTo(base * scale - 1),
            reason: '$reason: the text is scaled, never clamped',
          );
          for (final box in [
            tester.getRect(_value),
            tester.getRect(find.text(label)),
            tester.getRect(find.text(hint)),
            tester.getRect(_regenerate),
          ]) {
            expect(box.left, greaterThanOrEqualTo(card.left), reason: reason);
            expect(box.right, lessThanOrEqualTo(card.right), reason: reason);
            expect(box.bottom, lessThanOrEqualTo(card.bottom), reason: reason);
          }
          expect(
            tester.getRect(_value).bottom,
            lessThanOrEqualTo(plate.bottom),
            reason: reason,
          );
          for (final text in [_value, find.text(label), find.text(hint)]) {
            expectNoMidWordBreaks(tester, text, reason: reason);
          }
          for (final text in [
            if (isCopied) 'Copiado' else 'Copiar',
            'Compartir',
          ]) {
            expectNoMidWordBreaks(tester, find.text(text), reason: reason);
          }

          final stacked = share.top >= copy.bottom;
          expect(copy.width, share.width, reason: reason);
          if (stacked) {
            expect(share.top - copy.bottom, AppSpacing.sm, reason: reason);
          } else {
            expect(copy.top, share.top, reason: reason);
            expect(copy.height, share.height, reason: reason);
          }
          expect(
            stacked,
            scale > 1.0,
            reason: '$reason: side by side until a word does not fit a half',
          );
        }
      }
    });

    testWidgets('the code wraps at its space when a group no longer fits one '
        'line, and never inside a group', (tester) async {
      tester.view.physicalSize *= 4;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(longCard(), textScale: 2));

      final lines = tester
          .renderObject<RenderParagraph>(_value)
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: _code.length),
          );
      final tops = {for (final box in lines) box.top.round()};
      expect(tops, hasLength(2), reason: 'two lines, one group each');
      expectNoMidWordBreaks(tester, _value);
    });

    testWidgets('right to left grows the same way at 2.0', (tester) async {
      tester.view.physicalSize *= 4;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(longCard(), textScale: 2, direction: TextDirection.rtl),
      );

      expect(tester.takeException(), isNull);
      expectNoMidWordBreaks(tester, _value);
      expectNoMidWordBreaks(tester, find.text(label));
      expect(
        tester.getRect(_copy).top,
        lessThan(tester.getRect(_share).top),
        reason: 'stacked, copy first',
      );
    });
  });
}
