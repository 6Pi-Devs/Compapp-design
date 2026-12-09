import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/empty_illustration.dart';
import 'package:compapp_design/src/foundation/empty_illustration_painter.dart';
import 'package:compapp_design/src/foundation/empty_illustration_palette.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/models/app_empty_illustration.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// What a screen shows when it has nothing yet: a Glass panel with a small
/// isometric scene of what is missing, a title, a body and an optional
/// action, as on the Items · empty artboard.
///
/// The words are the app's: the state never blames anyone and says what the
/// screen is for or how to fill it ("Add what the home takes turns with, like
/// the washer or the oven, to use it with one tap"). Every string is a prop.
///
/// The panel is Glass with `radius.sheet` (36), the one glass surface of an
/// empty screen besides the nav bar, so it counts towards the screen's
/// `AppGlassGroup`. With reduce transparency or high contrast it is Clay.
/// A state that stands in for the content of a list or a card (an organism
/// with nothing to show) is not [floating]: it is Clay, as Glass never sits
/// inside a scrolling list.
///
/// The [illustration] is static: it is drawn once and costs nothing per
/// frame. It is `size.illustration-width` (300) wide and shrinks to fit a
/// narrower panel.
///
/// The action is the primary [AppButton] of the screen and shows only when
/// [actionLabel] is a non-empty string. A null [onAction] disables it.
///
/// For assistive technology the illustration is decorative and excluded,
/// unless the app names it with [illustrationLabel]; then it is an image
/// read first. The title and the body are one text node read together, and
/// the action is a button after it. The content is centered and wraps with
/// large text, so the panel grows instead of clipping: put it in a
/// scrollable screen, as large text can make it taller than the screen.
class AppEmptyState extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.illustration = AppEmptyIllustration.rooms,
    this.illustrationLabel,
    this.floating = true,
    super.key,
  });

  final String title;
  final String body;

  /// Text of the action. Null or empty leaves the action out.
  final String? actionLabel;

  /// Called by the action. Null disables it.
  final VoidCallback? onAction;

  /// The scene of what the screen is missing.
  final AppEmptyIllustration illustration;

  /// What the illustration shows, for assistive technology. Null or empty
  /// keeps it decorative, excluded from semantics.
  final String? illustrationLabel;

  /// Whether the panel floats over the page, Glass, or sits inside a list or
  /// a card, Clay.
  final bool floating;

  /// The panel's padding: 8 above the illustration, 20 on the sides and
  /// below, as on the artboard.
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(
    AppSpacing.md + AppSpacing.xs,
    AppSpacing.sm,
    AppSpacing.md + AppSpacing.xs,
    AppSpacing.md + AppSpacing.xs,
  );

  static final BorderRadius _radius = BorderRadius.circular(AppRadius.sheet);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final actionLabel = this.actionLabel;
    final illustrationLabel = this.illustrationLabel;

    final Widget drawing = ExcludeSemantics(
      child: FittedBox(
        key: const Key('emptyState.illustration'),
        fit: BoxFit.scaleDown,
        child: RepaintBoundary(
          child: CustomPaint(
            size: const Size(
              AppSizes.illustrationWidth,
              AppSizes.illustrationHeight,
            ),
            painter: EmptyIllustrationPainter(
              illustration: EmptyIllustration.of(illustration),
              palette: EmptyIllustrationPalette.of(scheme, context.appColors),
            ),
          ),
        ),
      ),
    );

    final content = Padding(
      padding: _padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (illustrationLabel != null && illustrationLabel.isNotEmpty)
            Semantics(image: true, label: illustrationLabel, child: drawing)
          else
            drawing,
          const SizedBox(height: AppSpacing.sm),
          MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  key: const Key('emptyState.title'),
                  textAlign: TextAlign.center,
                  style: AppTypography.title.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  body,
                  key: const Key('emptyState.body'),
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (actionLabel != null && actionLabel.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              key: const Key('emptyState.action'),
              label: actionLabel,
              onPressed: onAction,
              size: AppButtonSize.md,
            ),
          ],
        ],
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: floating
          ? GlassSurface(borderRadius: _radius, child: content)
          : DecoratedBox(
              decoration: ClayDecoration.of(context, borderRadius: _radius),
              child: content,
            ),
    );
  }
}
