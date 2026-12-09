import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A type of a tap-first picker ("What are you adding?" on the Items · empty
/// artboard): a Clay button with its [icon] on an iris-soft plate over its
/// [label]. One tap picks the type.
///
/// It is `size.type-tile` (92) tall at least, with `radius.type-tile` (28),
/// and as wide as it is given, so a screen lays tiles out in a grid. It grows
/// with large text: the label wraps, centred.
///
/// It is one button named by its [label]. It takes focus, Enter and Space
/// activate it, and a press scales it and springs it back. A null [onTap]
/// disables it: sunken Clay with a muted label, still read with its label.
class AppTypeTile extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final String label;
  final AppIcons icon;

  /// Called on a tap. Null disables the tile.
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(AppRadius.typeTile));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    final ink = enabled ? scheme.onSurface : scheme.onSurfaceVariant;

    return PressFeedback(
      enabled: enabled,
      child: DecoratedBox(
        decoration: ClayDecoration.of(
          context,
          borderRadius: _radius,
          sunken: !enabled,
        ),
        child: TextButton(
          onPressed: onTap,
          style: ButtonStyle(
            minimumSize: const WidgetStatePropertyAll(
              Size(AppSizes.minTarget, AppSizes.typeTile),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.all(AppSpacing.sm),
            ),
            shape: const WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: _radius),
            ),
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            foregroundColor: WidgetStatePropertyAll(ink),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              DecoratedBox(
                key: const Key('typeTile.glyph'),
                decoration: BoxDecoration(
                  color: enabled
                      ? scheme.primaryContainer
                      : scheme.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: AppSizes.typeTileGlyph,
                  child: Center(
                    child: AppIcon(
                      icon,
                      size: AppSizes.glyphNav,
                      color: enabled
                          ? context.appColors.irisDeep
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
