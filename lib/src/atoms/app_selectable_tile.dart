import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/dashed_border.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A card the person ticks in a multi-choice picker, such as the rooms of a
/// new home: a [label] over an optional [caption], with a round check badge in
/// the top corner.
///
/// It has `radius.selectable-tile` (24) corners, is at least 88 tall and as
/// wide as it is given, so a screen lays tiles out in a grid. It grows with
/// large text: the label and the caption wrap, and the text keeps clear of the
/// badge. The text sits at the bottom.
///
/// Selected it has a solid 2 px iris border, an iris-soft fill and a filled
/// iris badge with the check glyph. Unselected it has a dashed outline on Clay
/// and an empty ring badge. The state never rests on colour alone: the glyph
/// and the solid or dashed border carry it too. A tap, Enter or Space calls
/// [onChanged] with the other value, and a press scales the tile.
///
/// A null [onChanged] disables it: sunken Clay with muted ink, keeping its
/// layout. It is one checkbox node named by [semanticLabel]; the visible text
/// and the badge add nothing to it.
class AppSelectableTile extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
    this.caption,
    super.key,
  }) : assert(semanticLabel != '', 'The tile needs a spoken label');

  final String label;
  final String? caption;
  final bool selected;

  /// Called with the other value on a tap. Null disables the tile.
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  static const double _minHeight = 88;
  static const double _padding = AppSpacing.sm + AppSpacing.xs;
  static const double _badgeInset = AppSpacing.sm;
  static const _radius = BorderRadius.all(
    Radius.circular(AppRadius.selectableTile),
  );

  /// The room the text leaves above itself so it never runs under the badge.
  static const double _badgeClearance =
      _badgeInset + AppSizes.selectableBadge - _padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onChanged != null;
    final fill = !enabled
        ? scheme.surfaceContainerHigh
        : selected
        ? scheme.primaryContainer
        : scheme.surfaceContainerLowest;
    final borderColor = !enabled
        ? scheme.outlineVariant
        : selected
        ? scheme.primary
        : scheme.outline;
    final ShapeBorder shape = selected
        ? RoundedRectangleBorder(
            borderRadius: _radius,
            side: BorderSide(
              color: borderColor,
              width: AppSizes.borderEmphasis,
            ),
          )
        : DashedBorder(
            borderRadius: _radius,
            side: BorderSide(color: borderColor, width: AppSizes.borderControl),
          );

    return MergeSemantics(
      child: Semantics(
        checked: selected,
        enabled: enabled,
        label: semanticLabel,
        child: PressFeedback(
          enabled: enabled,
          child: DecoratedBox(
            decoration: ShapeDecoration(color: fill, shape: shape),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: enabled ? () => onChanged!(!selected) : null,
                customBorder: const RoundedRectangleBorder(
                  borderRadius: _radius,
                ),
                child: ExcludeSemantics(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: _minHeight,
                      minWidth: AppSizes.minTarget,
                    ),
                    child: Stack(
                      children: [
                        _Text(label: label, caption: caption, enabled: enabled),
                        PositionedDirectional(
                          top: _badgeInset,
                          end: _badgeInset,
                          child: _Badge(selected: selected, enabled: enabled),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Text extends StatelessWidget {
  const new({
    required this.label,
    required this.caption,
    required this.enabled,
  });

  final String label;
  final String? caption;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final caption = this.caption;

    return Padding(
      padding: const EdgeInsets.all(AppSelectableTile._padding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSelectableTile._badgeClearance),
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
          if (caption != null)
            Text(
              caption,
              style: AppTypography.caption.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const new({required this.selected, required this.enabled});

  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filled = selected && enabled;
    final ring = !enabled ? scheme.outlineVariant : scheme.outline;

    return DecoratedBox(
      key: const Key('selectableTile.badge'),
      decoration: BoxDecoration(
        color: filled ? scheme.primary : null,
        shape: BoxShape.circle,
        border: filled
            ? null
            : Border.all(color: ring, width: AppSizes.borderControl),
      ),
      child: SizedBox.square(
        dimension: AppSizes.selectableBadge,
        child: selected
            ? Center(
                child: AppIcon(
                  AppIcons.check,
                  size: AppSizes.glyphMd,
                  color: enabled ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              )
            : null,
      ),
    );
  }
}
