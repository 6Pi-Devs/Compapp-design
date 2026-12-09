import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/equal_pair.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A personal code on a holographic card: a foil ground with a sheen that
/// sweeps across it, a title, an optional hint, the code on a plate, a copy
/// and a share button, and an optional "Generate a new code" action.
///
/// The [code] is the text to show, already grouped by the app ("K7M4 QX2P"):
/// it wraps at the spaces, so each group has to fit the card, and it always
/// reads left to right, as a code is read. It is a string and the design
/// system does nothing with it: copying and sharing are the callbacks
/// [onCopy] and [onShare], and the app does the clipboard and the share sheet.
/// [copied] is the state the app sets after it copied: the copy button then
/// says [copiedLabel] and shows a check instead of the copy glyph, so it is
/// never told by color alone. The app owns how long it lasts.
///
/// The button changes its label without a word, so the app must announce the
/// copy too, for example with an `AppSnackbar`, which is a live region.
///
/// [regenerateLabel] shows the quiet "Generate a new code" action under the
/// buttons, as on the Account artboard; null leaves it out, as on Onboarding.
/// A null [onRegenerate] disables it.
///
/// The sheen is a band of `foil-sheen` that crosses the foil under the
/// content. Without [sheenPosition] it sweeps on its own, once in the first
/// `AppMotion.sheenSweep` of every `AppMotion.sheen` loop. With it, the band
/// stands where the listenable says, from -1 (off the left edge) through 0
/// (the middle) to 1 (off the right edge), and no ticker runs: the app can
/// drive it from the gyroscope, and a fixed value freezes it. The ticker
/// follows [TickerMode], so a card on a route below or in another tab does
/// not tick. Under reduce motion there is no sheen at all, driven or not: the
/// foil is static and no ticker runs. Only the foil repaints while the band
/// moves (`RepaintBoundary`).
///
/// For assistive technology the title, the hint and the code are one node
/// named by [label] ("Your personal code"), whose value is the code spelled
/// out character by character, so "48291736" is not read as a number, and
/// whose hint is [hint]. The visible texts add nothing of their own. The copy,
/// share and regenerate buttons are their own buttons, named by their visible
/// labels. Nothing is announced twice, and the card itself is not
/// interactive.
///
/// The foil is light by day and dark at night; the title, the hint and the
/// code are ink on it, at 4.5:1 or more on every stop, with the sheen over it
/// or not. The card grows with large text, and nothing is clamped. The copy
/// and share buttons share the width in two equal halves while the longest
/// word of each fits its half, and stack when one does not, so no word is cut.
/// It needs a bounded width and mirrors in right-to-left, with the copy button
/// at the start.
class CodeCard extends StatefulWidget {
  const new({
    required this.code,
    required this.label,
    required this.copyLabel,
    required this.copiedLabel,
    required this.shareLabel,
    required this.onCopy,
    required this.onShare,
    this.copied = false,
    this.hint,
    this.regenerateLabel,
    this.onRegenerate,
    this.sheenPosition,
    super.key,
  }) : assert(code != '', 'The card needs a code'),
       assert(label != '', 'The code needs a spoken name'),
       assert(copyLabel != '', 'The copy button needs a label'),
       assert(copiedLabel != '', 'The copied state needs a label'),
       assert(shareLabel != '', 'The share button needs a label'),
       assert(hint != '', 'A hint needs words, or null to leave it out'),
       assert(
         regenerateLabel != '',
         'The regenerate action needs a label, or null to leave it out',
       );

  final String code;

  /// The title over the code, which also names it for assistive technology.
  final String label;
  final String copyLabel;
  final String copiedLabel;
  final String shareLabel;
  final bool copied;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  /// The line under the title that says what the code is for. Null leaves it
  /// out.
  final String? hint;

  /// Label of the "Generate a new code" action. Null leaves the action out.
  final String? regenerateLabel;

  /// Called by the "Generate a new code" action. Null disables it.
  final VoidCallback? onRegenerate;

  /// Where the sheen band stands, from -1 to 1. Null sweeps it on a timer.
  final ValueListenable<double>? sheenPosition;

  @override
  State<CodeCard> createState() => _CodeCardState();
}

class _CodeCardState extends State<CodeCard> with TickerProviderStateMixin {
  AnimationController? _clock;
  Animation<double>? _sweep;
  bool _reduced = false;

  static const double _gap = AppSpacing.sm + AppSpacing.xs;
  static const BorderRadius _radius = BorderRadius.all(
    Radius.circular(AppRadius.tile),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AccessibilityPreferences.reduceMotionOf(context);
    _syncClock();
  }

  @override
  void didUpdateWidget(CodeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncClock();
  }

  /// Runs the timed sweep only when nothing drives the sheen and motion is
  /// not reduced, and disposes of its ticker otherwise.
  void _syncClock() {
    final timed = !_reduced && widget.sheenPosition == null;
    if (!timed) {
      _clock?.dispose();
      _clock = null;
      _sweep = null;
      return;
    }
    if (_clock != null) return;
    final clock = AnimationController(vsync: this, duration: AppMotion.sheen)
      ..repeat();
    _clock = clock;
    _sweep = clock.drive(const _Sweep());
  }

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final brightness = Theme.of(context).brightness;
    final edge = AppShadows.glassBorderFor(brightness);
    final ink = scheme.onSurface;
    final hint = widget.hint;
    final regenerateLabel = widget.regenerateLabel;
    final code = widget.code;

    final reading = Semantics(
      container: true,
      label: widget.label,
      attributedValue: AttributedString(
        code,
        attributes: [
          SpellOutStringAttribute(range: TextRange(start: 0, end: code.length)),
        ],
      ),
      hint: hint,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: AppSizes.codeTile,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: scheme.surface,
                    shape: const CircleBorder(),
                  ),
                  child: Center(
                    child: AppIcon(
                      AppIcons.adminKey,
                      size: AppSizes.glyphAction,
                      color: ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  widget.label,
                  style: AppTypography.title.copyWith(color: ink),
                ),
              ),
            ],
          ),
          if (hint != null) ...[
            const SizedBox(height: _gap),
            Text(hint, style: AppTypography.caption.copyWith(color: ink)),
          ],
          const SizedBox(height: _gap),
          DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.foilPlate,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.row),
                ),
                side: edge,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              // A code is read left to right whatever the text direction is.
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  code,
                  key: const Key('account.code.value'),
                  textAlign: TextAlign.center,
                  style: AppTypography.code.copyWith(color: ink),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        reading,
        const SizedBox(height: _gap),
        EqualPair(
          spacing: AppSpacing.sm,
          textDirection: Directionality.of(context),
          children: [
            AppButton(
              key: const Key('account.code.copy'),
              label: widget.copied ? widget.copiedLabel : widget.copyLabel,
              icon: widget.copied ? AppIcons.check : AppIcons.copy,
              variant: AppButtonVariant.secondary,
              onPressed: widget.onCopy,
            ),
            AppButton(
              key: const Key('account.code.share'),
              label: widget.shareLabel,
              icon: AppIcons.share,
              variant: AppButtonVariant.secondary,
              onPressed: widget.onShare,
            ),
          ],
        ),
        if (regenerateLabel != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: AppButton(
              key: const Key('account.code.regenerate'),
              label: regenerateLabel,
              icon: AppIcons.regenerate,
              variant: AppButtonVariant.ghost,
              onPressed: widget.onRegenerate,
            ),
          ),
        ],
      ],
    );

    return RepaintBoundary(
      key: const Key('account.code'),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const RoundedRectangleBorder(borderRadius: _radius),
          shadows: AppShadows.glassFor(brightness),
        ),
        child: CustomPaint(
          painter: _FoilPainter(
            stops: [
              scheme.primaryContainer,
              colors.foilSky,
              colors.emberSoft,
              colors.foilButter,
              colors.mintSoft,
            ],
            sheenColor: colors.foilSheen,
            sheen: _reduced ? null : widget.sheenPosition ?? _sweep,
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(borderRadius: _radius, side: edge),
            ),
            child: RepaintBoundary(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The timed sweep: the band crosses from -1 to 1 in the first
/// `AppMotion.sheenSweep` of the loop, eased by `AppMotion.sheenCurve`, and
/// rests off the card for the rest of it.
class _Sweep extends Animatable<double> {
  const new();

  @override
  double transform(double t) => t < AppMotion.sheenSweep
      ? -1 + 2 * AppMotion.sheenCurve.transform(t / AppMotion.sheenSweep)
      : 1;
}

/// Paints the foil, the CSS `linear-gradient(120deg, ...)` of the artboards
/// through iris-soft, foil-sky, ember-soft, foil-butter and mint-soft, and the
/// sheen band over it: a band [_bandWidth] of the card wide and [_bandHeight]
/// of it tall, slanted by [_bandSlant] degrees, that fades from clear to
/// `foil-sheen` and back across its width. No `saveLayer` and no blur: one
/// clip, one gradient fill and one band per frame.
class _FoilPainter extends CustomPainter {
  new({required this.stops, required this.sheenColor, this.sheen})
    : super(repaint: sheen);

  final List<Color> stops;
  final Color sheenColor;

  /// Where the band stands, from -1 to 1; null or outside draws no band.
  final ValueListenable<double>? sheen;

  /// The angle of the foil gradient, as CSS reads it: 0 points up, 90 right.
  static const double _foilAngle = 120;
  static const List<double> _foilStops = [0, 0.3, 0.56, 0.78, 1];
  static const double _bandWidth = 0.34;
  static const double _bandHeight = 1.4;
  static const double _bandSlant = 20;
  static const List<double> _bandStops = [0, 0.5, 1];

  static double _radians(double degrees) => degrees * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(bounds, const Radius.circular(AppRadius.tile)),
      );

    // The gradient line goes through the centre and is as long as CSS makes
    // it, so the two corners it points between land on the first and the
    // last stop.
    final angle = _radians(_foilAngle);
    final direction = Offset(math.sin(angle), -math.cos(angle));
    final half =
        (size.width * math.sin(angle).abs() +
            size.height * math.cos(angle).abs()) /
        2;
    final center = bounds.center;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.linear(
          center - direction * half,
          center + direction * half,
          stops,
          _foilStops,
        ),
    );

    final position = sheen?.value;
    if (position != null && position > -1 && position < 1) {
      _paintBand(canvas, size, position);
    }
    canvas.restore();
  }

  void _paintBand(Canvas canvas, Size size, double position) {
    final width = size.width * _bandWidth;
    final height = size.height * _bandHeight;
    final slant = math.tan(_radians(_bandSlant));
    // How far the slanted band reaches each side of its centre line, so -1
    // and 1 put it just off the card.
    final reach = width / 2 + slant * height / 2;
    final dx = size.width / 2 + position * (size.width / 2 + reach);
    final band = Rect.fromCenter(
      center: Offset.zero,
      width: width,
      height: height,
    );
    final clear = sheenColor.withValues(alpha: 0);
    canvas
      ..save()
      ..translate(dx, size.height / 2)
      ..skew(-slant, 0)
      ..drawRect(
        band,
        Paint()
          ..shader = ui.Gradient.linear(band.centerLeft, band.centerRight, [
            clear,
            sheenColor,
            clear,
          ], _bandStops),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_FoilPainter oldDelegate) =>
      !listEquals(oldDelegate.stops, stops) ||
      oldDelegate.sheenColor != sheenColor ||
      oldDelegate.sheen != sheen;
}
