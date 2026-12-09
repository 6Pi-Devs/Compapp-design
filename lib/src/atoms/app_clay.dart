import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/clay_group_scope.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:material_ui/material_ui.dart';

/// The corner of an [AppClay], one per container step of `AppRadius`.
enum AppClayShape {
  /// A reading row or a field (`radius.row`, 26).
  row(AppRadius.row),

  /// A tile, a card or a group of rows (`radius.tile`, 32).
  tile(AppRadius.tile),

  /// A sheet or a dialog (`radius.sheet`, 36).
  sheet(AppRadius.sheet);

  new(this.radius);

  final double radius;
}

/// A Clay surface: the opaque material of anything people read or scan in a
/// list, such as a group of account details. White with a lilac hairline and
/// a soft violet shadow; [sunken] is the clay-sunken well, with neither. At
/// night it is night-raise. With high contrast the hairline is ink-muted, so
/// the boundary keeps 3:1 against the page.
///
/// It takes the size of its [child] and clips it to its corners. It is a
/// transparent `Material` too, so the ink of a button inside shows on it. It
/// adds no semantics; [child] keeps its own.
class AppClay extends StatelessWidget {
  const new({
    required this.child,
    this.shape = AppClayShape.tile,
    this.sunken = false,
    super.key,
  });

  /// What is read on the clay. Ink and ink-muted text keep 4.5:1 on both
  /// fills, light and dark.
  final Widget child;

  final AppClayShape shape;

  /// A well inside Clay: clay-sunken, no hairline, no shadow.
  final bool sunken;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(shape.radius);
    return DecoratedBox(
      decoration: ClayDecoration.of(
        context,
        borderRadius: borderRadius,
        sunken: sunken,
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        clipBehavior: Clip.antiAlias,
        child: ClayGroupScope(child: child),
      ),
    );
  }
}
