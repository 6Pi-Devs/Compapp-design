import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/foundation/calendar_event_style.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/equal_row.dart';
import 'package:compapp_design/src/foundation/focus_last.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/widen.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/calendar_event_kind.dart';
import 'package:compapp_design/src/models/calendar_month_day.dart';
import 'package:compapp_design/src/models/calendar_month_title.dart';
import 'package:compapp_design/src/models/calendar_month_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';

/// A month on a Clay card: a row of weekdays, then one row per week, each day
/// a disc with its number over a band of markers. Over the card, when the view
/// has a [CalendarMonthView.title], the name of the month and two round Glass
/// buttons that move to the month before and after.
///
/// It takes plain data ([CalendarMonthView]) and three callbacks: [onDayTap],
/// with the date of the tapped day, and [onPrevious] and [onNext]. A null
/// [onPrevious] or [onNext] disables its button, a null [onDayTap] the days.
/// Dates are `YYYY-MM-DD` strings in the home's time zone and are only
/// compared as strings: the app owns the calendar, the first day of the week
/// and the clock, the grid does no date maths.
///
/// Today is an iris disc that glows. The selected day is the lens: a clay disc
/// ringed in iris that glows, its number heavier in iris-deep; when it is also
/// today it stays iris, ringed in ink. The rings are drawn outside the disc.
/// A day outside the month is muted. Under the disc, the band of the week
/// holds one dot per kind of event of the day
/// ([CalendarMonthDay.eventKinds]), in the colour of its kind. The band is
/// the slot of the ribbons of a week (#68).
///
/// Each day is one button node named by the app's spoken label of the day,
/// which says how many events it has and what they are (the grid adds colour
/// only), with a selected state. The weekdays and the markers say nothing: a
/// screen reader reads the days, in order. The whole cell takes the tap and is
/// at least `AppSizes.minTarget` wide and tall: in a phone column narrower
/// than that it spills over its neighbors by a pixel or two. The day with
/// focus draws the theme's ink ring around its cell and paints after its
/// neighbors, so the ring is never hidden. A press springs the cell through
/// `PressFeedback`.
///
/// The title is a heading: the name of the month and its subtitle are read
/// together. Each button is named by its label and shows only an arrow, which
/// points the other way in right-to-left. The buttons are Glass: they count
/// towards the three glass surfaces of the screen's `AppGlassGroup`, so a
/// month with a title belongs where it does not scroll inside a list.
///
/// It is a plain column that takes its height from its content and needs a
/// bounded width. It grows with large text instead of clipping (a disc grows
/// with its number), never clamps the text scale and mirrors in right-to-left
/// (the first weekday at the right).
class CalendarMonth extends StatelessWidget {
  const new({
    required this.view,
    required this.onDayTap,
    this.onPrevious,
    this.onNext,
    super.key,
  });

  final CalendarMonthView view;

  /// Called with the date of the tapped day; null disables the days.
  final ValueChanged<String>? onDayTap;

  /// Called by the button of the month before; null disables it. Only shown
  /// with a [CalendarMonthView.title].
  final VoidCallback? onPrevious;

  /// Called by the button of the month after; null disables it. Only shown
  /// with a [CalendarMonthView.title].
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final days = view.days;
    final title = view.title;
    assert(view.weekdays.length == 7, 'A week has seven weekdays');
    assert(days.isNotEmpty && days.length % 7 == 0, 'The days are whole weeks');
    assert(_datesInOrder(days), 'The dates of the days are unique, in order');
    assert(
      days.every((day) => day.semanticLabel.contains(day.dayNumber)),
      'The spoken label of a day contains its number (label in name)',
    );

    return Semantics(
      key: const Key('calendar.month'),
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            _Title(title: title, onPrevious: onPrevious, onNext: onNext),
          DecoratedBox(
            decoration: ClayDecoration.of(
              context,
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(child: _Weekdays(weekdays: view.weekdays)),
                  for (var start = 0; start < days.length; start += 7)
                    _Week(
                      key: Key('calendar.week.${days[start].date}'),
                      days: days.sublist(start, start + 7),
                      today: view.today,
                      selected: view.selected,
                      onDayTap: onDayTap,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static bool _datesInOrder(List<CalendarMonthDay> days) {
    for (var i = 1; i < days.length; i++) {
      if (days[i - 1].date.compareTo(days[i].date) >= 0) return false;
    }
    return true;
  }
}

/// The name of the month and its subtitle as a heading, then the round Glass
/// buttons of the month before and after.
class _Title extends StatelessWidget {
  const new({
    required this.title,
    required this.onPrevious,
    required this.onNext,
  });

  final CalendarMonthTitle title;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final subtitle = title.subtitle;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.xs,
        bottom: AppSpacing.sm + AppSpacing.xs,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                key: const Key('calendar.title'),
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.title,
                      style: AppTypography.display.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppTypography.label.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          AppButton.icon(
            key: const Key('calendar.previous'),
            icon: AppIcons.back,
            semanticLabel: title.previousLabel,
            onPressed: onPrevious,
            variant: AppButtonVariant.glass,
          ),
          AppButton.icon(
            key: const Key('calendar.next'),
            icon: AppIcons.forward,
            semanticLabel: title.nextLabel,
            onPressed: onNext,
            variant: AppButtonVariant.glass,
          ),
        ],
      ),
    );
  }
}

/// The seven weekdays over the columns, muted.
class _Weekdays extends StatelessWidget {
  const new({required this.weekdays});

  final List<String> weekdays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final weekday in weekdays)
            Expanded(
              child: Text(
                weekday,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One week: the buttons of its days, with the band of its markers over the
/// bottom of their cells.
class _Week extends StatelessWidget {
  const new({
    required this.days,
    required this.today,
    required this.selected,
    required this.onDayTap,
    super.key,
  });

  final List<CalendarMonthDay> days;
  final String? today;
  final String? selected;
  final ValueChanged<String>? onDayTap;

  @override
  Widget build(BuildContext context) {
    final onDayTap = this.onDayTap;
    return Stack(
      children: [
        EqualRow(
          textDirection: Directionality.of(context),
          children: [
            for (final day in days)
              FocusLast(
                key: ValueKey(day.date),
                child: Widen(
                  minWidth: AppSizes.minTarget,
                  child: _DayButton(
                    day: day,
                    isToday: day.date == today,
                    isSelected: day.date == selected,
                    onTap: onDayTap == null ? null : () => onDayTap(day.date),
                  ),
                ),
              ),
          ],
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          height: AppSizes.calendarBand,
          child: IgnorePointer(
            child: ExcludeSemantics(child: _Band(days: days)),
          ),
        ),
      ],
    );
  }
}

/// The band of a week: under each day, one dot per kind of its events.
class _Band extends StatelessWidget {
  const new({required this.days});

  final List<CalendarMonthDay> days;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final day in days)
          Expanded(
            child: day.eventKinds.isEmpty
                ? const SizedBox.shrink()
                : _Markers(
                    key: Key('calendar.markers.${day.date}'),
                    kinds: day.eventKinds.toSet().toList(),
                  ),
          ),
      ],
    );
  }
}

/// One dot per kind, in the order the kinds first appear.
class _Markers extends StatelessWidget {
  const new({required this.kinds, super.key});

  final List<CalendarEventKind> kinds;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs / 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.xs / 2,
        children: [
          for (final kind in kinds)
            SizedBox.square(
              key: Key('calendar.marker.${kind.name}'),
              dimension: AppSizes.calendarMarker,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: markerColor(context, kind),
                  shape: const CircleBorder(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The colour of the marker of [kind]: the fill of its kind, or its glyph
  /// for an absence, whose fill is the sunken clay of the card.
  static Color markerColor(BuildContext context, CalendarEventKind kind) {
    final style = calendarEventStyle(context, kind);
    return style.border ? style.glyph : style.fill;
  }
}

/// The cell of a day as a button named by the spoken label of the day: its
/// disc over room for the band.
class _DayButton extends StatelessWidget {
  const new({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final CalendarMonthDay day;
  final bool isToday;
  final bool isSelected;
  final VoidCallback? onTap;

  static const _shape = StadiumBorder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final ink = switch ((isToday, isSelected)) {
      (true, _) => scheme.onPrimary,
      (false, true) => colors.irisDeep,
      (false, false) =>
        day.inMonth ? scheme.onSurface : scheme.onSurfaceVariant,
    };
    final weight = isSelected
        ? FontWeight.w800
        : day.inMonth || isToday
        ? FontWeight.w700
        : FontWeight.w500;
    final disc = switch ((isToday, isSelected)) {
      (false, false) => null,
      (true, false) => BoxDecoration(
        color: scheme.primary,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.pill)),
        boxShadow: AppShadows.navActive,
      ),
      (_, true) => BoxDecoration(
        color: isToday ? scheme.primary : scheme.surfaceContainerLowest,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.pill)),
        // Outside the disc, so the number keeps its fill all around it.
        border: Border.all(
          color: isToday ? scheme.onSurface : scheme.primary,
          width: AppSizes.borderEmphasis,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        boxShadow: AppShadows.navActive,
      ),
    };

    return PressFeedback(
      enabled: onTap != null,
      child: TextButton(
        key: Key('calendar.day.${day.date}'),
        onPressed: onTap,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSizes.minTarget, AppSizes.minTarget),
          ),
          // The tap target is the cell itself: the padded one would make a
          // day need 48 of width in its column.
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const WidgetStatePropertyAll(
            EdgeInsets.only(
              top: AppSpacing.xs / 2,
              bottom: AppSpacing.xs / 2 + AppSizes.calendarBand,
            ),
          ),
          alignment: Alignment.topCenter,
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: WidgetStatePropertyAll(ink),
          // Focus is the theme's ink ring outside the cell.
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? BorderSide(
                    color: scheme.onSurface,
                    width: AppSizes.borderEmphasis,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  )
                : BorderSide.none,
          ),
          shape: const WidgetStatePropertyAll(_shape),
        ),
        child: Semantics(
          label: day.semanticLabel,
          selected: isSelected,
          excludeSemantics: true,
          child: ConstrainedBox(
            key: Key('calendar.disc.${day.date}'),
            constraints: const BoxConstraints(
              minWidth: AppSizes.calendarDay,
              minHeight: AppSizes.calendarDay,
            ),
            child: DecoratedBox(
              decoration: disc ?? const BoxDecoration(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    day.dayNumber,
                    textAlign: TextAlign.center,
                    style: AppTypography.label.copyWith(
                      color: ink,
                      fontWeight: weight,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
