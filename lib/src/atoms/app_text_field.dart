import 'dart:ui' show SemanticsValidationResult;

import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/focus_halo.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A labeled single-line text field on top of Material's `TextField`, which
/// `CompappTheme` styles through its input decoration theme: 52 tall,
/// `radius.row`, an outline boundary, a 2 px primary border and a
/// primary-soft ring when focused. It sits on Clay (`ClayDecoration`), sunken
/// when disabled.
///
/// The [label] sits above the field and names it for assistive technology
/// together with [hint]. [titleLabel] draws it in the Title style. [helperText]
/// is shown below the field until [errorText] replaces it. An error also turns
/// the border red and the focus ring danger-soft, marks the field as invalid,
/// becomes the hint of the field's own semantics (so a user who comes back to
/// the field hears it) and is announced once as a live region when it appears.
///
/// With [obscure] the text is hidden. When both [revealSemanticLabel] and
/// [concealSemanticLabel] are given, a toggle in the field shows or hides it,
/// named by the label of the action it will do.
///
/// [autocorrect] and [enableSuggestions] default to what the field needs: both
/// are off for hidden text, autocorrect is also off for email and url
/// keyboards (a keyboard that "fixes" `jon@` into `john@` turns a valid
/// address into another valid one). Pass a value to override the default.
/// Smart quotes and dashes are off for hidden, email and url fields, and stay
/// off while a password is revealed.
///
/// [prefixText] and [suffixText] are fixed texts inside the field, such as a
/// currency sign, at its start and its end in the reading direction. They show
/// whether or not the field has a value or focus, are no part of what
/// [controller] holds and are read with the label, so a word or a sign that
/// still makes sense there suits them. [inputFormatters] restrict what can be
/// typed or pasted; they do not touch a text set on the [controller].
///
/// [readOnly] refuses edits but, unlike [enabled], keeps focus and the enabled
/// look. The soft keyboard closes until the field is editable again, and
/// hidden [obscure] text cannot be selected.
class AppTextField extends StatefulWidget {
  const new({
    required this.label,
    required this.controller,
    this.hint,
    this.helperText,
    this.errorText,
    this.obscure = false,
    this.revealSemanticLabel,
    this.concealSemanticLabel,
    this.keyboardType,
    this.autocorrect,
    this.enableSuggestions,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.prefixText,
    this.suffixText,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.titleLabel = false,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool obscure;

  /// Names the toggle while the text is hidden, for example "Show password".
  final String? revealSemanticLabel;

  /// Names the toggle while the text is shown, for example "Hide password".
  final String? concealSemanticLabel;
  final TextInputType? keyboardType;

  /// Null means off for [obscure] text and for email and url keyboards, on
  /// otherwise.
  final bool? autocorrect;

  /// Null means off for [obscure] text, on otherwise.
  final bool? enableSuggestions;

  /// How the keyboard capitalizes what is typed, for example
  /// [TextCapitalization.words] for a name.
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefixText;
  final String? suffixText;

  /// False renders the disabled state and refuses focus and input.
  final bool enabled;

  /// True keeps the focus and the enabled look but refuses edits. The reveal
  /// toggle of an [obscure] field still works.
  final bool readOnly;
  final bool autofocus;

  /// Draws [label] in the Title style instead of the Label style: the
  /// question of a form that is one field, such as "What did you do?" over
  /// the task composer.
  final bool titleLabel;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  FocusNode? _ownFocusNode;
  bool _revealed = false;

  FocusNode get _focusNode => widget.focusNode ?? _ownFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) _ownFocusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode == widget.focusNode) return;
    (oldWidget.focusNode ?? _ownFocusNode!).removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _ownFocusNode ??= FocusNode();
    } else {
      _ownFocusNode?.dispose();
      _ownFocusNode = null;
    }
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final decorations = theme.inputDecorationTheme;
    final hasError = widget.errorText != null;
    final enabled = widget.enabled;

    final reveal = widget.revealSemanticLabel;
    final conceal = widget.concealSemanticLabel;
    final showToggle = widget.obscure && reveal != null && conceal != null;

    final keyboardType = widget.keyboardType;
    final isEmail = keyboardType == TextInputType.emailAddress;
    final isUrl = keyboardType == TextInputType.url;
    final plainTyping = widget.obscure || isEmail || isUrl;

    final prefix = widget.prefixText;
    final suffix = widget.suffixText;
    final inputStyle = text.bodyMedium!.copyWith(
      color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
    );
    final affixStyle = inputStyle.copyWith(color: scheme.onSurfaceVariant);

    final field = Semantics(
      // Material would give each affix a node of its own, so they are silent
      // in the decoration and named here.
      label: [widget.label, ?prefix, ?suffix].join('\n'),
      hint: widget.errorText,
      validationResult: hasError
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        enabled: enabled,
        autofocus: widget.autofocus,
        obscureText: widget.obscure && !_revealed,
        readOnly: widget.readOnly,
        enableSuggestions: widget.enableSuggestions ?? !widget.obscure,
        autocorrect: widget.autocorrect ?? !plainTyping,
        // Null lets TextField keep its own default for the smart options. It
        // would derive them from obscureText, which turns them back on while
        // a password is revealed.
        smartQuotesType: plainTyping ? SmartQuotesType.disabled : null,
        smartDashesType: plainTyping ? SmartDashesType.disabled : null,
        keyboardType: keyboardType,
        textCapitalization: widget.textCapitalization,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: inputStyle,
        decoration: InputDecoration(
          hintText: widget.hint,
          // Material hides the affixes of an empty field without focus unless
          // the label floats. The decoration has no label of its own.
          floatingLabelBehavior: prefix != null || suffix != null
              ? FloatingLabelBehavior.always
              : null,
          prefix: prefix == null
              ? null
              : _Affix(
                  prefix,
                  style: affixStyle,
                  gap: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                ),
          suffix: suffix == null
              ? null
              : _Affix(
                  suffix,
                  style: affixStyle,
                  gap: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
                ),
          enabledBorder: hasError ? decorations.errorBorder : null,
          focusedBorder: hasError ? decorations.focusedErrorBorder : null,
          suffixIcon: showToggle
              ? IconButton(
                  onPressed: enabled
                      ? () => setState(() => _revealed = !_revealed)
                      : null,
                  tooltip: _revealed ? conceal : reveal,
                  color: _revealed ? scheme.primary : scheme.onSurfaceVariant,
                  icon: const AppIcon(AppIcons.show),
                )
              : null,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: (widget.titleLabel ? text.titleLarge : text.labelLarge)!
                .copyWith(
                  color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FocusHalo(
          focused: enabled && _focusNode.hasFocus,
          color: hasError ? scheme.errorContainer : scheme.primaryContainer,
          radius: AppRadius.row,
          // Clay under the field (sunken when disabled): its fill and the
          // soft violet shadow. The field draws its own 3:1 boundary over it.
          child: DecoratedBox(
            decoration: ClayDecoration.of(
              context,
              borderRadius: const BorderRadius.all(
                Radius.circular(AppRadius.row),
              ),
              sunken: !enabled,
            ),
            child: field,
          ),
        ),
        if (hasError)
          _Message(widget.errorText!, color: scheme.error, liveRegion: true)
        else if (widget.helperText != null)
          _Message(widget.helperText!, color: scheme.onSurfaceVariant),
      ],
    );
  }
}

/// A fixed text inside the field, spaced from what is typed.
class _Affix extends StatelessWidget {
  const new(this.text, {required this.style, required this.gap});

  final String text;
  final TextStyle style;
  final EdgeInsetsDirectional gap;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: gap,
        child: Text(text, style: style),
      ),
    );
  }
}

/// The helper or error line under the field.
class _Message extends StatelessWidget {
  const new(this.message, {required this.color, this.liveRegion = false});

  final String message;
  final Color color;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: liveRegion,
      child: Padding(
        // The focus ring takes the first `size.focus-ring` below the field.
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: color),
        ),
      ),
    );
  }
}
