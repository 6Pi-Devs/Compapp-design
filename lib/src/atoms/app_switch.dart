import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/spring_motion.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A labeled on/off switch in the colours of the `SwitchThemeData` of
/// `CompappTheme`: the 52x32 pill track is iris (primary) when on and sunken
/// with an outline border when off.
///
/// The thumb slides on `AppMotion.toggleSpring`, with a small overshoot; with
/// reduce motion it fades from one end to the other over the spring's
/// reduced fade instead. A press scales the switch and springs it back.
///
/// The whole row, the track and the [label], toggles it, and is at least 48
/// tall. It takes keyboard focus, and Enter or Space toggles it. A null
/// [onChanged] disables it. The label names the switch for assistive
/// technology, which hears it with the on or off state in one node.
class AppSwitch extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onChanged != null;

    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: enabled,
        child: PressFeedback(
          enabled: enabled,
          child: InkWell(
            onTap: enabled ? () => onChanged!(!value) : null,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTarget),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Track(value: value, enabled: enabled),
                  const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                  Flexible(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: enabled
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The track and thumb: decorative, the row carries the semantics and the
/// taps.
class _Track extends StatefulWidget {
  const new({required this.value, required this.enabled});

  final bool value;
  final bool enabled;

  /// The Material 3 track the switch theme describes.
  static const Size size = Size(52, 32);

  /// The thumb, the same size on and off.
  static const double thumb = 24;

  @override
  State<_Track> createState() => _TrackState();
}

class _TrackState extends State<_Track> with SingleTickerProviderStateMixin {
  /// 0 off, 1 on. Unbounded, so the spring overshoots the end.
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: widget.value ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Track oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    unawaited(
      SpringMotion.animateTo(
        context,
        _position,
        widget.value ? 1 : 0,
        spring: AppMotion.toggleSpring,
      ),
    );
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SwitchTheme.of(context);
    final scheme = Theme.of(context).colorScheme;
    Color resolve(WidgetStateProperty<Color?>? property, {required bool on}) {
      final states = {
        if (on) WidgetState.selected,
        if (!widget.enabled) WidgetState.disabled,
      };
      return property?.resolve(states) ?? scheme.outline;
    }

    return ExcludeSemantics(
      child: CustomPaint(
        size: _Track.size,
        painter: _TrackPainter(
          position: _position,
          crossFade: AccessibilityPreferences.reduceMotionOf(context),
          trackOff: resolve(theme.trackColor, on: false),
          trackOn: resolve(theme.trackColor, on: true),
          outlineOff: resolve(theme.trackOutlineColor, on: false),
          outlineOn: resolve(theme.trackOutlineColor, on: true),
          thumbOff: resolve(theme.thumbColor, on: false),
          thumbOn: resolve(theme.thumbColor, on: true),
        ),
      ),
    );
  }
}

/// Paints the track, its outline and the thumb, in that order. Colours follow
/// the position, clamped, so the overshoot moves the thumb only.
class _TrackPainter extends CustomPainter {
  new({
    required this.position,
    required this.crossFade,
    required this.trackOff,
    required this.trackOn,
    required this.outlineOff,
    required this.outlineOn,
    required this.thumbOff,
    required this.thumbOn,
  }) : super(repaint: position);

  final Animation<double> position;

  /// Reduce motion: the thumb fades between the ends instead of sliding.
  final bool crossFade;
  final Color trackOff;
  final Color trackOn;
  final Color outlineOff;
  final Color outlineOn;
  final Color thumbOff;
  final Color thumbOn;

  @override
  void paint(Canvas canvas, Size size) {
    final t = position.value;
    final mix = t.clamp(0.0, 1.0);
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas
      ..drawRRect(track, Paint()..color = Color.lerp(trackOff, trackOn, mix)!)
      ..drawRRect(
        track.deflate(AppSizes.hairline / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.hairline
          ..color = Color.lerp(outlineOff, outlineOn, mix)!,
      );

    final inset = (size.height - _Track.thumb) / 2;
    final start = inset;
    final end = size.width - inset - _Track.thumb;
    void thumb(double left, Color color) {
      if (color.a == 0) return;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, inset, _Track.thumb, _Track.thumb),
          const Radius.circular(_Track.thumb / 2),
        ),
        Paint()..color = color,
      );
    }

    if (crossFade) {
      thumb(start, thumbOff.withValues(alpha: thumbOff.a * (1 - mix)));
      thumb(end, thumbOn.withValues(alpha: thumbOn.a * mix));
    } else {
      thumb(lerpDouble(start, end, t)!, Color.lerp(thumbOff, thumbOn, mix)!);
    }
  }

  @override
  bool shouldRepaint(_TrackPainter oldDelegate) =>
      position != oldDelegate.position ||
      crossFade != oldDelegate.crossFade ||
      trackOff != oldDelegate.trackOff ||
      trackOn != oldDelegate.trackOn ||
      outlineOff != oldDelegate.outlineOff ||
      outlineOn != oldDelegate.outlineOn ||
      thumbOff != oldDelegate.thumbOff ||
      thumbOn != oldDelegate.thumbOn;
}
