import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/host.dart' show semanticsNodes;

const _title = 'Home settings';
const _spanishTitle = 'Ajustes de la casa compartida, con sus habitaciones';

final Finder _back = find.byKey(const Key('topBar.back'));
final Finder _submit = find.byKey(const Key('formPage.submit'));
final Finder _fields = find.byKey(const Key('formPage.fields'));
final Finder _card = find.byKey(const Key('formPage.card'));
final Finder _secondary = find.byKey(const Key('formPage.secondary'));
final Finder _heading = find.byKey(const Key('topBar.title'));
final Finder _button = find.descendant(
  of: _submit,
  matching: find.byType(FilledButton),
);

/// [count] fields named "Field 0", "Field 1" and so on, with their controllers.
List<AppTextField> _textFields(
  WidgetTester tester,
  int count, {
  String prefix = 'Field',
}) {
  return [
    for (var i = 0; i < count; i++)
      AppTextField(
        key: Key('test.field.$i'),
        label: '$prefix $i',
        controller: _controller(tester),
      ),
  ];
}

TextEditingController _controller(WidgetTester tester) {
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  return controller;
}

AppFormPage _page({
  required List<Widget> fields,
  String title = _title,
  String backLabel = 'Back',
  bool hasBack = true,
  VoidCallback? onBack,
  String submitLabel = 'Save',
  VoidCallback? onSubmit,
  AppFormSubmitVariant submitVariant = AppFormSubmitVariant.primary,
  List<FormSecondaryAction> secondaryActions = const [],
  String? intro,
  bool submitting = false,
  String? submittingLabel,
  bool disabled = false,
  bool paintsGround = true,
}) => AppFormPage(
  intro: intro,
  title: title,
  backLabel: hasBack ? backLabel : null,
  onBack: hasBack ? onBack ?? () {} : null,
  fields: fields,
  secondaryActions: secondaryActions,
  submitLabel: submitLabel,
  submitVariant: submitVariant,
  onSubmit: disabled ? null : onSubmit ?? () {},
  submitting: submitting,
  submittingLabel: submittingLabel,
  paintsGround: paintsGround,
);

FormSecondaryAction _action(
  String id, {
  VoidCallback? onPressed,
  bool disabled = false,
  String? semanticLabel,
  FormSecondaryVariant variant = FormSecondaryVariant.ghost,
}) => FormSecondaryAction(
  id: id,
  variant: variant,
  label: 'Action $id',
  onPressed: disabled ? null : onPressed ?? () {},
  semanticLabel: semanticLabel,
);

Finder _secondaryAction(String id) => find.byKey(Key('formPage.secondary.$id'));

/// Shows [page] as the home of an app on a screen of [size], with the keyboard
/// and the home indicator the way a phone reports them: while the keyboard is
/// up the bottom padding is already taken out.
Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(320, 568),
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  double keyboard = 0,
  double homeIndicator = 0,
  double statusBar = 0,
  ThemeData? theme,
  bool settle = true,
}) async {
  final padding = keyboard > 0 ? 0.0 : homeIndicator;
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: statusBar, bottom: padding)
    ..viewPadding = FakeViewPadding(top: statusBar, bottom: homeIndicator)
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? CompappTheme.light,
      builder: (context, app) => Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
      ),
      home: page,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // A spinner never settles.
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Which part has the focus: "back", "submit", the label of a field or other.
String _focused() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return 'none';
  String? found;
  (context as Element).visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is AppTextField) {
      found = widget.label;
    } else if (widget.key == const Key('topBar.back')) {
      found = 'back';
    } else if (widget.key == const Key('formPage.submit')) {
      found = 'submit';
    } else if (widget is AppButton &&
        (widget.key as ValueKey<String>?)?.value.startsWith(
              'formPage.secondary.',
            ) ==
            true) {
      found = widget.label;
    }
    return found == null;
  });
  return found ?? 'other';
}

Future<void> _tab(WidgetTester tester, {bool shift = false}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadBundledFonts);

  group('content and callbacks', () {
    testWidgets('stacks the bar, the fields in order and the button', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 3)),
        size: const Size(360, 640),
      );

      expect(find.text(_title), findsOneWidget);
      final tops = [
        for (var i = 0; i < 3; i++)
          tester.getTopLeft(find.byKey(Key('test.field.$i'))).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(tester.getTopLeft(_heading).dy, lessThan(tops.first));
      expect(
        tester.getTopLeft(_submit).dy,
        greaterThan(
          tester.getRect(find.byKey(const Key('test.field.2'))).bottom,
        ),
      );
      expect(
        tester.getRect(_submit).bottom,
        640 - AppSpacing.md,
        reason: 'the button sits at the bottom of the screen',
      );
      expect(tester.getSize(_submit).width, 360 - 2 * AppSpacing.md);
      expect(
        tester.getSize(find.byKey(const Key('test.field.0'))).width,
        360 - 4 * AppSpacing.md,
        reason: 'the fields fill their Clay card, inside its padding',
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('test.field.1'))).dy -
            tester.getRect(find.byKey(const Key('test.field.0'))).bottom,
        AppSpacing.md,
        reason: 'the fields are 16 apart',
      );
    });

    testWidgets('the back button and the submit button call the app', (
      tester,
    ) async {
      var back = 0;
      var submitted = 0;
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          onBack: () => back++,
          onSubmit: () => submitted++,
        ),
      );

      await tester.tap(_back);
      await tester.tap(_submit);
      await tester.tap(_submit);

      expect((back, submitted), (1, 2));
    });

    testWidgets('a null onSubmit disables the button', (tester) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 1), disabled: true),
      );

      expect(tester.widget<FilledButton>(_button).onPressed, isNull);
    });

    testWidgets('while submitting the button waits and says so', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var submitted = 0;
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          submitting: true,
          submittingLabel: 'Saving',
          onSubmit: () => submitted++,
        ),
        settle: false,
      );

      await tester.tap(_submit, warnIfMissed: false);
      expect(submitted, 0);
      final node = tester.getSemantics(_button);
      expect(node.label, 'Save');
      expect(node.value, 'Saving');
      handle.dispose();
    });

    testWidgets('rejects empty words', (tester) async {
      expect(() => _page(fields: const [], title: ''), throwsAssertionError);
      expect(
        () => _page(fields: const [], backLabel: ''),
        throwsAssertionError,
      );
      expect(
        () => _page(fields: const [], submitLabel: ''),
        throwsAssertionError,
      );
      expect(
        () => _page(fields: const [], submittingLabel: ''),
        throwsAssertionError,
      );
    });

    testWidgets('paints Air once under a transparent page, and the button is '
        'the pinned primary pill with no bar of its own', (tester) async {
      await _pump(tester, _page(fields: _textFields(tester, 1)));

      expect(find.byType(AppAirBackground), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(Scaffold),
          matching: find.byType(AppAirBackground),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        Colors.transparent,
      );
      final bottomBar = tester
          .widget<Scaffold>(find.byType(Scaffold))
          .bottomNavigationBar!;
      expect(
        find.descendant(
          of: find.byWidget(bottomBar),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).border != null,
          ),
        ),
        findsNothing,
        reason: 'no line above the button',
      );
      expect(
        tester.widget<AppButton>(_submit).variant,
        AppButtonVariant.primary,
      );
    });
  });

  group('safe areas', () {
    testWidgets('the bar takes the status bar and the button the indicator', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 1)),
        size: const Size(360, 640),
        statusBar: 24,
        homeIndicator: 34,
      );

      expect(tester.getRect(_back).top, greaterThan(24));
      expect(
        tester.getRect(_submit).bottom,
        640 - AppSpacing.md - 34,
        reason: 'above the home indicator',
      );
    });
  });

  group('the keyboard', () {
    for (final scale in [1.0, 2.0]) {
      testWidgets('at $scale the button rides above the keyboard and the '
          'fields are reached by scrolling', (tester) async {
        var submitted = 0;
        await _pump(
          tester,
          _page(fields: _textFields(tester, 8), onSubmit: () => submitted++),
          textScale: scale,
          keyboard: 250,
          homeIndicator: 34,
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(_submit).bottom,
          568 - 250 - AppSpacing.md,
          reason:
              'directly above the keyboard, with no room for the '
              'indicator the keyboard covers',
        );
        expect(tester.getRect(_submit).top, greaterThan(0));
        final last = find.byKey(const Key('test.field.7'));
        expect(tester.getRect(last).top, greaterThan(568 - 250));

        await tester.ensureVisible(last);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(last).bottom,
          lessThanOrEqualTo(tester.getRect(_submit).top),
        );
        await tester.tap(_submit);
        expect(submitted, 1);
      });
    }

    testWidgets('at 2.0 with the keyboard up the bar scrolls away with the '
        'fields so they keep the room', (tester) async {
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 8, prefix: 'Campo'),
          title: _spanishTitle,
        ),
        textScale: 2,
        keyboard: 250,
      );

      expect(tester.takeException(), isNull);
      final room = tester.getRect(_submit).top;
      final bar = tester.getRect(find.byType(AppTopBar)).height;
      expect(bar, greaterThan(room / 2), reason: 'the bar is the tall part');
      final field = find.byKey(const Key('test.field.0'));
      final before = tester.getTopLeft(field).dy;
      await tester.dragFrom(const Offset(160, 150), const Offset(0, -80));
      await tester.pump();

      expect(tester.getTopLeft(_heading).dy, lessThan(0.1));
      expect(tester.getTopLeft(field).dy, lessThan(before));
      await tester.ensureVisible(find.byKey(const Key('test.field.7')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a focused field is scrolled above the button', (tester) async {
      await _pump(tester, _page(fields: _textFields(tester, 8)), keyboard: 250);
      final last = find.byKey(const Key('test.field.7'));

      await tester.tap(last, warnIfMissed: false);
      await tester.showKeyboard(
        find.descendant(of: last, matching: find.byType(TextField)),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getRect(last).bottom,
        lessThanOrEqualTo(tester.getRect(_submit).top),
      );
    });

    testWidgets('the bar stays pinned while there is room', (tester) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 12)),
        size: const Size(360, 640),
      );
      final top = tester.getTopLeft(_heading).dy;

      await tester.dragFrom(const Offset(180, 300), const Offset(0, -300));
      await tester.pump();

      expect(tester.getTopLeft(_heading).dy, top);
      expect(
        tester.getTopLeft(find.byKey(const Key('test.field.0'))).dy,
        lessThan(top),
        reason: 'the fields scrolled under the bar',
      );
    });
  });

  group('focus', () {
    testWidgets('Tab goes back, the fields in order, then the button, also '
        'for the fields out of sight', (tester) async {
      await _pump(tester, _page(fields: _textFields(tester, 10)), textScale: 2);
      final last = find.byKey(const Key('test.field.9'));
      expect(tester.getRect(last).top, greaterThan(568));

      final order = <String>[];
      for (var i = 0; i < 12; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, [
        'back',
        for (var i = 0; i < 10; i++) 'Field $i',
        'submit',
      ]);

      await _tab(tester, shift: true);
      expect(_focused(), 'Field 9');
    });

    testWidgets('the page never takes focus by itself', (tester) async {
      await _pump(tester, _page(fields: _textFields(tester, 3)));

      expect(_focused(), anyOf('none', 'other'));
    });

    testWidgets('the fields keep their text and focus when the page '
        'submits', (tester) async {
      final fields = _textFields(tester, 2);
      await _pump(tester, _page(fields: fields));
      await tester.enterText(find.byType(TextField).first, 'Casa Luna');
      expect(_focused(), 'Field 0');

      await _pump(
        tester,
        _page(fields: fields, submitting: true, submittingLabel: 'Saving'),
        settle: false,
      );

      expect(_focused(), 'Field 0');
      expect(find.text('Casa Luna'), findsOneWidget);
    });

    testWidgets('new fields do not disturb the focus of the others', (
      tester,
    ) async {
      final fields = _textFields(tester, 3);
      await _pump(tester, _page(fields: fields.take(2).toList()));
      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      expect(_focused(), 'Field 1');

      await _pump(tester, _page(fields: fields));

      expect(_focused(), 'Field 1');
      expect(find.byType(TextField), findsNWidgets(3));
    });
  });

  group('text scale, width and direction', () {
    for (final scale in [1.0, 1.3, 1.5, 2.0]) {
      for (final width in [320.0, 360.0]) {
        for (final direction in TextDirection.values) {
          testWidgets('at $scale and $width wide in $direction the Spanish '
              'page wraps and nothing is clipped', (tester) async {
            await _pump(
              tester,
              _page(
                title: _spanishTitle,
                backLabel: 'Atrás',
                submitLabel: 'Guardar los cambios de la casa',
                fields: _textFields(tester, 4, prefix: 'Nombre del campo'),
              ),
              size: Size(width, 568),
              textScale: scale,
              direction: direction,
            );

            expect(tester.takeException(), isNull);
            final screen = Offset.zero & Size(width, 568);
            for (final finder in [_back, _submit, _heading]) {
              final rect = tester.getRect(finder);
              expect(rect.left, greaterThanOrEqualTo(0), reason: '$finder');
              expect(rect.right, lessThanOrEqualTo(width), reason: '$finder');
            }
            expect(screen.contains(tester.getRect(_submit).center), isTrue);
            expect(
              tester.getRect(_submit).bottom,
              568 - AppSpacing.md,
              reason:
                  'the button is always at the bottom, reached without '
                  'scrolling',
            );
            expect(
              tester.getSize(_submit).height,
              greaterThanOrEqualTo(AppSizes.minTarget),
            );
            expect(tester.getSize(_back).width, greaterThanOrEqualTo(44));
            final back = tester.getRect(_back);
            expect(
              direction == TextDirection.ltr
                  ? back.left < width / 2
                  : back.right > width / 2,
              isTrue,
              reason: 'the back button is at the start',
            );
          });
        }
      }
    }
  });

  group('as a route', () {
    for (final hasBack in [true, false]) {
      testWidgets('names the route once, by the title, and scopes it once '
          '${hasBack ? 'with' : 'without'} a back button', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          MaterialApp(
            theme: CompappTheme.light,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  key: const Key('open'),
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => _page(
                        fields: _textFields(tester, 2),
                        hasBack: hasBack,
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(const Key('open')));
        await tester.pumpAndSettle();

        final title = tester.getSemantics(_heading);
        final routes = <SemanticsNode>[];
        for (SemanticsNode? node = title; node != null; node = node.parent) {
          if (node.getSemanticsData().flagsCollection.scopesRoute) {
            routes.add(node);
          }
        }
        expect(routes, hasLength(1));
        final namers = <String>[];
        void visit(SemanticsNode node) {
          final data = node.getSemanticsData();
          if (data.flagsCollection.namesRoute) namers.add(data.label);
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        visit(routes.single);
        expect(namers, [_title]);
        handle.dispose();
      });
    }
  });

  group('focus order stays out of the fields', () {
    testWidgets('an order a field sets inside the page stays local', (
      tester,
    ) async {
      final fields = _textFields(tester, 3);
      await _pump(
        tester,
        _page(
          fields: [
            fields[0],
            FocusTraversalOrder(
              order: const NumericFocusOrder(5),
              child: fields[1],
            ),
            fields[2],
          ],
        ),
      );

      final order = <String>[];
      for (var i = 0; i < 5; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, ['back', 'Field 0', 'Field 1', 'Field 2', 'submit']);
    });

    testWidgets('a group with its own policy orders only its own fields', (
      tester,
    ) async {
      final fields = _textFields(tester, 3);
      await _pump(
        tester,
        _page(
          fields: [
            fields[0],
            FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: Column(
                children: [
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(2),
                    child: fields[1],
                  ),
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(1),
                    child: fields[2],
                  ),
                ],
              ),
            ),
          ],
        ),
      );

      final order = <String>[];
      for (var i = 0; i < 5; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, ['back', 'Field 0', 'Field 2', 'Field 1', 'submit']);
    });
  });

  group('when the button is disabled while it has focus', () {
    Future<void> focusSubmit(
      WidgetTester tester,
      List<AppTextField> fields,
    ) async {
      await _pump(tester, _page(fields: fields));
      for (var i = 0; i < 4; i++) {
        await _tab(tester);
      }
      expect(_focused(), 'submit');
    }

    testWidgets('a keyboard user goes to the back button, not to a field', (
      tester,
    ) async {
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final fields = _textFields(tester, 2);
      await focusSubmit(tester, fields);

      await _pump(tester, _page(fields: fields, disabled: true));

      expect(_focused(), 'back');
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('otherwise nothing is focused and the keyboard stays shut', (
      tester,
    ) async {
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final fields = _textFields(tester, 2);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await focusSubmit(tester, fields);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;

      await _pump(tester, _page(fields: fields, disabled: true));

      expect(_focused(), anyOf('none', 'other'));
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('a button that is disabled because it is submitting keeps '
        'its focus', (tester) async {
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final fields = _textFields(tester, 2);
      await focusSubmit(tester, fields);

      await _pump(
        tester,
        _page(fields: fields, disabled: true, submitting: true),
        settle: false,
      );

      expect(_focused(), 'submit');
    });

    testWidgets('a button that was already disabled hands nothing over', (
      tester,
    ) async {
      final fields = _textFields(tester, 2);
      await _pump(tester, _page(fields: fields, disabled: true));
      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      expect(_focused(), 'Field 1');

      await _pump(tester, _page(fields: fields, disabled: true));

      expect(_focused(), 'Field 1');
    });

    testWidgets('a form needs a field', (tester) async {
      await _pump(tester, _page(fields: const []));

      expect(tester.takeException(), isAssertionError);
    });
  });

  group('SnackBars', () {
    for (final keyboard in [0.0, 250.0]) {
      testWidgets('a SnackBar sits above the button, keyboard $keyboard', (
        tester,
      ) async {
        await _pump(
          tester,
          _page(fields: _textFields(tester, 2)),
          keyboard: keyboard,
        );
        ScaffoldMessenger.of(tester.element(find.byType(AppFormPage)))
            .showSnackBar(const SnackBar(content: Text('Saved')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        final snack = tester.getRect(find.byType(SnackBar));
        expect(snack.bottom, lessThanOrEqualTo(tester.getRect(_submit).top));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('semantics', () {
    testWidgets('a heading, a form of fields and a button, in that order', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _page(fields: _textFields(tester, 2)));

      final labels = [
        for (final node in semanticsNodes(tester))
          if (node.label.isNotEmpty) node.label,
      ];
      final ours = labels
          .where(
            (label) => const {
              _title,
              'Back',
              'Field 0',
              'Field 1',
              'Save',
            }.contains(label),
          )
          .toList();
      expect(ours.sublist(2), ['Field 0', 'Field 1', 'Save']);
      expect(ours.take(2), unorderedEquals([_title, 'Back']));
      final form = tester.getSemantics(_fields);
      expect(form.getSemanticsData().role, SemanticsRole.form);
      final texts = <String>[];
      void collect(SemanticsNode node) {
        if (node.label.isNotEmpty) texts.add(node.label);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(form);
      expect(texts, [
        'Field 0',
        'Field 1',
      ], reason: 'the form group holds the fields and nothing else');
      expect(
        tester
            .getSemantics(_heading)
            .getSemanticsData()
            .flagsCollection
            .isHeader,
        isTrue,
      );
      handle.dispose();
    });
  });

  group('without a back button', () {
    testWidgets('rejects a back button with only half of its data', (
      tester,
    ) async {
      expect(
        () => AppFormPage(
          title: _title,
          onBack: () {},
          fields: const [SizedBox()],
          submitLabel: 'Save',
          onSubmit: null,
        ),
        throwsAssertionError,
      );
      expect(
        () => AppFormPage(
          title: _title,
          backLabel: 'Back',
          fields: const [SizedBox()],
          submitLabel: 'Save',
          onSubmit: null,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('draws no back button and keeps no room for one', (
      tester,
    ) async {
      await _pump(tester, _page(fields: _textFields(tester, 1)));
      final withBack = tester.getTopLeft(_heading).dx;

      await _pump(
        tester,
        _page(fields: _textFields(tester, 1), hasBack: false),
      );

      expect(_back, findsNothing);
      expect(find.byType(AppTopBar), findsOneWidget);
      expect(
        tester.getTopLeft(_heading).dx,
        AppSpacing.md,
        reason: 'the title starts at the side padding of the page',
      );
      expect(tester.getTopLeft(_heading).dx, lessThan(withBack));
    });

    testWidgets('Tab starts at the first field and ends at the button', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 3), hasBack: false),
      );

      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, ['Field 0', 'Field 1', 'Field 2', 'submit']);
    });

    testWidgets('a button that becomes disabled hands focus to the first '
        'field only to a keyboard user, and to nothing otherwise', (
      tester,
    ) async {
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final fields = _textFields(tester, 2);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await _pump(tester, _page(fields: fields, hasBack: false));
      for (var i = 0; i < 3; i++) {
        await _tab(tester);
      }
      expect(_focused(), 'submit');

      await _pump(
        tester,
        _page(fields: fields, hasBack: false, disabled: true),
      );

      expect(_focused(), 'Field 0');

      await _pump(tester, _page(fields: fields, hasBack: false));
      for (var i = 0; i < 2; i++) {
        await _tab(tester);
      }
      expect(_focused(), 'submit');
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;

      await _pump(
        tester,
        _page(fields: fields, hasBack: false, disabled: true),
      );

      expect(_focused(), anyOf('none', 'other'));
      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  group('secondary actions', () {
    testWidgets('reject an empty label', (tester) async {
      expect(
        () => FormSecondaryAction(id: 'a', label: '', onPressed: () {}),
        throwsAssertionError,
      );
      expect(
        () => FormSecondaryAction(
          id: 'a',
          label: 'A',
          onPressed: () {},
          semanticLabel: '',
        ),
        throwsAssertionError,
      );
    });

    testWidgets('draw nothing when there are none', (tester) async {
      await _pump(tester, _page(fields: _textFields(tester, 1)));

      expect(_secondary, findsNothing);
    });

    testWidgets('sit under the card, in the order given, outside the fields', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          secondaryActions: [_action('forgot'), _action('again')],
        ),
        size: const Size(360, 640),
      );

      final forgot = _secondaryAction('forgot');
      final again = _secondaryAction('again');
      expect(
        tester.getTopLeft(forgot).dy - tester.getRect(_card).bottom,
        AppSpacing.md,
        reason: 'one step under the card',
      );
      expect(
        tester.getTopLeft(again).dy,
        greaterThanOrEqualTo(tester.getRect(forgot).bottom),
      );
      expect(tester.getSize(forgot).width, 360 - 2 * AppSpacing.md);
      expect(
        tester.getSize(forgot).height,
        greaterThanOrEqualTo(AppSizes.minTarget),
      );
      expect(find.descendant(of: _fields, matching: forgot), findsNothing);
      expect(find.descendant(of: _card, matching: forgot), findsNothing);
      expect(
        tester.getRect(_submit).top,
        greaterThan(tester.getRect(again).bottom),
        reason: 'above the pinned button',
      );
      expect(tester.widget<AppButton>(forgot).variant, AppButtonVariant.ghost);
      expect(find.text('Action forgot'), findsOneWidget);
    });

    testWidgets('scroll with the form instead of staying pinned', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 10),
          secondaryActions: [_action('forgot')],
        ),
        textScale: 2,
      );
      final action = _secondaryAction('forgot');
      expect(tester.getRect(action).top, greaterThan(568));
      expect(
        find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: action,
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(action);
      await tester.pumpAndSettle();

      expect(tester.getRect(action).bottom, lessThanOrEqualTo(568));
      expect(
        tester.getRect(action).bottom,
        lessThanOrEqualTo(tester.getRect(_submit).top),
        reason: 'scrolled into the room above the pinned button',
      );
    });

    testWidgets('call the app, and a null onPressed disables one', (
      tester,
    ) async {
      var forgot = 0;
      var again = 0;
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          secondaryActions: [
            _action('forgot', onPressed: () => forgot++),
            _action('again', onPressed: () => again++, disabled: true),
          ],
        ),
      );

      await tester.tap(_secondaryAction('forgot'));
      await tester.tap(_secondaryAction('again'));

      expect((forgot, again), (1, 0));
      expect(
        tester.widget<AppButton>(_secondaryAction('again')).onPressed,
        isNull,
      );
    });

    testWidgets('are read after the fields and named by their label or their '
        'spoken label', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 2),
          secondaryActions: [
            _action('forgot'),
            _action('again', semanticLabel: 'Send the code again'),
          ],
        ),
      );

      Finder button(String id) => find.descendant(
        of: _secondaryAction(id),
        matching: find.byType(TextButton),
      );
      expect(tester.getSemantics(button('forgot')).label, 'Action forgot');
      expect(tester.getSemantics(button('again')).label, 'Send the code again');
      final form = tester.getSemantics(_fields);
      final inForm = <String>[];
      void collect(SemanticsNode node) {
        if (node.label.isNotEmpty) inForm.add(node.label);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(form);
      expect(inForm, ['Field 0', 'Field 1'], reason: 'not in the form group');
      handle.dispose();
    });

    testWidgets('are in the focus order after the fields and before the '
        'button, also when scrolled out of sight', (tester) async {
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 10),
          secondaryActions: [
            _action('forgot'),
            _action('skipped', disabled: true),
            _action('again'),
          ],
        ),
        textScale: 2,
      );

      final order = <String>[];
      for (var i = 0; i < 14; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, [
        'back',
        for (var i = 0; i < 10; i++) 'Field $i',
        'Action forgot',
        'Action again',
        'submit',
      ]);

      await _tab(tester, shift: true);
      expect(_focused(), 'Action again');
    });

    testWidgets('keep the order when the page has no back button', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 2),
          hasBack: false,
          secondaryActions: [_action('forgot')],
        ),
      );

      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, ['Field 0', 'Field 1', 'Action forgot', 'submit']);
    });

    testWidgets('are not moved by an order a field sets inside the page', (
      tester,
    ) async {
      final fields = _textFields(tester, 2);
      await _pump(
        tester,
        _page(
          fields: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(9),
              child: fields[0],
            ),
            fields[1],
          ],
          secondaryActions: [_action('forgot')],
        ),
      );

      final order = <String>[];
      for (var i = 0; i < 5; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, ['back', 'Field 0', 'Field 1', 'Action forgot', 'submit']);
    });
  });

  group('submit variant', () {
    testWidgets('defaults to primary and draws danger on request', (
      tester,
    ) async {
      await _pump(tester, _page(fields: _textFields(tester, 1)));
      expect(
        tester.widget<AppButton>(_submit).variant,
        AppButtonVariant.primary,
      );

      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          submitVariant: AppFormSubmitVariant.danger,
        ),
      );

      expect(
        tester.widget<AppButton>(_submit).variant,
        AppButtonVariant.danger,
      );
    });

    testWidgets('danger still waits while submitting and is disabled when '
        'onSubmit is null', (tester) async {
      var submitted = 0;
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          submitVariant: AppFormSubmitVariant.danger,
          submitting: true,
          onSubmit: () => submitted++,
        ),
        settle: false,
      );
      await tester.tap(_submit, warnIfMissed: false);
      expect(tester.widget<AppButton>(_submit).loading, isTrue);
      expect(submitted, 0);

      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          submitVariant: AppFormSubmitVariant.danger,
          disabled: true,
        ),
      );

      expect(tester.widget<AppButton>(_submit).onPressed, isNull);
    });
  });

  group('intro', () {
    final intro = find.byKey(const Key('formPage.intro'));

    testWidgets('rejects an empty intro', (tester) async {
      expect(
        () => AppFormPage(
          title: _title,
          intro: '',
          fields: const [Text('One')],
          submitLabel: 'Save',
          onSubmit: () {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets('draws nothing without one', (tester) async {
      await _pump(tester, _page(fields: _textFields(tester, 1)));

      expect(intro, findsNothing);
    });

    testWidgets('is the first item of the card, above the fields', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 2), intro: 'Say who you are'),
      );

      expect(find.descendant(of: _card, matching: intro), findsOneWidget);
      expect(find.descendant(of: _fields, matching: intro), findsNothing);
      expect(
        tester.getRect(intro).top,
        tester.getRect(_card).top + AppSpacing.md,
        reason: 'first in the card, under its padding',
      );
      expect(
        tester.getTopLeft(_fields).dy - tester.getRect(intro).bottom,
        AppSpacing.md,
        reason: 'one step above the fields',
      );
      expect(tester.widget<Text>(intro).data, 'Say who you are');
      final context = tester.element(intro);
      final style = tester.widget<Text>(intro).style!;
      expect(style.color, Theme.of(context).colorScheme.onSurfaceVariant);
      expect(style.fontSize, Theme.of(context).textTheme.bodyMedium!.fontSize);
    });

    testWidgets('scrolls with the card', (tester) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 10), intro: 'Say who you are'),
        textScale: 2,
      );
      final before = tester.getTopLeft(intro).dy;
      expect(
        find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: intro,
        ),
        findsOneWidget,
      );

      // Not the middle of the scroll view, which can be off screen when a
      // tall bar scrolls with the fields.
      await tester.drag(intro, const Offset(0, -120));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(intro).dy, lessThan(before));
    });

    testWidgets('is read inside the form group, before the first field', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _page(fields: _textFields(tester, 2), intro: 'Say who you are'),
      );

      final form = tester.getSemantics(find.byKey(const Key('formPage.card')));
      final texts = <String>[];
      void collect(SemanticsNode node) {
        if (node.label.isNotEmpty) texts.add(node.label);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(form);

      expect(texts, ['Say who you are', 'Field 0', 'Field 1']);
      handle.dispose();
    });

    testWidgets('takes no focus: the order stays back, fields, submit', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 2), intro: 'Say who you are'),
      );

      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, ['back', 'Field 0', 'Field 1', 'submit']);
    });

    testWidgets('showing or hiding it keeps the fields and their text', (
      tester,
    ) async {
      final fields = _textFields(tester, 2);
      await _pump(tester, _page(fields: fields));
      await tester.enterText(find.byType(TextField).first, 'Casa Luna');
      expect(_focused(), 'Field 0');

      await _pump(tester, _page(fields: fields, intro: 'Say who you are'));

      expect(_focused(), 'Field 0');
      expect(find.text('Casa Luna'), findsOneWidget);
    });
  });

  group('secondary variant', () {
    testWidgets('is ghost unless the action says otherwise', (tester) async {
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          secondaryActions: [
            _action('plain'),
            _action('outlined', variant: FormSecondaryVariant.secondary),
          ],
        ),
        size: const Size(360, 700),
      );

      AppButtonVariant variantOf(String id) =>
          tester.widget<AppButton>(_secondaryAction(id)).variant;
      expect(FormSecondaryVariant.values, [
        FormSecondaryVariant.ghost,
        FormSecondaryVariant.secondary,
      ]);
      expect(variantOf('plain'), AppButtonVariant.ghost);
      expect(variantOf('outlined'), AppButtonVariant.secondary);
    });

    testWidgets('a secondary action is as wide as a ghost one and still '
        'a target', (tester) async {
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          secondaryActions: [
            _action('ghost'),
            _action('outlined', variant: FormSecondaryVariant.secondary),
          ],
        ),
        size: const Size(360, 700),
      );

      final outlined = tester.getSize(_secondaryAction('outlined'));
      expect(outlined.width, 360 - 2 * AppSpacing.md);
      expect(outlined.height, greaterThanOrEqualTo(AppSizes.minTarget));
      expect(outlined.width, tester.getSize(_secondaryAction('ghost')).width);
    });

    testWidgets('calls the app and is disabled with a null onPressed', (
      tester,
    ) async {
      var again = 0;
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          secondaryActions: [
            _action(
              'again',
              onPressed: () => again++,
              variant: FormSecondaryVariant.secondary,
            ),
            _action(
              'off',
              disabled: true,
              variant: FormSecondaryVariant.secondary,
            ),
          ],
        ),
      );

      await tester.tap(_secondaryAction('again'));

      expect(again, 1);
      expect(
        tester.widget<AppButton>(_secondaryAction('off')).onPressed,
        isNull,
      );
    });
  });

  group('a form that changes state', () {
    testWidgets('keeps the submit button, its focus and the typed text when '
        'the action moves to the secondary ones', (tester) async {
      final fields = _textFields(tester, 1);
      var requested = 0;
      var entered = 0;
      await _pump(
        tester,
        _page(
          fields: fields,
          submitLabel: 'Send code',
          onSubmit: () => requested++,
        ),
      );
      await tester.enterText(find.byType(TextField), '1234');
      await _tab(tester);
      expect(_focused(), 'submit');
      final submit = tester.element(_submit);

      await _pump(
        tester,
        _page(
          fields: fields,
          submitLabel: 'Enter code',
          onSubmit: () => entered++,
          secondaryActions: [
            _action(
              'again',
              variant: FormSecondaryVariant.secondary,
              onPressed: () => requested++,
            ),
          ],
        ),
      );

      expect(tester.element(_submit), same(submit));
      expect(_focused(), 'submit');
      expect(find.text('1234'), findsOneWidget);
      expect(find.text('Enter code'), findsOneWidget);
      expect(find.text('Send code'), findsNothing);
      expect(_submit, findsOneWidget, reason: 'one pinned submit');
      await tester.tap(_submit);
      await tester.tap(_secondaryAction('again'));
      expect((requested, entered), (1, 1));
      expect(
        tester.widget<AppButton>(_submit).variant,
        AppButtonVariant.primary,
      );
      expect(
        tester.widget<AppButton>(_secondaryAction('again')).variant,
        AppButtonVariant.secondary,
      );
    });

    testWidgets('puts the secondary action between the fields and the submit '
        'in the focus order', (tester) async {
      await _pump(
        tester,
        _page(
          fields: _textFields(tester, 1),
          submitLabel: 'Enter code',
          secondaryActions: [
            _action('again', variant: FormSecondaryVariant.secondary),
          ],
        ),
      );

      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        await _tab(tester);
        order.add(_focused());
      }

      expect(order, ['back', 'Field 0', 'Action again', 'submit']);
    });
  });

  group('the ground', () {
    testWidgets('paintsGround false leaves the Air to the host', (
      tester,
    ) async {
      await _pump(
        tester,
        _page(fields: _textFields(tester, 1), paintsGround: false),
      );

      expect(find.byType(AppAirBackground), findsNothing);
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        Colors.transparent,
      );
      expect(_submit, findsOneWidget);
    });

    testWidgets('a host that paints Air has exactly one', (tester) async {
      await _pump(
        tester,
        AppAirBackground(
          child: _page(fields: _textFields(tester, 1), paintsGround: false),
        ),
      );

      expect(find.byType(AppAirBackground), findsOneWidget);
    });
  });

  group('the form group', () {
    testWidgets('keeps its fields as nodes of their own', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _page(fields: const [Text('One'), Text('Two'), Text('Three')]),
      );

      final form = tester.getSemantics(_fields);
      final nodes = <SemanticsNode>[];
      void collect(SemanticsNode node) {
        if (node.label.isNotEmpty) nodes.add(node);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(form);
      expect([for (final node in nodes) node.label], ['One', 'Two', 'Three']);
      expect(form.getSemanticsData().role, SemanticsRole.form);
      expect(
        form.label,
        isEmpty,
        reason: 'the group does not merge its fields',
      );
      handle.dispose();
    });
  });
}
