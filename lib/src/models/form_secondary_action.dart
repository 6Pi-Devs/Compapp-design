import 'package:flutter/foundation.dart';

/// How a [FormSecondaryAction] looks under the card of `AppFormPage`.
enum FormSecondaryVariant {
  /// The quiet text button: the default.
  ghost,

  /// The outlined button, for an action that still matters while the pinned
  /// submit is another one, such as "Send again" beside "Enter code".
  secondary,
}

/// A quiet action under the card of `AppFormPage`, such as "Forgot password",
/// "Sign in instead" or "Send again".
///
/// [label] is its visible text. [id] makes its key, `formPage.secondary.<id>`.
/// A null [onPressed] disables it. [semanticLabel] replaces the label for
/// assistive technology only, when the visible text is not enough alone.
/// [variant] is [FormSecondaryVariant.ghost] unless the action needs more
/// weight than a link.
@immutable
class FormSecondaryAction {
  const new({
    required this.id,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.variant = FormSecondaryVariant.ghost,
  }) : assert(label != '', 'An action needs a label'),
       assert(semanticLabel != '', 'A spoken label is never empty');

  final String id;
  final String label;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final FormSecondaryVariant variant;
}
