import 'dart:ui' show Tristate;

import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/host.dart';
import '../helpers/word_breaks.dart';

ShoppingAddField _field({
  ValueChanged<ShoppingSubmission>? onSubmit,
  String nameLabel = 'Add to the list',
  String? nameHint = 'Milk',
  String quantityLabel = 'Quantity',
  String? quantityHint = '2 litres',
  String addLabel = 'Add',
  String? helperText,
  bool submitting = false,
  String? loadingLabel = 'Adding',
  bool enabled = true,
  TextEditingController? nameController,
  TextEditingController? quantityController,
}) => ShoppingAddField(
  onSubmit: onSubmit ?? (_) {},
  nameLabel: nameLabel,
  nameHint: nameHint,
  quantityLabel: quantityLabel,
  quantityHint: quantityHint,
  addLabel: addLabel,
  helperText: helperText,
  submitting: submitting,
  loadingLabel: loadingLabel,
  enabled: enabled,
  nameController: nameController,
  quantityController: quantityController,
);

Finder get _root => find.byKey(const Key('shopping.add'));
Finder get _name => find.byKey(const Key('shopping.add.name'));
Finder get _quantity => find.byKey(const Key('shopping.add.quantity'));
Finder get _submit => find.byKey(const Key('shopping.add.submit'));
Finder get _helper => find.byKey(const Key('shopping.add.helper'));
Finder get _nameInput =>
    find.descendant(of: _name, matching: find.byType(TextField));
Finder get _quantityInput =>
    find.descendant(of: _quantity, matching: find.byType(TextField));
Finder get _button =>
    find.descendant(of: _submit, matching: find.byType(FilledButton));

bool _canAdd(WidgetTester tester) =>
    tester.widget<AppButton>(_submit).onPressed != null;

/// A widget test on a surface tall enough for the whole field at the large
/// text sizes it grows to.
void _widgets(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    tester.view
      ..physicalSize = const Size(800, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Future<void> _type(WidgetTester tester, Finder input, String text) async {
  await tester.enterText(input, text);
  await tester.pump();
}

void main() {
  group('content', () {
    _widgets("draws the two fields and the button, with the app's words", (
      tester,
    ) async {
      await tester.pumpWidget(host(_field()));

      expect(find.text('Add to the list'), findsOneWidget);
      expect(find.text('Quantity'), findsOneWidget);
      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('2 litres'), findsOneWidget);
      expect(find.text('Add'), findsOneWidget);
      for (final key in [
        'shopping.add',
        'shopping.add.name',
        'shopping.add.quantity',
        'shopping.add.submit',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
    });

    _widgets('the fields sit side by side, the name wider, over the button', (
      tester,
    ) async {
      await tester.pumpWidget(host(_field()));

      expect(
        tester.getTopLeft(_name).dy,
        tester.getTopLeft(_quantity).dy,
        reason: 'same line',
      );
      expect(
        tester.getTopLeft(_name).dx,
        lessThan(tester.getTopLeft(_quantity).dx),
      );
      expect(
        tester.getSize(_name).width,
        greaterThan(tester.getSize(_quantity).width),
      );
      expect(
        tester.getTopLeft(_submit).dy,
        greaterThan(tester.getBottomLeft(_name).dy),
      );
    });

    _widgets('paints no surface of its own: the fields are the Clay', (
      tester,
    ) async {
      await tester.pumpWidget(host(_field()));

      expect(
        find.descendant(of: _root, matching: find.byType(AppGlass)),
        findsNothing,
      );
      expect(
        find.descendant(of: _root, matching: find.byType(BackdropFilter)),
        findsNothing,
      );
    });

    _widgets('has no hint or helper line unless the app passes one', (
      tester,
    ) async {
      await tester.pumpWidget(host(_field(nameHint: null, quantityHint: null)));

      expect(find.text('Milk'), findsNothing);
      expect(_helper, findsNothing);

      await tester.pumpWidget(host(_field(helperText: '')));
      expect(_helper, findsNothing);
    });

    _widgets('both fields hold one line, done on the keyboard', (tester) async {
      await tester.pumpWidget(host(_field()));

      for (final input in [_nameInput, _quantityInput]) {
        expect(
          tester.widget<TextField>(input).textInputAction,
          TextInputAction.done,
        );
      }
      expect(
        tester.widget<TextField>(_nameInput).textCapitalization,
        TextCapitalization.sentences,
      );
    });

    _widgets('a blank label or button is a mistake the debug build reports', (
      tester,
    ) async {
      for (final build in [
        () => _field(nameLabel: ''),
        () => _field(quantityLabel: ''),
        () => _field(addLabel: ''),
      ]) {
        expect(build, throwsAssertionError);
      }
    });
  });

  group('adding', () {
    _widgets('the button waits for a name with more than spaces', (
      tester,
    ) async {
      await tester.pumpWidget(host(_field()));
      expect(_canAdd(tester), isFalse);

      await _type(tester, _nameInput, '   ');
      expect(_canAdd(tester), isFalse, reason: 'spaces only');

      await _type(tester, _nameInput, '\t\n');
      expect(_canAdd(tester), isFalse, reason: 'whitespace only');

      await _type(tester, _nameInput, '  Milk ');
      expect(_canAdd(tester), isTrue);

      await _type(tester, _nameInput, '');
      expect(_canAdd(tester), isFalse);
    });

    _widgets('the quantity alone does not enable the button', (tester) async {
      await tester.pumpWidget(host(_field()));

      await _type(tester, _quantityInput, '2 litres');

      expect(_canAdd(tester), isFalse);
    });

    _widgets('the button adds the name and the quantity without the spaces '
        'around them', (tester) async {
      final submitted = <ShoppingSubmission>[];
      await tester.pumpWidget(host(_field(onSubmit: submitted.add)));

      await _type(tester, _nameInput, '  Milk  ');
      await _type(tester, _quantityInput, ' 2 litres ');
      await tester.tap(_submit);
      await tester.pump();

      expect(submitted, [
        const ShoppingSubmission(name: 'Milk', quantity: '2 litres'),
      ]);
    });

    _widgets('a blank quantity is null', (tester) async {
      final submitted = <ShoppingSubmission>[];
      await tester.pumpWidget(host(_field(onSubmit: submitted.add)));

      await _type(tester, _nameInput, 'Milk');
      await tester.tap(_submit);
      await _type(tester, _nameInput, 'Bread');
      await _type(tester, _quantityInput, '   ');
      await tester.tap(_submit);

      expect(submitted, [
        const ShoppingSubmission(name: 'Milk'),
        const ShoppingSubmission(name: 'Bread'),
      ]);
      expect(submitted.map((s) => s.quantity), [null, null]);
    });

    _widgets('the done key on the name field adds it too', (tester) async {
      final submitted = <ShoppingSubmission>[];
      await tester.pumpWidget(host(_field(onSubmit: submitted.add)));

      await tester.tap(_nameInput);
      await tester.enterText(_nameInput, 'Milk');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(submitted, [const ShoppingSubmission(name: 'Milk')]);
    });

    _widgets('the done key on the quantity field adds it too', (tester) async {
      final submitted = <ShoppingSubmission>[];
      await tester.pumpWidget(host(_field(onSubmit: submitted.add)));

      await _type(tester, _nameInput, 'Milk');
      await tester.tap(_quantityInput);
      await tester.enterText(_quantityInput, '2 litres');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(submitted, [
        const ShoppingSubmission(name: 'Milk', quantity: '2 litres'),
      ]);
    });

    _widgets('an empty name adds nothing, by the button or the done key', (
      tester,
    ) async {
      var submitted = 0;
      await tester.pumpWidget(host(_field(onSubmit: (_) => submitted++)));

      await tester.tap(_submit, warnIfMissed: false);
      await tester.tap(_nameInput);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _type(tester, _nameInput, '   ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.tap(_quantityInput);
      await tester.enterText(_quantityInput, '2 litres');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(submitted, 0);
      expect(
        tester.widget<TextField>(_quantityInput).controller!.text,
        '2 litres',
        reason: 'what was typed is kept when nothing is added',
      );
    });

    _widgets('adding clears both fields and leaves the name field ready for '
        'the next entry', (tester) async {
      await tester.pumpWidget(host(_field()));
      await _type(tester, _nameInput, 'Milk');
      await _type(tester, _quantityInput, '2 litres');

      await tester.tap(_submit);
      await tester.pump();

      expect(tester.widget<TextField>(_nameInput).controller!.text, '');
      expect(tester.widget<TextField>(_quantityInput).controller!.text, '');
      expect(_canAdd(tester), isFalse);
      expect(tester.widget<TextField>(_nameInput).focusNode!.hasFocus, isTrue);
    });

    _widgets('the done key clears the fields and keeps the name field '
        'focused', (tester) async {
      await tester.pumpWidget(host(_field()));
      await tester.tap(_nameInput);
      await tester.enterText(_nameInput, 'Milk');

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(tester.widget<TextField>(_nameInput).controller!.text, '');
      expect(tester.widget<TextField>(_nameInput).focusNode!.hasFocus, isTrue);
    });

    _widgets('can add one entry after another', (tester) async {
      final submitted = <String>[];
      await tester.pumpWidget(
        host(_field(onSubmit: (s) => submitted.add(s.name))),
      );

      for (final name in ['Milk', 'Bread', 'Eggs']) {
        await _type(tester, _nameInput, name);
        await tester.tap(_submit);
        await tester.pump();
      }

      expect(submitted, ['Milk', 'Bread', 'Eggs']);
    });
  });

  group("the caller's controllers", () {
    _widgets('start the fields from their text, and adding clears them', (
      tester,
    ) async {
      final name = TextEditingController(text: 'Milk');
      final quantity = TextEditingController(text: '2 litres');
      addTearDown(name.dispose);
      addTearDown(quantity.dispose);
      final submitted = <ShoppingSubmission>[];
      await tester.pumpWidget(
        host(
          _field(
            nameHint: null,
            nameController: name,
            quantityController: quantity,
            onSubmit: submitted.add,
          ),
        ),
      );

      expect(find.text('Milk'), findsOneWidget);
      expect(_canAdd(tester), isTrue);

      await tester.tap(_submit);
      await tester.pump();

      expect(submitted, [
        const ShoppingSubmission(name: 'Milk', quantity: '2 litres'),
      ]);
      expect(name.text, '');
      expect(quantity.text, '');
    });

    _widgets('the button follows a text the caller sets', (tester) async {
      final name = TextEditingController();
      addTearDown(name.dispose);
      await tester.pumpWidget(host(_field(nameController: name)));
      expect(_canAdd(tester), isFalse);

      name.text = 'Bread';
      await tester.pump();

      expect(_canAdd(tester), isTrue);
    });

    _widgets('handing over or taking back a controller keeps the text', (
      tester,
    ) async {
      await tester.pumpWidget(host(_field(nameHint: null)));
      await _type(tester, _nameInput, 'Milk');

      final given = TextEditingController();
      addTearDown(given.dispose);
      await tester.pumpWidget(
        host(_field(nameHint: null, nameController: given)),
      );
      expect(find.text('Milk'), findsNothing);
      given.text = 'Bread';
      await tester.pump();
      expect(_canAdd(tester), isTrue);

      await tester.pumpWidget(host(_field(nameHint: null)));
      expect(
        tester.widget<TextField>(_nameInput).controller!.text,
        'Bread',
        reason: 'the field it makes itself starts from what was shown',
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('submitting', () {
    _widgets('the button waits and the fields are read-only', (tester) async {
      await tester.pumpWidget(host(_field(submitting: true)));

      expect(tester.widget<AppButton>(_submit).loading, isTrue);
      expect(tester.widget<AppButton>(_submit).loadingSemanticLabel, 'Adding');
      expect(tester.widget<TextField>(_nameInput).readOnly, isTrue);
      expect(tester.widget<TextField>(_quantityInput).readOnly, isTrue);
      expect(tester.widget<TextField>(_nameInput).enabled, isTrue);
    });

    _widgets('ignores the button, the done key and typing', (tester) async {
      var submitted = 0;
      final name = TextEditingController(text: 'Milk');
      addTearDown(name.dispose);
      await tester.pumpWidget(
        host(
          _field(
            submitting: true,
            nameController: name,
            onSubmit: (_) => submitted++,
          ),
        ),
      );

      await tester.tap(_submit, warnIfMissed: false);
      await tester.tap(_nameInput);
      await tester.enterText(_nameInput, 'Bread');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(submitted, 0);
      expect(name.text, 'Milk', reason: 'nothing typed gets in');
    });

    _widgets('adds again once the request is over', (tester) async {
      final submitted = <ShoppingSubmission>[];
      final name = TextEditingController(text: 'Milk');
      addTearDown(name.dispose);
      await tester.pumpWidget(
        host(
          _field(
            submitting: true,
            nameController: name,
            onSubmit: submitted.add,
          ),
        ),
      );

      await tester.pumpWidget(
        host(_field(nameController: name, onSubmit: submitted.add)),
      );
      await tester.tap(_submit);

      expect(submitted, hasLength(1));
    });
  });

  group('disabled', () {
    _widgets('disables both fields and the button, and says why', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(_field(enabled: false, helperText: 'The list is full')),
      );

      expect(tester.widget<TextField>(_nameInput).enabled, isFalse);
      expect(tester.widget<TextField>(_quantityInput).enabled, isFalse);
      expect(_canAdd(tester), isFalse);
      expect(find.text('The list is full'), findsOneWidget);
    });

    _widgets('adds nothing even with a name in the field', (tester) async {
      var submitted = 0;
      final name = TextEditingController(text: 'Milk');
      addTearDown(name.dispose);
      await tester.pumpWidget(
        host(
          _field(
            enabled: false,
            nameController: name,
            onSubmit: (_) => submitted++,
          ),
        ),
      );

      await tester.tap(_submit, warnIfMissed: false);
      await tester.pump();

      expect(submitted, 0);
      expect(name.text, 'Milk');
    });

    _widgets('is ready again when it is enabled', (tester) async {
      final name = TextEditingController(text: 'Milk');
      addTearDown(name.dispose);
      await tester.pumpWidget(
        host(_field(enabled: false, nameController: name)),
      );
      expect(_canAdd(tester), isFalse);

      await tester.pumpWidget(host(_field(nameController: name)));

      expect(_canAdd(tester), isTrue);
    });
  });

  group('semantics', () {
    _widgets('is a form that reads the name, the quantity and the button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_field(nameHint: null, quantityHint: null)));

      expect(
        tester.getSemantics(_root).getSemanticsData().role,
        SemanticsRole.form,
      );
      expect(semanticsLabels(tester), ['Add to the list', 'Quantity', 'Add']);
      handle.dispose();
    });

    _widgets('the fields are text fields named by their label and their hint', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_field()));

      for (final (input, label) in [
        (_nameInput, 'Add to the list\nMilk'),
        (_quantityInput, 'Quantity\n2 litres'),
      ]) {
        final data = tester.getSemantics(input).getSemanticsData();
        expect(data.label, label);
        expect(data.flagsCollection.isTextField, isTrue);
      }
      handle.dispose();
    });

    _widgets('the button is disabled without a name and says it waits while '
        'submitting', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_field()));
      var data = tester.getSemantics(_button).getSemanticsData();
      expect(data.label, 'Add');
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);

      await _type(tester, _nameInput, 'Milk');
      data = tester.getSemantics(_button).getSemanticsData();
      expect(data.flagsCollection.isEnabled, Tristate.isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);

      await tester.pumpWidget(host(_field(submitting: true)));
      data = tester.getSemantics(_button).getSemanticsData();
      expect(data.label, 'Add');
      expect(data.value, 'Adding');
      expect(data.flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });

    _widgets('the semantic tap adds the entry', (tester) async {
      final handle = tester.ensureSemantics();
      final submitted = <ShoppingSubmission>[];
      final name = TextEditingController(text: 'Milk');
      addTearDown(name.dispose);
      await tester.pumpWidget(
        host(_field(nameController: name, onSubmit: submitted.add)),
      );

      tester.semantics.tap(find.semantics.byLabel('Add'));
      await tester.pump();

      expect(submitted, [const ShoppingSubmission(name: 'Milk')]);
      handle.dispose();
    });

    _widgets('disabled, the fields are disabled nodes and the helper line is '
        'read', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(_field(enabled: false, helperText: 'The list is full')),
      );

      for (final input in [_nameInput, _quantityInput]) {
        expect(
          tester
              .getSemantics(input)
              .getSemanticsData()
              .flagsCollection
              .isEnabled,
          Tristate.isFalse,
        );
      }
      expect(semanticsLabels(tester), contains('The list is full'));
      handle.dispose();
    });
  });

  group('large text and narrow columns', () {
    setUpAll(loadBundledFonts);

    ShoppingAddField longField({
      bool helper = false,
      bool submitting = false,
    }) => _field(
      nameLabel: 'Añadir a la lista de la compra',
      nameHint: 'Por ejemplo, leche entera',
      quantityLabel: 'Cantidad aproximada',
      quantityHint: 'Dos litros',
      addLabel: 'Añadir a la lista',
      helperText: helper
          ? 'La lista está llena: quita alguna entrada para añadir más'
          : null,
      submitting: submitting,
      loadingLabel: 'Añadiendo',
    );

    for (final width in [320.0, 360.0]) {
      for (final scale in [1.0, 1.3, 1.5, 2.0]) {
        for (final direction in TextDirection.values) {
          _widgets('width $width, ${scale}x, ${direction.name}: no overflow, '
              'nothing clipped, no word cut', (tester) async {
            await tester.pumpWidget(
              host(
                longField(helper: true),
                width: width,
                textScale: scale,
                direction: direction,
              ),
            );

            final reason = 'at $width, ${scale}x, ${direction.name}';
            expect(tester.takeException(), isNull, reason: reason);
            final box = tester.getRect(_root);
            expect(box.width, width, reason: reason);
            for (final finder in [_name, _quantity, _submit, _helper]) {
              final rect = tester.getRect(finder);
              expect(rect.left, greaterThanOrEqualTo(box.left), reason: reason);
              expect(rect.right, lessThanOrEqualTo(box.right), reason: reason);
              expect(
                rect.bottom,
                lessThanOrEqualTo(box.bottom),
                reason: reason,
              );
            }
            for (final text in [
              'Añadir a la lista de la compra',
              'Cantidad aproximada',
              'Añadir a la lista',
              'La lista está llena: quita alguna entrada para añadir más',
            ]) {
              expectNoMidWordBreaks(
                tester,
                find.text(text),
                bold: text == 'Añadir a la lista',
                reason: '$text $reason',
              );
            }
            expect(
              tester.getSize(_submit).height,
              greaterThanOrEqualTo(AppSizes.controlLg),
              reason: reason,
            );
          });
        }
      }
    }

    _widgets('the quantity goes under the name from text scale 1.3', (
      tester,
    ) async {
      await tester.pumpWidget(host(_field(), textScale: 1.29));
      expect(
        tester.getTopLeft(_quantity).dy,
        tester.getTopLeft(_name).dy,
        reason: 'still beside it just under 1.3',
      );

      await tester.pumpWidget(host(_field(), textScale: 1.3));
      expect(
        tester.getTopLeft(_quantity).dy,
        greaterThan(tester.getBottomLeft(_name).dy - 1),
      );
      expect(tester.getSize(_quantity).width, tester.getSize(_name).width);
      expect(tester.getSize(_name).width, hostWidth);
    });

    _widgets('the quantity is under the name just above 1.3', (tester) async {
      await tester.pumpWidget(host(_field(), textScale: 1.31));

      expect(
        tester.getTopLeft(_quantity).dy,
        greaterThan(tester.getBottomLeft(_name).dy - 1),
      );
    });

    _widgets('stacked, the fields keep their text and focus', (tester) async {
      await tester.pumpWidget(host(_field(nameHint: null)));
      await tester.tap(_nameInput);
      await tester.enterText(_nameInput, 'Milk');
      await tester.pump();

      await tester.pumpWidget(host(_field(nameHint: null), textScale: 2));

      expect(find.text('Milk'), findsOneWidget);
      expect(tester.widget<TextField>(_nameInput).focusNode!.hasFocus, isTrue);
    });

    _widgets('text is scaled, never clamped, and the field grows', (
      tester,
    ) async {
      await tester.pumpWidget(host(longField()));
      final base = tester.getSize(_root).height;
      final baseLabel = tester.getSize(find.text('Añadir a la lista')).height;

      await tester.pumpWidget(host(longField(), textScale: 2));

      expect(tester.getSize(_root).height, greaterThan(base));
      expect(
        tester.getSize(find.text('Añadir a la lista')).height,
        greaterThanOrEqualTo(baseLabel * 2 - 1),
      );
    });

    _widgets('submitting at large text keeps the whole form', (tester) async {
      await tester.pumpWidget(
        host(longField(submitting: true), textScale: 2, width: 320),
      );

      expect(tester.takeException(), isNull);
      expect(tester.widget<AppButton>(_submit).loading, isTrue);
      expect(
        tester.getRect(_submit).right,
        lessThanOrEqualTo(tester.getRect(_root).right),
      );
    });

    _widgets('mirrors in right-to-left: the name at the right, the button at '
        'the left', (tester) async {
      await tester.pumpWidget(host(_field(), direction: TextDirection.rtl));

      expect(
        tester.getTopRight(_name).dx,
        greaterThan(tester.getTopRight(_quantity).dx),
      );
      expect(
        tester.getTopLeft(_submit).dx - tester.getTopLeft(_root).dx,
        lessThan(tester.getTopRight(_root).dx - tester.getTopRight(_submit).dx),
        reason: 'the button hugs the end edge, the left',
      );

      await tester.pumpWidget(host(_field()));
      expect(
        tester.getTopLeft(_name).dx,
        lessThan(tester.getTopLeft(_quantity).dx),
      );
      expect(
        tester.getTopRight(_root).dx - tester.getTopRight(_submit).dx,
        lessThan(tester.getTopLeft(_submit).dx - tester.getTopLeft(_root).dx),
        reason: 'the button hugs the end edge, the right',
      );
    });
  });

  group('motion', () {
    _widgets('has none of its own while it is not waiting', (tester) async {
      await tester.pumpWidget(host(_field()));

      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    _widgets('the spinner stands still when motion is reduced', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: host(_field(submitting: true)),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}
