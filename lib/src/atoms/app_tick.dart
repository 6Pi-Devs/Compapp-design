import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/spinner.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_state_layers.dart';
import 'package:material_ui/material_ui.dart';

/// A round tick that says whether something is done, such as an entry of the
/// shopping list that was bought.
///
/// It is a `AppSizes.minDrawn` (44) circle in a `AppSizes.minTarget` (48) hit
/// area. Unchecked it is a ring of `colorScheme.outline` on Clay; checked it is
/// filled with iris (`colorScheme.primary`) and shows the check glyph in
/// `colorScheme.onPrimary`, so the state never rests on colour alone. The
/// colours change over `AppMotion.liquidCool` (iris to clay and back), over
/// its reduced fade under reduce motion. A press scales it and springs it
/// back.
///
/// A tap, Enter or Space calls [onChanged] with the other value; a null
/// [onChanged] disables it (a sunken circle, the check glyph in ink-muted).
/// It is one checkbox node named by [semanticLabel].
///
/// While [busy] (the change is being saved) a spinner replaces the glyph, the
/// tick keeps its size and keyboard focus, and taps, Enter, Space and the
/// semantic tap are ignored. [busyLabel] is then the value of its node, in a
/// live region (Flutter has no busy flag). The spinner stands still under
/// reduce motion.
class AppTick extends StatelessWidget {
  const new({
    required this.checked,
    required this.onChanged,
    required this.semanticLabel,
    this.busy = false,
    this.busyLabel,
    super.key,
  }) : assert(semanticLabel != '', 'The tick needs a spoken label'),
       assert(
         !busy || (busyLabel != null && busyLabel != ''),
         'A busy tick needs a spoken label for its busy state',
       );

  final bool checked;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  /// The change is being saved: a spinner shows and activations are ignored.
  final bool busy;

  /// Announced as the value of the tick while [busy], for example "Saving".
  final String? busyLabel;

  static void _ignore() {}

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final onTap = !enabled
        ? null
        : busy
        ? _ignore
        : () => onChanged!(!checked);

    return MergeSemantics(
      child: Semantics(
        checked: checked,
        enabled: enabled,
        label: semanticLabel,
        value: busy ? busyLabel : null,
        liveRegion: busy,
        child: IgnorePointer(
          ignoring: busy,
          child: PressFeedback(
            enabled: enabled && !busy,
            child: SizedBox.square(
              dimension: AppSizes.minTarget,
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                // A busy tick stays focusable but is inert: no ink and no
                // click sound on Enter, Space or a switch-access activation.
                overlayColor: busy
                    ? const WidgetStatePropertyAll(Colors.transparent)
                    : null,
                splashFactory: busy ? NoSplash.splashFactory : null,
                enableFeedback: !busy,
                child: Center(
                  child: _Face(checked: checked, enabled: enabled, busy: busy),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The drawn circle: decorative, the tick carries the semantics and the taps.
class _Face extends StatelessWidget {
  const new({required this.checked, required this.enabled, required this.busy});

  final bool checked;
  final bool enabled;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduced = AccessibilityPreferences.reduceMotionOf(context);
    final fillOff = enabled
        ? scheme.surfaceContainerLowest
        : scheme.surfaceContainerHigh;
    final fillOn = enabled ? scheme.primary : scheme.surfaceContainerHigh;
    final ringOff = enabled ? scheme.outline : scheme.outlineVariant;
    final glyph = enabled ? scheme.onPrimary : scheme.onSurfaceVariant;

    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: checked ? 1 : 0),
        duration: reduced
            ? AppMotion.liquidCoolReduced.duration
            : AppMotion.liquidCool,
        curve: AppMotion.liquidCoolCurve,
        builder: (context, t, _) {
          final fill = Color.lerp(fillOff, fillOn, t)!;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(
                color: Color.lerp(ringOff, fillOn, t)!,
                width: AppSizes.borderControl,
              ),
            ),
            child: SizedBox.square(
              dimension: AppSizes.minDrawn,
              child: Center(
                child: busy
                    ? Spinner(
                        size: AppSizes.glyphAction,
                        ring: AppSizes.spinnerLg,
                        color: checked && enabled
                            ? scheme.onPrimary
                            : scheme.onSurface,
                        trackColor: checked && enabled
                            ? scheme.onPrimary.withValues(
                                alpha: AppStateLayers.spinnerTrack,
                              )
                            : scheme.surfaceContainerHigh,
                      )
                    : t == 0
                    ? null
                    : Opacity(
                        opacity: t.clamp(0.0, 1.0),
                        child: AppIcon(
                          AppIcons.check,
                          size: AppSizes.glyphAction,
                          color: glyph,
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
