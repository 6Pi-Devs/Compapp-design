import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// The heading over a group of entries of the shopping list, such as
/// "Bought" over the ticked ones: [title] in `font.title` (Unbounded 700,
/// 18/24), ink, on the page. It is a heading node and wraps at large text.
/// It shows no count.
class ShoppingGroupHeader extends StatelessWidget {
  const new({required this.title, super.key})
    : assert(title != '', 'The header needs a title');

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const Key('shopping.header'),
      header: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Text(
          title,
          style: AppTypography.title.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
