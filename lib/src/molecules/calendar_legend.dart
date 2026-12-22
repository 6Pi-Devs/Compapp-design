import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/calendar_event_style.dart';
import 'package:compapp_design/src/foundation/turn_marker.dart';
import 'package:compapp_design/src/models/calendar_event_kind.dart';
import 'package:compapp_design/src/models/calendar_legend_entry.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// What the marks of a calendar mean: for each entry, the swatch of its kind
/// (the glyph on the fill an `EventRibbon` of that kind draws) and its label.
/// With a [turnLabel], a last entry explains the cleaning turns with the very
/// marker the days of a `CalendarMonth` carry.
///
/// The entries wrap onto more lines when they do not fit the width, and a
/// label wraps by its words, never cut. The swatch is decoration: each entry
/// is one text node named by its label, so assistive technology reads the
/// labels in order. It is not interactive. It mirrors in right-to-left and
/// grows with the text scale.
class CalendarLegend extends StatelessWidget {
  const new({required this.entries, this.turnLabel, super.key})
    : assert(turnLabel != '', 'The turn entry needs a label');

  final List<CalendarLegendEntry> entries;

  /// Names the cleaning turn mark, already localized by the app; null for no
  /// turn entry.
  final String? turnLabel;

  @override
  Widget build(BuildContext context) {
    final turnLabel = this.turnLabel;
    return Wrap(
      key: const Key('calendar.legend'),
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        for (final entry in entries)
          _Entry(
            key: Key('calendar.legend.${entry.kind.name}'),
            swatch: _KindSwatch(kind: entry.kind),
            label: entry.label,
          ),
        if (turnLabel != null)
          _Entry(
            key: const Key('calendar.legend.turn'),
            swatch: const SizedBox.square(
              dimension: AppSizes.ribbon,
              child: Center(child: TurnMarker()),
            ),
            label: turnLabel,
          ),
      ],
    );
  }
}

class _Entry extends StatelessWidget {
  const new({required this.swatch, required this.label, super.key});

  final Widget swatch;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        ExcludeSemantics(child: swatch),
        Flexible(
          child: Text(
            label,
            style: AppTypography.caption.copyWith(color: scheme.onSurface),
          ),
        ),
      ],
    );
  }
}

/// The glyph of a kind on its fill.
class _KindSwatch extends StatelessWidget {
  const new({required this.kind});

  final CalendarEventKind kind;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = calendarEventStyle(context, kind);
    return Container(
      width: AppSizes.ribbon,
      height: AppSizes.ribbon,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: style.fill,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: style.border ? Border.all(color: scheme.outline) : null,
      ),
      child: AppIcon(style.icon, size: AppSizes.glyphMd, color: style.glyph),
    );
  }
}
