import 'dart:math' as math;

import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/foundation/calendar_band_painter.dart';
import 'package:compapp_design/src/foundation/calendar_event_style.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/equal_row.dart';
import 'package:compapp_design/src/foundation/fit_word.dart';
import 'package:compapp_design/src/foundation/focus_last.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/title_buttons.dart';
import 'package:compapp_design/src/foundation/turn_marker.dart';
import 'package:compapp_design/src/foundation/widen.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/calendar_event_kind.dart';
import 'package:compapp_design/src/models/calendar_month_day.dart';
import 'package:compapp_design/src/models/calendar_month_ribbon.dart';
import 'package:compapp_design/src/models/calendar_month_title.dart';
import 'package:compapp_design/src/models/calendar_month_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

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
/// A day outside the month is muted. Under the discs, the band of each week
/// holds its ribbons ([CalendarMonthView.ribbons]), painted from finished
/// data: the app groups the events by week and assigns their lanes. An
/// absence is a ribbon in the light of the member away, any other kind a
/// ribbon in the colour of its kind, or a dot when it is a one-day event. A
/// ribbon that goes on past its week has a flat end at the edge of the week,
/// so a range reads as one across the break. The band holds [ribbonLanes]
/// lanes; a ribbon in a later lane is not drawn. Every ribbon and dot has a
/// hairline edge of on-light over its light (`decor.ribbon-edge`), so even
/// the pale amber keeps 3:1 against clay. A day with a cleaning turn
/// ([CalendarMonthDay.hasTurn]) has a small ink square inside its disc,
/// centred under the number: it stays clear of the band, so it never covers a
/// ribbon, and its shape tells it from the round dot of an event.
///
/// Each day is one button node named by the app's spoken label of the day,
/// which says how many events it has and what they are (the grid adds colour
/// only), with a selected state. The weekdays and the ribbons say nothing: a
/// screen reader reads the days, in order. The whole cell takes the tap and is
/// at least `AppSizes.minTarget` wide and tall: in a phone column narrower
/// than that it spills over its neighbors by a pixel or two. The day with
/// focus draws the theme's ink ring around its cell and paints after its
/// neighbors, so the ring is never hidden. A press springs the cell through
/// `PressFeedback`.
///
/// The number of a day is one line. All of them have one size: when the widest
/// number of the month does not fit its column, `xs` short of it so two numbers
/// never meet, every number shrinks by the same factor (`FitWord`). The disc
/// spills over each neighbor by half of that `xs` at most.
///
/// When the longest word of the name of the month does not fit beside the two
/// buttons, the name and its subtitle take the full width and the buttons go
/// on a row below. A name with a word wider than that full width shrinks just
/// enough to fit it; otherwise it is never shrunk.
///
/// The title is a heading: the name of the month and its subtitle are read
/// together. Each button is named by its label and shows only an arrow, which
/// points the other way in right-to-left. The buttons are Glass: they count
/// towards the three glass surfaces of the screen's `AppGlassGroup`, so a
/// month with a title belongs where it does not scroll inside a list.
///
/// It is a plain column that takes its height from its content and needs a
/// bounded width. It grows with large text instead of clipping (a disc grows
/// with its number, as far as the column lets the number grow), never clamps
/// the text scale and mirrors in right-to-left (the first weekday at the
/// right).
class CalendarMonth extends StatelessWidget {
  const new({
    required this.view,
    required this.onDayTap,
    this.onPrevious,
    this.onNext,
    super.key,
  });

  /// How many lanes of ribbons the band of a week draws. A ribbon in a later
  /// lane is left out: the spoken label of its days and the list under the
  /// grid still carry it.
  static const int ribbonLanes = CalendarBandPainter.lanes;

  /// The width of the widest day number at its heaviest weight, the one size
  /// every number is fitted by.
  static double _widestNumber(
    BuildContext context,
    List<CalendarMonthDay> days,
  ) {
    final style = DefaultTextStyle.of(context).style
        .merge(_numberStyle)
        .copyWith(fontWeight: FontWeight.w800);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    var widest = 0.0;
    for (final day in days) {
      painter
        ..text = TextSpan(text: day.dayNumber, style: style)
        ..layout();
      widest = math.max(widest, painter.maxIntrinsicWidth);
    }
    painter.dispose();
    return widest;
  }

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
    assert(
      view.ribbons.every((ribbon) => ribbon.week < days.length ~/ 7),
      'A ribbon is in one of the weeks of the days',
    );
    assert(
      _lanesApart(view.ribbons),
      'Two ribbons of a week in the same lane never share a column',
    );
    final widestNumber = _widestNumber(context, days);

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
                      ribbons: [
                        for (final ribbon in view.ribbons)
                          if (ribbon.week == start ~/ 7) ribbon,
                      ],
                      today: view.today,
                      selected: view.selected,
                      widestNumber: widestNumber,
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

  static bool _lanesApart(List<CalendarMonthRibbon> ribbons) {
    for (var i = 0; i < ribbons.length; i++) {
      for (var j = i + 1; j < ribbons.length; j++) {
        final a = ribbons[i];
        final b = ribbons[j];
        if (a.week == b.week &&
            a.lane == b.lane &&
            a.start <= b.end &&
            b.start <= a.end) {
          return false;
        }
      }
    }
    return true;
  }

  static bool _datesInOrder(List<CalendarMonthDay> days) {
    for (var i = 1; i < days.length; i++) {
      if (days[i - 1].date.compareTo(days[i].date) >= 0) return false;
    }
    return true;
  }
}

/// The style of a day number, with the leading of the label of a button rather
/// than the page's even one. The number is measured with it too: the engine
/// may reuse a measured layout for the drawn one, leading and all.
final TextStyle _numberStyle = AppTypography.label.copyWith(
  leadingDistribution: TextLeadingDistribution.proportional,
);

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
      child: TitleButtons(
        stacked: false,
        spacing: AppSpacing.sm,
        textDirection: Directionality.of(context),
        title: MergeSemantics(
          child: Semantics(
            key: const Key('calendar.title'),
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FitWord(
                  child: Text(
                    title.title,
                    style: AppTypography.display.copyWith(
                      color: scheme.onSurface,
                    ),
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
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

/// One week: the buttons of its days, with the band of its ribbons over the
/// bottom of their cells.
class _Week extends StatelessWidget {
  const new({
    required this.days,
    required this.ribbons,
    required this.today,
    required this.selected,
    required this.widestNumber,
    required this.onDayTap,
    super.key,
  });

  final List<CalendarMonthDay> days;
  final List<CalendarMonthRibbon> ribbons;
  final String? today;
  final String? selected;
  final double widestNumber;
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
                child: _DayButton(
                  day: day,
                  isToday: day.date == today,
                  isSelected: day.date == selected,
                  widestNumber: widestNumber,
                  onTap: onDayTap == null ? null : () => onDayTap(day.date),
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
            child: ExcludeSemantics(
              child: _Band(
                key: Key('calendar.ribbons.${days.first.date}'),
                ribbons: ribbons,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The band of a week: its ribbons and dots, painted once per change.
class _Band extends StatelessWidget {
  const new({required this.ribbons, super.key});

  final List<CalendarMonthRibbon> ribbons;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: CalendarBandPainter(
        marks: [for (final ribbon in ribbons) markOf(context, ribbon)],
        textDirection: Directionality.of(context),
      ),
      size: Size.infinite,
    );
  }

  /// The mark of [ribbon]: the light of the member away for an absence, the
  /// fill of its kind otherwise, with an edge of on-light over that colour.
  static CalendarBandMark markOf(
    BuildContext context,
    CalendarMonthRibbon ribbon,
  ) {
    final colors = context.appColors;
    final joinOrder = ribbon.joinOrder;
    final fill = joinOrder != null
        ? colors.lightAt(joinOrder)
        : calendarEventStyle(context, ribbon.kind).fill;
    return CalendarBandMark(
      start: ribbon.start,
      end: ribbon.end,
      lane: ribbon.lane,
      fill: fill,
      edge: Color.lerp(fill, colors.onLight, AppDecor.ribbonEdge)!,
      dot:
          ribbon.start == ribbon.end &&
          !ribbon.continuesBefore &&
          !ribbon.continuesAfter &&
          ribbon.kind != CalendarEventKind.absence,
      continuesBefore: ribbon.continuesBefore,
      continuesAfter: ribbon.continuesAfter,
    );
  }
}

/// The cell of a day: its disc over room for the band, and behind them a
/// button named by the spoken label of the day. The button is at least a tap
/// target wide, while the disc is laid out in the column, so its number knows
/// how wide it may be.
class _DayButton extends StatelessWidget {
  const new({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.widestNumber,
    required this.onTap,
  });

  final CalendarMonthDay day;
  final bool isToday;
  final bool isSelected;
  final double widestNumber;
  final VoidCallback? onTap;

  static const _shape = StadiumBorder();

  /// How far above the bottom of the disc the turn marker stands: right under
  /// the line of the number, or a hairline off the edge when large text leaves
  /// no room between the two.
  static double _turnInset(BuildContext context) {
    final line =
        MediaQuery.textScalerOf(context).scale(AppTypography.label.fontSize!) *
        AppTypography.label.height!;
    return math.max(
      AppSizes.hairline,
      (AppSizes.calendarDay - line) / 2 - AppSizes.calendarMarker,
    );
  }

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

    final button = TextButton(
      key: Key('calendar.day.${day.date}'),
      onPressed: onTap,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(AppSizes.minTarget, AppSizes.minTarget),
        ),
        // The tap target is the cell itself: the padded one would make a
        // day need 48 of width in its column.
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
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
        child: const SizedBox.expand(),
      ),
    );
    final face = ConstrainedBox(
      key: Key('calendar.disc.${day.date}'),
      constraints: const BoxConstraints(
        minWidth: AppSizes.calendarDay,
        minHeight: AppSizes.calendarDay,
      ),
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: disc ?? const BoxDecoration(),
            child: Padding(
              // Above and below, so a number as tall as its disc grows it and
              // leaves the turn marker room under the digits.
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs / 2,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: FitWord(
                  longest: widestNumber,
                  child: Text(
                    day.dayNumber,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: _numberStyle.copyWith(
                      color: ink,
                      fontWeight: weight,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (day.hasTurn)
            Positioned(
              left: 0,
              right: 0,
              bottom: _turnInset(context),
              child: Center(
                child: TurnMarker(key: Key('calendar.turn.${day.date}')),
              ),
            ),
        ],
      ),
    );

    return PressFeedback(
      enabled: onTap != null,
      child: Stack(
        children: [
          Positioned.fill(
            child: Widen(minWidth: AppSizes.minTarget, child: button),
          ),
          // Over the button, whose hover and splash stay under the disc, and
          // blind to the pointer, which belongs to the button.
          IgnorePointer(
            child: ExcludeSemantics(
              child: ConstrainedBox(
                // What the cell asks for when it is measured unbounded.
                constraints: const BoxConstraints(minWidth: AppSizes.minTarget),
                child: Widen(
                  overhang: AppSpacing.xs,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xs / 2,
                      bottom: AppSpacing.xs / 2 + AppSizes.calendarBand,
                    ),
                    child: Center(heightFactor: 1, child: face),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
