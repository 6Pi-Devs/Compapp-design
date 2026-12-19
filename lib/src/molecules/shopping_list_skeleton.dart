import 'package:compapp_design/src/atoms/app_skeleton.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// What the shopping page shows while its list loads: the blocks of the add
/// field (the name and the quantity, and the button) over [rows] Clay rows
/// shaped like a `ShoppingRow`, each with a round tick and two lines of text.
///
/// It is made of [AppSkeleton] blocks, so it shimmers, and stands still under
/// reduce motion. It is one node for assistive technology, named by [label],
/// and a live region, so the loading is announced once: the blocks are
/// decorative. It takes its height from its content and needs a bounded
/// width.
class ShoppingListSkeleton extends StatelessWidget {
  const new({required this.label, this.rows = defaultRows, super.key})
    : assert(label != '', 'The skeleton needs a spoken label'),
      assert(rows >= 0, 'The number of rows cannot be negative');

  /// What a screen reader says for the whole skeleton ("Loading the list").
  final String label;

  /// How many entry rows it draws.
  final int rows;

  static const int defaultRows = 4;

  /// The widths of the lines of a row, as a share of the room they have: the
  /// name is longer than the caption under it.
  static const double _nameWidth = 0.55;
  static const double _captionWidth = 0.35;

  static const double _gap = AppSpacing.sm + AppSpacing.xs;
  static const double _lineHeight = AppSpacing.md;
  static const double _captionHeight = AppSpacing.sm + AppSpacing.xs;
  static const double _buttonWidth = AppSpacing.xxl * 2 + AppSpacing.md;
  static const int _nameFlex = 3;
  static const int _quantityFlex = 2;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const Key('shopping.skeleton'),
      container: true,
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            const _AddFieldBlocks(),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < rows; i++) const _RowBlocks(),
          ],
        ),
      ),
    );
  }
}

/// The two fields side by side and the button under them at the end.
class _AddFieldBlocks extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: ShoppingListSkeleton._gap,
      children: [
        Row(
          spacing: ShoppingListSkeleton._gap,
          children: [
            Expanded(
              flex: ShoppingListSkeleton._nameFlex,
              child: AppSkeleton(
                height: AppSizes.controlLg,
                shape: AppSkeletonShape.row,
              ),
            ),
            Expanded(
              flex: ShoppingListSkeleton._quantityFlex,
              child: AppSkeleton(
                height: AppSizes.controlLg,
                shape: AppSkeletonShape.row,
              ),
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppSkeleton(
            height: AppSizes.controlLg,
            width: ShoppingListSkeleton._buttonWidth,
          ),
        ),
      ],
    );
  }
}

/// One Clay row of the list: the tick, the name and the caption.
class _RowBlocks extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const ClayRowSurface(
      child: _MinHeight(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              AppSkeleton(height: AppSizes.minDrawn, width: AppSizes.minDrawn),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.sm,
                  children: [
                    FractionallySizedBox(
                      widthFactor: ShoppingListSkeleton._nameWidth,
                      child: AppSkeleton(
                        height: ShoppingListSkeleton._lineHeight,
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: ShoppingListSkeleton._captionWidth,
                      child: AppSkeleton(
                        height: ShoppingListSkeleton._captionHeight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [child] at least as tall as the content of a loaded row.
class _MinHeight extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.row),
    child: child,
  );
}
