import 'package:flutter/foundation.dart';

/// A quiet action under the card of `AppFormPage`, such as "Forgot password",
/// "Sign in instead" or "Send again".
///
/// [label] is its visible text. [id] makes its key, `formPage.secondary.<id>`.
/// A null [onPressed] disables it. [semanticLabel] replaces the label for
/// assistive technology only, when the visible text is not enough alone.
@immutable
class FormSecondaryAction {
  const new({
    required this.id,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
  }) : assert(label != '', 'An action needs a label'),
       assert(semanticLabel != '', 'A spoken label is never empty');

  final String id;
  final String label;
  final VoidCallback? onPressed;
  final String? semanticLabel;
}
