import 'dart:math' as math;

import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_state_layers.dart';
import 'package:material_ui/material_ui.dart';

/// How a button looks and what it is for.
enum AppButtonVariant {
  /// The main action of a screen: an iris pill that glows in its own colour.
  primary,

  /// A secondary action: a clay pill with an ink border.
  secondary,

  /// A quiet action with no fill, such as "Mark all as read", in iris-deep.
  ghost,

  /// A destructive action only (deleting an account or data). Never for
  /// anything else: calm UI keeps red for destroying things.
  danger,

  /// A control that floats over the page, such as a round back button or a
  /// secondary action over Air: a Glass pill or circle with ink content. It
  /// counts towards the three glass surfaces of a screen, so never put it in
  /// a scrolling list.
  glass,
}

/// Drawn height of a labeled button. The hit area is always at least 48.
enum AppButtonSize {
  /// 44 tall.
  md,

  /// 52 tall.
  lg,
}

/// A button on top of Material's filled, outlined and text buttons, which
/// `CompappTheme` styles. It is a pill, or a circle for [AppButton.icon].
///
/// [size] defaults to the size of the variant on the board: [AppButtonSize.lg]
/// for primary, secondary, danger and glass, [AppButtonSize.md] for ghost. A
/// null [onPressed] disables the button.
///
/// A press scales the button to `AppMotion.pressScale` and springs it back
/// (an opacity dip with reduce motion), with the pressed fill.
///
/// While [loading] the button keeps its size, colors, element tree and
/// keyboard focus, and shows a spinner before the label (in place of the
/// icon of [AppButton.icon]). Pointer taps, Enter and Space while focused,
/// and the semantic tap action are all ignored. It is still a button named by
/// the label, with [loadingSemanticLabel] as its value in a live region
/// (Flutter has no busy flag). The spinner stands still when the system asks
/// to reduce motion.
///
/// [semanticLabel] replaces the label for assistive technology only.
/// [statesController] is Material's: holding `WidgetState.pressed` in it
/// renders the pressed fill without a gesture, which stories and goldens use.
/// [focusNode] is the caller's, for a parent that has to hand focus to the
/// button or read whether it has it. The caller creates and disposes it.
/// [expanded] makes the button a disclosure: it says whether what the button
/// opens is shown, on the button's own node. Null, the default, says nothing.
class AppButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size,
    this.icon,
    this.loading = false,
    this.semanticLabel,
    this.loadingSemanticLabel,
    this.statesController,
    this.focusNode,
    this.expanded,
    super.key,
  }) : round = false;

  /// A round button that shows only [icon], `size.float-button` (48) wide,
  /// such as a back or an add button. [semanticLabel] names it and is also
  /// its [label]; there is no [size].
  const new icon({
    required AppIcons this.icon,
    required String this.semanticLabel,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.loadingSemanticLabel,
    this.statesController,
    this.focusNode,
    this.expanded,
    super.key,
  }) : label = semanticLabel,
       size = null,
       round = true;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize? size;

  /// Optional icon before the label; the only content of [AppButton.icon].
  final AppIcons? icon;
  final bool loading;
  final String? semanticLabel;

  /// Announced as the value of the button while [loading], for example
  /// "Loading".
  final String? loadingSemanticLabel;
  final WidgetStatesController? statesController;
  final FocusNode? focusNode;
  final bool? expanded;

  /// Whether it is an [AppButton.icon].
  final bool round;

  static void _ignore() {}

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final resolvedSize =
        size ??
        (variant == AppButtonVariant.ghost
            ? AppButtonSize.md
            : AppButtonSize.lg);
    final large = round || resolvedSize == AppButtonSize.lg;
    final glyph = round
        ? AppSizes.glyphAction
        : large
        ? AppSizes.glyphLg
        : AppSizes.glyphMd;
    final solid =
        variant == AppButtonVariant.primary ||
        variant == AppButtonVariant.danger;
    final spinnerColor = switch (variant) {
      AppButtonVariant.primary => scheme.onPrimary,
      AppButtonVariant.danger => scheme.onError,
      AppButtonVariant.secondary || AppButtonVariant.glass => scheme.onSurface,
      AppButtonVariant.ghost => context.appColors.irisDeep,
    };

    final leading = loading
        ? _Spinner(
            size: glyph,
            ring: large ? AppSizes.spinnerLg : AppSizes.spinnerMd,
            color: spinnerColor,
            trackColor: solid
                ? spinnerColor.withValues(alpha: AppStateLayers.spinnerTrack)
                : scheme.surfaceContainerHigh,
          )
        : icon == null
        ? null
        : AppIcon(icon!, size: glyph);

    // The semantics live inside the button, so its node (and its focus)
    // stays the same in every state.
    final content = Semantics(
      label: semanticLabel,
      expanded: expanded,
      value: loading ? loadingSemanticLabel : null,
      liveRegion: loading,
      excludeSemantics: semanticLabel != null,
      child: round
          ? leading
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  leading,
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    );

    final style = _style(context, resolvedSize);
    final effectiveOnPressed = loading ? _ignore : onPressed;
    final button = switch (variant) {
      AppButtonVariant.primary ||
      AppButtonVariant.danger ||
      AppButtonVariant.glass => FilledButton(
        onPressed: effectiveOnPressed,
        style: style,
        statesController: statesController,
        focusNode: focusNode,
        child: content,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: style,
        statesController: statesController,
        focusNode: focusNode,
        child: content,
      ),
      AppButtonVariant.ghost => TextButton(
        onPressed: effectiveOnPressed,
        style: style,
        statesController: statesController,
        focusNode: focusNode,
        child: content,
      ),
    };

    final pressable = IgnorePointer(
      ignoring: loading,
      child: PressFeedback(
        enabled: onPressed != null && !loading,
        child: button,
      ),
    );
    // A round button stays a circle when its parent stretches it.
    return round
        ? Align(widthFactor: 1, heightFactor: 1, child: pressable)
        : pressable;
  }

  ButtonStyle _style(BuildContext context, AppButtonSize resolvedSize) {
    final scheme = Theme.of(context).colorScheme;
    final irisDeep = context.appColors.irisDeep;
    final height = resolvedSize == AppButtonSize.lg
        ? AppSizes.controlLg
        : AppSizes.controlMd;
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
    );

    return ButtonStyle(
      // Pressed is a fill (below), so the ink overlay and the ripple of
      // Material would only double it.
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      minimumSize: WidgetStatePropertyAll(
        round
            ? const Size.square(AppSizes.floatButton)
            : Size(AppSizes.minDrawn, height),
      ),
      padding: round ? const WidgetStatePropertyAll(EdgeInsets.zero) : null,
      shape: const WidgetStatePropertyAll(shape),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => _background(scheme, states),
      ),
      backgroundBuilder: switch (variant) {
        // Glass is a layer under the content, inside the shape, so the focus
        // ring of the button stays outside it and the text style of the
        // button reaches the label (the Material of Glass would reset it).
        AppButtonVariant.glass => (context, states, child) => Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: GlassSurface(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
                child: SizedBox.expand(),
              ),
            ),
            ?child,
          ],
        ),
        // The glow of an iris action, under a fill of the same colour, so
        // only the part outside the shape shows.
        AppButtonVariant.primary => (context, states, child) => DecoratedBox(
          decoration: ShapeDecoration(
            shape: shape,
            color: _background(scheme, states),
            shadows: states.contains(WidgetState.disabled)
                ? null
                : AppShadows.navActive,
          ),
          child: child,
        ),
        AppButtonVariant.secondary ||
        AppButtonVariant.ghost ||
        AppButtonVariant.danger => null,
      },
      side: variant == AppButtonVariant.secondary
          ? WidgetStateProperty.resolveWith(
              (states) => _secondarySide(scheme, states),
            )
          : null,
      foregroundColor: switch (variant) {
        AppButtonVariant.danger => WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.error
              : scheme.onError,
        ),
        AppButtonVariant.ghost => WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurfaceVariant
              : states.contains(WidgetState.pressed)
              ? scheme.onSurface
              : irisDeep,
        ),
        AppButtonVariant.glass => WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurfaceVariant
              : scheme.onSurface,
        ),
        AppButtonVariant.primary || AppButtonVariant.secondary => null,
      },
    );
  }

  /// The ink border of a secondary button: the ink focus ring of the theme
  /// outside the shape when focused, sunken when disabled.
  BorderSide _secondarySide(ColorScheme scheme, Set<WidgetState> states) {
    if (states.contains(WidgetState.focused)) {
      return BorderSide(
        color: scheme.onSurface,
        width: AppSizes.borderEmphasis,
        strokeAlign: BorderSide.strokeAlignOutside,
      );
    }
    return BorderSide(
      color: states.contains(WidgetState.disabled)
          ? scheme.surfaceContainerHigh
          : scheme.onSurface,
      width: AppSizes.borderControl,
    );
  }

  /// The fill of every state. Disabled wins over pressed, and pressed is the
  /// ink layer blended over the base fill.
  Color _background(ColorScheme scheme, Set<WidgetState> states) {
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    Color pressedOver(Color fill, double alpha) =>
        Color.alphaBlend(scheme.onSurface.withValues(alpha: alpha), fill);

    return switch (variant) {
      AppButtonVariant.primary =>
        disabled
            ? scheme.surfaceContainerHigh
            : pressed
            ? pressedOver(scheme.primary, AppStateLayers.pressedPrimary)
            : scheme.primary,
      AppButtonVariant.secondary =>
        pressed && !disabled
            ? pressedOver(
                scheme.surfaceContainerLowest,
                AppStateLayers.pressedSecondary,
              )
            : scheme.surfaceContainerLowest,
      AppButtonVariant.ghost =>
        pressed && !disabled ? scheme.primaryContainer : Colors.transparent,
      AppButtonVariant.danger =>
        disabled
            ? scheme.errorContainer
            : pressed
            ? pressedOver(scheme.error, AppStateLayers.pressedDanger)
            : scheme.error,
      // The glass is the fill: pressed lays the ink layer over it.
      AppButtonVariant.glass =>
        pressed && !disabled
            ? scheme.onSurface.withValues(
                alpha: AppStateLayers.pressedSecondary,
              )
            : Colors.transparent,
    };
  }
}

class _Spinner extends StatefulWidget {
  const new({
    required this.size,
    required this.ring,
    required this.color,
    required this.trackColor,
  });

  /// The box the spinner takes, like the icon it replaces.
  final double size;

  /// Diameter of the ring drawn in the middle of the box.
  final double ring;
  final Color color;
  final Color trackColor;

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.spin,
  );
  late final Animation<double> _turns = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.spinCurve,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AccessibilityPreferences.reduceMotionOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    (_turns as CurvedAnimation).dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RotationTransition(
        turns: _turns,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _SpinnerPainter(
            widget.ring,
            widget.color,
            widget.trackColor,
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const new(this.ring, this.color, this.trackColor);

  final double ring;
  final Color color;
  final Color trackColor;

  /// A quarter turn, starting at the top.
  static const double _sweep = math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppSizes.borderEmphasis;
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: ring,
      height: ring,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, 0, 2 * math.pi, false, paint..color = trackColor)
      ..drawArc(rect, -math.pi / 2, _sweep, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) =>
      oldDelegate.ring != ring ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
