import 'package:compapp_design/src/models/app_icons.dart';
import 'package:flutter/foundation.dart';

/// A round button of `AppTopBar.tab` or `AppTopBar.pushed`, such as History
/// or Add.
///
/// [semanticLabel] names it, since it shows only [icon], and is its tooltip.
/// [id] makes its key, `topBar.action.<id>`. A null [onPressed] disables it.
/// [primary] draws it iris, for the one action of the screen that adds
/// something; otherwise it is Glass.
@immutable
class TopBarAction {
  const new({
    required this.id,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.primary = false,
  }) : assert(semanticLabel != '', 'An action needs a spoken label');

  final String id;
  final AppIcons icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool primary;
}
