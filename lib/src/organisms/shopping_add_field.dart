import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/atoms/app_text_field.dart';
import 'package:compapp_design/src/foundation/text_scale.dart';
import 'package:compapp_design/src/models/shopping_submission.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// The inline form that adds an entry to the shopping list: a field for the
/// name, a field for the quantity, which can stay blank, and the button that
/// adds it.
///
/// It composes [AppTextField] and [AppButton] and paints no surface of its
/// own: the fields are Clay and the button is the primary pill, all on the
/// page, so nothing is stacked. Every string is a prop.
///
/// The button adds the entry once the name has something other than spaces,
/// by a tap or by the keyboard's done key on either field, and calls
/// [onSubmit] with a [ShoppingSubmission]: the name and the quantity without
/// the spaces around them, the quantity null when it is blank. The fields are
/// the organism's, so what is typed is read from them, never from a prop. Right
/// after calling [onSubmit] both fields are cleared and the name field takes
/// focus, ready for the next entry; the app answers by adding the entry to its
/// list. A caller that wants to start from a text, or to keep one, passes its
/// own [nameController] and [quantityController]: they are cleared the same way
/// and the caller disposes them.
///
/// While [submitting] the button waits ([loadingLabel] is its spoken value),
/// and the fields are read-only, so nothing changes or is added under a slow
/// request. A false [enabled], for a list that holds as many entries as it
/// can, disables the fields and the button; [helperText] then says why, in a
/// line under them.
///
/// The fields sit side by side, the name wider, and from text scale
/// [stackTextScale] the quantity goes under the name so neither is squeezed.
/// It is a plain column that takes its height from its content and needs a
/// bounded width, grows with large text instead of clipping and mirrors in
/// right-to-left. Leave `AppSizes.focusRing` of room around it: the focus ring
/// of a field is drawn outside it. For assistive technology it is a form.
class ShoppingAddField extends StatefulWidget {
  const new({
    required this.nameLabel,
    required this.quantityLabel,
    required this.addLabel,
    required this.onSubmit,
    this.nameHint,
    this.quantityHint,
    this.helperText,
    this.submitting = false,
    this.loadingLabel,
    this.enabled = true,
    this.nameController,
    this.quantityController,
    super.key,
  }) : assert(nameLabel != '', 'The name field needs a label'),
       assert(quantityLabel != '', 'The quantity field needs a label'),
       assert(addLabel != '', 'The button needs a label');

  /// Called with the name and the quantity, without the spaces around them.
  final ValueChanged<ShoppingSubmission> onSubmit;

  /// Visible label of the name field ("Add to the list").
  final String nameLabel;

  /// Placeholder of the name field ("Milk").
  final String? nameHint;

  /// Visible label of the quantity field ("Quantity").
  final String quantityLabel;

  /// Placeholder of the quantity field ("2 litres").
  final String? quantityHint;

  /// Visible label of the button ("Add").
  final String addLabel;

  /// A line under the fields, for why [enabled] is false. Null or empty
  /// leaves it out.
  final String? helperText;

  /// The request is under way: the button waits and the fields are read-only.
  final bool submitting;

  /// Spoken value of the button while it waits ("Adding").
  final String? loadingLabel;

  /// False disables the fields and the button.
  final bool enabled;

  /// The name field's text, owned by the caller. Null makes its own.
  final TextEditingController? nameController;

  /// The quantity field's text, owned by the caller. Null makes its own.
  final TextEditingController? quantityController;

  /// The text scale from which the quantity field goes under the name.
  static const double stackTextScale = TextScale.large;

  static const double _gap = AppSpacing.sm + AppSpacing.xs;

  static const int _nameFlex = 3;
  static const int _quantityFlex = 2;

  @override
  State<ShoppingAddField> createState() => _ShoppingAddFieldState();
}

class _ShoppingAddFieldState extends State<ShoppingAddField> {
  final FocusNode _nameFocus = FocusNode();
  TextEditingController? _ownName;
  TextEditingController? _ownQuantity;

  TextEditingController get _name => widget.nameController ?? _ownName!;
  TextEditingController get _quantity =>
      widget.quantityController ?? _ownQuantity!;

  @override
  void initState() {
    super.initState();
    _ownName = _owned(widget.nameController, null, '');
    _ownQuantity = _owned(widget.quantityController, null, '');
  }

  @override
  void didUpdateWidget(ShoppingAddField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ownName = _owned(
      widget.nameController,
      _ownName,
      (oldWidget.nameController ?? _ownName)!.text,
    );
    _ownQuantity = _owned(
      widget.quantityController,
      _ownQuantity,
      (oldWidget.quantityController ?? _ownQuantity)!.text,
    );
  }

  @override
  void dispose() {
    _ownName?.dispose();
    _ownQuantity?.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  /// The controller the state owns: none while the caller [given] one, else
  /// the [owned] one, made from [text] when it is new.
  static TextEditingController? _owned(
    TextEditingController? given,
    TextEditingController? owned,
    String text,
  ) {
    if (given != null) {
      owned?.dispose();
      return null;
    }
    return owned ?? TextEditingController(text: text);
  }

  /// Whether the name in the field has more than spaces and nothing stops the
  /// list from taking it.
  bool _canSubmit(String name) =>
      widget.enabled && !widget.submitting && name.trim().isNotEmpty;

  void _submit() {
    final name = _name.text.trim();
    if (!_canSubmit(name)) return;
    final quantity = _quantity.text.trim();
    widget.onSubmit(
      ShoppingSubmission(
        name: name,
        quantity: quantity.isEmpty ? null : quantity,
      ),
    );
    _name.clear();
    _quantity.clear();
    _nameFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final stacked = TextScale.atLeast(
      context,
      ShoppingAddField.stackTextScale,
      probe: AppTypography.label.fontSize!,
    );
    final helper = widget.helperText;

    final name = AppTextField(
      key: const Key('shopping.add.name'),
      label: widget.nameLabel,
      controller: _name,
      focusNode: _nameFocus,
      hint: widget.nameHint,
      enabled: widget.enabled,
      readOnly: widget.submitting,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
    );
    final quantity = AppTextField(
      key: const Key('shopping.add.quantity'),
      label: widget.quantityLabel,
      controller: _quantity,
      hint: widget.quantityHint,
      enabled: widget.enabled,
      readOnly: widget.submitting,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
    );

    return Semantics(
      key: const Key('shopping.add'),
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: ShoppingAddField._gap,
        children: [
          if (stacked) ...[
            name,
            quantity,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ShoppingAddField._gap,
              children: [
                Expanded(flex: ShoppingAddField._nameFlex, child: name),
                Expanded(flex: ShoppingAddField._quantityFlex, child: quantity),
              ],
            ),
          if (helper != null && helper.isNotEmpty)
            Semantics(
              container: true,
              child: Text(
                helper,
                key: const Key('shopping.add.helper'),
                style: AppTypography.caption.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _name,
              builder: (context, value, _) => AppButton(
                key: const Key('shopping.add.submit'),
                label: widget.addLabel,
                onPressed: _canSubmit(value.text) ? _submit : null,
                loading: widget.submitting,
                loadingSemanticLabel: widget.loadingLabel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
