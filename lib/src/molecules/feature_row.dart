import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// One line of a feature list: a round iris-soft tile with a glyph in ink
/// (`AppSizes.featureTile`, 40), then a bold [title] over a muted
/// [description].
///
/// It is not interactive and paints no surface, so it sits on Clay or on a
/// card the screen owns. It is one node that reads the title and the
/// description together; the glyph is decoration. It is at least as tall as
/// its tile, wraps its text and grows with large text.
class FeatureRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.description,
    super.key,
  }) : assert(title != '', 'A feature needs a title'),
       assert(description != '', 'A feature needs a description');

  final AppIcons icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          SizedBox.square(
            key: const Key('feature.row.tile'),
            dimension: AppSizes.featureTile,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: AppRadius.orb(AppSizes.featureTile),
              ),
              child: Center(
                child: AppIcon(
                  icon,
                  size: AppSizes.glyphNav,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTypography.label.copyWith(color: scheme.onSurface),
                ),
                Text(
                  description,
                  style: AppTypography.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
