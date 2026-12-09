import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/calendar_event_style.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/models/calendar_event_view.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A calendar event drawn as a ribbon over the days it covers: a glyph and the
/// event title on a colored bar.
///
/// The kind picks the glyph (a person for a visit, a bed for an overnight
/// stay, a moon for an absence, a calendar for the rest) and the color (azure,
/// amber, a sunken tile with a hairline, teal). The glyph and the title tell
/// the kinds apart, never the color alone. The colored kinds use the member
/// lights with the dark ink of a light in both themes; an absence is quiet and
/// sunken, with ink-muted on its glyph, and never a danger color.
///
/// A flat edge means the event goes on past that side of the days shown:
/// [continuesBefore] flattens the start edge and [continuesAfter] the end
/// edge, and both mirror in right-to-left. The flat edge is only a shape, so
/// say it in [semanticLabel] too.
///
/// [compact] draws the glyph alone, for a cell too narrow for a title (a day of
/// a week strip, about 44 wide). The glyph still tells the kind and
/// [semanticLabel] still says everything, so nothing is lost for assistive
/// technology. In the normal form the title is one line, cut with an ellipsis
/// when the ribbon is too narrow for it: it never wraps letter by letter.
///
/// The ribbon is not interactive. It is one node named by [semanticLabel]
/// ("Absence, Luis, until Fri 6 Nov"), which carries what the ribbon only
/// shows by its width and its edges, and replaces the visible title for
/// assistive technology. It fills the width it is given and is at least
/// `AppSizes.ribbon` tall. That height is a least height: it grows with the
/// text scale (the glyph does not scale), so a lane of a strip must be as tall
/// as its tallest ribbon, or use [compact]. A lane with a fixed height that is
/// too small would cut the title, and nothing in the ribbon can tell.
///
/// With a [caption] ("Overnight guest · Sat 12 – Sun 13 Dec") it is the event
/// tile of a list instead, as under the Calendar artboard: the glyph on its
/// kind's fill in a 48 circle (`AppSizes.rowTile`), the title and the caption
/// under it, on a Clay row (`radius.row`) when it stands alone and flat inside
/// a Clay group (`AppClay`). The tile is at least 72 tall alone (64 in a
/// group), wraps its title and caption and grows with large text; the edges
/// and [compact] do not apply to it. It is one node named by [semanticLabel],
/// as the ribbon is.
class EventRibbon extends StatelessWidget {
  const new({
    required this.event,
    required this.semanticLabel,
    this.continuesBefore = false,
    this.continuesAfter = false,
    this.compact = false,
    this.caption,
    super.key,
  }) : assert(semanticLabel != '', 'The ribbon needs a spoken label'),
       assert(
         caption == null || !compact,
         'The tile of a list is never compact',
       );

  final CalendarEventView event;

  /// The spoken description, with the dates the ribbon only draws by width.
  final String semanticLabel;

  /// The event started before the first day shown: flat start edge.
  final bool continuesBefore;

  /// The event goes on after the last day shown: flat end edge.
  final bool continuesAfter;

  /// Only the glyph, without the title: for a cell too narrow for a title.
  final bool compact;

  /// The line under the title, which turns the ribbon into the event tile of
  /// a list. Null draws the ribbon.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (:fill, :ink, :glyph, :icon, :border) = calendarEventStyle(
      context,
      event.kind,
    );
    final caption = this.caption;
    if (caption != null) {
      return Semantics(
        key: Key('event.${event.id}'),
        container: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: ClayRowSurface(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.row),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: AppSizes.rowTile,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fill,
                        shape: BoxShape.circle,
                        border: border
                            ? Border.all(color: scheme.outlineVariant)
                            : null,
                      ),
                      child: Center(
                        child: AppIcon(
                          icon,
                          size: AppSizes.glyphNav,
                          color: glyph,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          event.title,
                          style: AppTypography.label.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          caption,
                          style: AppTypography.caption.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    const round = Radius.circular(AppRadius.pill);
    final radius = BorderRadiusDirectional.horizontal(
      start: continuesBefore ? Radius.zero : round,
      end: continuesAfter ? Radius.zero : round,
    );

    return Semantics(
      key: Key('event.${event.id}'),
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.ribbon),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: border ? Border.all(color: scheme.outlineVariant) : null,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.xs : AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: compact
                ? Center(
                    heightFactor: 1,
                    child: AppIcon(icon, size: AppSizes.glyphMd, color: glyph),
                  )
                : Row(
                    children: [
                      AppIcon(icon, size: AppSizes.glyphMd, color: glyph),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
