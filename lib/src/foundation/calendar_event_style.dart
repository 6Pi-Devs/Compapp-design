import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/calendar_event_kind.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:material_ui/material_ui.dart';

/// How a kind of calendar event is drawn: the `fill` of its shape, the `ink`
/// of a text on it, the color of its `glyph`, the `icon` and whether the shape
/// has a hairline `border` (`colorScheme.outline`, 3:1 against the sunken fill
/// and the ground in both themes).
typedef CalendarEventStyle = ({
  Color fill,
  Color ink,
  Color glyph,
  AppIcons icon,
  bool border,
});

/// The style of [kind] in the theme of [context]: a person on azure for a
/// visit, a bed on amber for an overnight stay, a moon in ink-muted on a sunken
/// tile with a hairline for an absence (quiet, never a danger color), and a
/// calendar on teal for the rest. The colored kinds use the member lights with
/// the dark ink of a light in both themes. The glyph tells the kinds apart,
/// never the color alone.
CalendarEventStyle calendarEventStyle(
  BuildContext context,
  CalendarEventKind kind,
) {
  final scheme = Theme.of(context).colorScheme;
  final colors = context.appColors;
  return switch (kind) {
    CalendarEventKind.visit => (
      fill: colors.lightAzure,
      ink: colors.onLight,
      glyph: colors.onLight,
      icon: AppIcons.visit,
      border: false,
    ),
    CalendarEventKind.overnight => (
      fill: colors.lightAmber,
      ink: colors.onLight,
      glyph: colors.onLight,
      icon: AppIcons.bed,
      border: false,
    ),
    CalendarEventKind.absence => (
      fill: scheme.surfaceContainerHigh,
      ink: scheme.onSurface,
      glyph: scheme.onSurfaceVariant,
      icon: AppIcons.away,
      border: true,
    ),
    CalendarEventKind.other => (
      fill: colors.lightTeal,
      ink: colors.onLight,
      glyph: colors.onLight,
      icon: AppIcons.calendar,
      border: false,
    ),
  };
}
