import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/atoms/app_progress_ring.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/knock_cooldown.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_state_layers.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// The "Who's home?" button: a round Glass button that asks the home who is
/// in, and while the home was asked a short time ago it waits and shows how
/// long.
///
/// It is Glass (`GlassSurface`), `AppSizes.presenceSwitch` (60) wide, to sit
/// beside the presence switch, so it counts towards the three glass surfaces of
/// a screen; with reduce transparency or high contrast it is Clay. Where it
/// does not float ([floating] false: in a card, in a list that scrolls) it is
/// Clay too, so it never adds a glass surface the screen has no room for.
/// Ready, it shows the knock glyph in ink, [label] names it, a press scales it
/// and springs it back (`PressFeedback`) and a tap calls [onKnock]. While
/// [cooldown] is set it is inert: a ring that shows the share of the wait that
/// is left over the time left, and a press does nothing. It is never told by
/// color alone, because the ring and the words replace the glyph, and it is
/// calm: no danger color, no blame, only how long to wait.
///
/// The design system keeps no clock and no dates: the app counts the wait and
/// passes it in as a [KnockCooldown] (strings and a share), and the button only
/// draws what it is given. It has no motion of its own but the press: the ring
/// follows the share the app passes.
///
/// For assistive technology it is ONE node in both states, which is never
/// replaced: a button, focusable, with a focus action, that says whether it has
/// focus. Ready, it is enabled, named by [label] and a tap calls [onKnock]. In
/// cooldown the same node is marked disabled, loses the tap action and is
/// named by [KnockCooldown.semanticLabel] ("Asked who's home. You can ask
/// again in 11 minutes"). The glyph, the ring, the time left and Material's own
/// node add nothing. A screen reader's cursor and keyboard focus are therefore
/// still on it when the wait starts, and the sentence is read in place. The
/// Material button is the same widget in both states too, inert in the wait,
/// with its own focus ring. It is a circle in both states and grows into a
/// pill with the time left at large text: nothing is clamped. It reads the same
/// in right-to-left: the ring is a clock face.
class KnockButton extends StatefulWidget {
  const new({
    required this.label,
    required this.onKnock,
    this.cooldown,
    this.floating = true,
    super.key,
  }) : assert(label != '', 'The button needs a label');

  final String label;
  final VoidCallback onKnock;

  /// The wait that is on, or null while the home can be asked.
  final KnockCooldown? cooldown;

  /// True (the default) floats it over Air on Glass, beside the presence
  /// switch. False draws it on Clay, for a button inside a card or a list
  /// that scrolls, where Glass never goes.
  final bool floating;

  @override
  State<KnockButton> createState() => _KnockButtonState();
}

class _KnockButtonState extends State<KnockButton> {
  final FocusNode _node = FocusNode(debugLabel: 'presence.knock');
  bool _focused = false;

  static void _inert() {}

  static const _radius = BorderRadius.all(Radius.circular(AppRadius.pill));

  static const _shape = RoundedRectangleBorder(borderRadius: _radius);

  @override
  void initState() {
    super.initState();
    _node.addListener(_follow);
  }

  void _follow() {
    if (_node.hasFocus != _focused) setState(() => _focused = _node.hasFocus);
  }

  @override
  void dispose() {
    _node
      ..removeListener(_follow)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final waiting = widget.cooldown;

    final content = waiting == null
        ? AppIcon(
            AppIcons.knock,
            size: AppSizes.glyphNav,
            color: scheme.onSurface,
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppProgressRing(
                semanticLabel: null,
                value: waiting.ringValue,
                size: AppSizes.knockRing,
              ),
              Text(
                waiting.remainingLabel,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );

    // The same chain of widgets in both states, so the button keeps its element
    // and its keyboard focus when the wait starts. In the wait its own node is
    // left out and one marked disabled and named by the sentence stands in.
    final button = FilledButton(
      key: const Key('presence.knock'),
      focusNode: _node,
      onPressed: waiting == null ? widget.onKnock : _inert,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size.square(AppSizes.presenceSwitch),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
        ),
        shape: const WidgetStatePropertyAll(_shape),
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStatePropertyAll(scheme.onSurface),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        mouseCursor: waiting == null
            ? null
            : const WidgetStatePropertyAll(SystemMouseCursors.basic),
        // Glass is a layer under the content, inside the shape, so the focus
        // ring of the button stays outside it. Pressed lays the ink layer
        // over it, which shows on its Clay fallback too. The wait does not
        // answer a press.
        backgroundBuilder: (context, states, child) => Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: widget.floating
                  ? const GlassSurface(
                      borderRadius: _radius,
                      child: SizedBox.expand(),
                    )
                  : DecoratedBox(
                      decoration: ClayDecoration.of(
                        context,
                        borderRadius: _radius,
                      ),
                    ),
            ),
            if (waiting == null && states.contains(WidgetState.pressed))
              Positioned.fill(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: _shape,
                    color: scheme.onSurface.withValues(
                      alpha: AppStateLayers.pressedSecondary,
                    ),
                  ),
                ),
              ),
            ?child,
          ],
        ),
      ),
      child: content,
    );

    // One node in both states, so it is never replaced and a screen reader
    // keeps its cursor when the wait starts. Material's own node is left out.
    return Semantics(
      container: true,
      button: true,
      enabled: waiting == null,
      label: waiting?.semanticLabel ?? widget.label,
      onTap: waiting == null ? widget.onKnock : null,
      onFocus: _node.requestFocus,
      focusable: true,
      focused: _focused,
      child: ExcludeSemantics(
        // A circle stays a circle when its parent stretches it.
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: PressFeedback(enabled: waiting == null, child: button),
        ),
      ),
    );
  }
}
