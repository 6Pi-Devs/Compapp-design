import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/clay_group_scope.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The surface of a reading row: Clay with `radius.row` (26) and [padding]
/// around [child] when the row stands alone in a list, and nothing at all
/// inside a [ClayGroupScope], where the group already is the Clay and owns the
/// padding and the dividers.
///
/// A list of standalone rows spaces them by `AppSpacing.sm` and draws no
/// dividers.
class ClayRowSurface extends StatelessWidget {
  const new({required this.child, this.padding = inset, super.key});

  /// The padding of a row whose content already keeps 8 above and below it:
  /// 12 at the sides and 4 more on top and bottom, the 12 of the artboards.
  static const EdgeInsetsGeometry inset = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm + AppSpacing.xs,
    vertical: AppSpacing.xs,
  );

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (ClayGroupScope.of(context)) return child;
    return DecoratedBox(
      decoration: ClayDecoration.of(
        context,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.row)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
