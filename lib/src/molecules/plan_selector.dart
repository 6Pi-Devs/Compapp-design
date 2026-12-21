import 'package:compapp_design/src/atoms/app_badge.dart';
import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/text_scale.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/plan_option_view.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// A choice between two or three plans, mutually exclusive: one Clay card for
/// each of [options], side by side and of equal width and height. Each card
/// has the plan's title, its price in the display face, the period it covers
/// and, when the option has one, a badge.
///
/// The card of [selectedId] has an iris outline (`AppSizes.borderEmphasis`),
/// an iris-soft fill and a check in its top corner, so the choice is never
/// told by colour alone; the others are Clay with the hairline. A card is a
/// whole tap target at least `AppSizes.planOption` (96) tall, and a press
/// scales it and springs it back. Tapping the selected card does nothing:
/// [onSelected] is called with the id of another option only. A null
/// [onSelected] disables the selector: the unselected cards are sunken Clay
/// and take no tap and no focus, and the semantics say they are not enabled.
///
/// For assistive technology it is a radio group named by [semanticLabel]
/// with one button for each option, named "title, price period", selected or
/// not and in a mutually exclusive group; the badge is its hint. The
/// glyph, the badge and the visible texts add nothing of their own.
///
/// From text scale [stackTextScale] (1.5) the cards stack, one under the
/// other at the full width, because a price in the display face no longer
/// fits a column. A title or a period wraps at any scale, and the cards grow.
class PlanSelector extends StatelessWidget {
  const new({
    required this.options,
    required this.selectedId,
    required this.onSelected,
    required this.semanticLabel,
    super.key,
  }) : assert(
         options.length >= minOptions && options.length <= maxOptions,
         'A plan selector has two or three options',
       ),
       assert(semanticLabel != '', 'The group needs a spoken label');

  final List<PlanOptionView> options;

  /// The id of the selected option, or null when none is.
  final String? selectedId;

  /// Called with the id of the option the person taps. Null disables the
  /// selector.
  final ValueChanged<String>? onSelected;

  /// The name of the group for assistive technology.
  final String semanticLabel;

  static const int minOptions = 2;
  static const int maxOptions = 3;

  /// From this text scale up the cards stack instead of sitting side by side.
  static const double stackTextScale = TextScale.extraLarge;

  bool _stacks(BuildContext context) => TextScale.atLeast(
    context,
    stackTextScale,
    probe: AppTypography.planPrice.fontSize!,
  );

  @override
  Widget build(BuildContext context) {
    assert(
      options.map((option) => option.id).toSet().length == options.length,
      'The options need unique ids',
    );
    assert(
      selectedId == null || options.any((option) => option.id == selectedId),
      'The selected id is not one of the options',
    );
    final cards = [
      for (final option in options)
        _OptionCard(
          option: option,
          selected: option.id == selectedId,
          onSelected: onSelected,
        ),
    ];

    return Semantics(
      key: const Key('plan.selector'),
      container: true,
      role: SemanticsRole.radioGroup,
      label: semanticLabel,
      child: _stacks(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: cards,
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [for (final card in cards) Expanded(child: card)],
              ),
            ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const new({
    required this.option,
    required this.selected,
    required this.onSelected,
  });

  final PlanOptionView option;
  final bool selected;
  final ValueChanged<String>? onSelected;

  static const _radius = BorderRadius.all(Radius.circular(AppRadius.tile));

  static void _keep() {}

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onSelected = this.onSelected;
    final enabled = onSelected != null;
    final clay = ClayDecoration.of(
      context,
      borderRadius: _radius,
      sunken: !enabled && !selected,
    );
    final badge = option.badge;

    return PressFeedback(
      key: Key('plan.option.${option.id}'),
      enabled: enabled && !selected,
      child: DecoratedBox(
        decoration: selected
            ? clay.copyWith(
                color: scheme.primaryContainer,
                border: Border.all(
                  color: scheme.primary,
                  width: AppSizes.borderEmphasis,
                ),
              )
            : clay,
        child: TextButton(
          // Choosing the selected option does nothing, but it stays a
          // focusable, enabled button that says it is selected.
          onPressed: !enabled
              ? null
              : (selected ? _keep : () => onSelected(option.id)),
          style: ButtonStyle(
            minimumSize: const WidgetStatePropertyAll(
              Size(AppSizes.minTarget, AppSizes.planOption),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.all(AppSpacing.md),
            ),
            alignment: AlignmentDirectional.topStart,
            shape: const WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: _radius),
            ),
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            foregroundColor: WidgetStatePropertyAll(scheme.onSurface),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Semantics(
            label: '${option.title}, ${option.price} ${option.period}',
            hint: badge,
            selected: selected,
            inMutuallyExclusiveGroup: true,
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Expanded(
                      child: Text(
                        option.title,
                        style: AppTypography.caption.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox.square(
                      dimension: AppSizes.glyphAction,
                      child: selected
                          ? _Check(key: Key('plan.check.${option.id}'))
                          : null,
                    ),
                  ],
                ),
                Text(
                  option.price,
                  style: AppTypography.planPrice.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  option.period,
                  style: AppTypography.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppBadge.label(badge, tone: AppBadgeTone.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
      child: Center(
        child: AppIcon(
          AppIcons.check,
          size: AppSizes.glyphMd,
          color: scheme.onPrimary,
        ),
      ),
    );
  }
}
