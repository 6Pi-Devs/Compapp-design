import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Width of the ribbon. The golden harness sizes a scenario to its content, so
/// a ribbon that takes the width it is given would be drawn with none.
const _ribbonWidth = 240.0;

/// Width of a day of a week strip, where only the compact ribbon fits.
const _dayWidth = 44.0;

/// Width of the event tile of a list, a phone column.
const _tileWidth = 320.0;

/// How the ribbon sits in the days shown: all of the event, or a flat edge
/// where it goes on.
enum _Span {
  single('single', before: false, after: false),
  continuesBefore('continues-before', before: true, after: false),
  continuesAfter('continues-after', before: false, after: true),
  continuesBoth('continues-both', before: true, after: true),
  compact('compact', before: false, after: false),
  tile('tile', before: false, after: false),
  tileMember('tile-member', before: false, after: false);

  new(this.label, {required this.before, required this.after});

  final String label;
  final bool before;
  final bool after;

  bool get isTile => this == tile || this == tileMember;
}

/// The person each kind is about on the tile: Luis is the one away, the
/// others are the flatmates who host the visit, the stay or the day.
MemberView _member(CalendarEventKind kind) => switch (kind) {
  CalendarEventKind.visit => const MemberView(
    id: 'marta',
    name: 'Marta',
    initials: 'M',
    joinOrder: 2,
    semanticLabel: 'Marta',
  ),
  CalendarEventKind.overnight => const MemberView(
    id: 'carlos',
    name: 'Carlos',
    initials: 'C',
    joinOrder: 1,
    semanticLabel: 'Carlos',
  ),
  CalendarEventKind.absence => const MemberView(
    id: 'luis',
    name: 'Luis',
    initials: 'L',
    joinOrder: 3,
    semanticLabel: 'Luis',
  ),
  CalendarEventKind.other => const MemberView(
    id: 'ana',
    name: 'Ana',
    initials: 'A',
    joinOrder: 0,
    semanticLabel: 'Ana',
  ),
};

/// One use case per kind and span: the four kinds of the Molecules board, each
/// whole, with a flat start edge, a flat end edge and both, the compact
/// glyph-only form in the width of a day, and the Clay event tile of the list
/// under the Calendar artboard, with its date caption and with the orb of the
/// member it is about at the end.
WidgetbookComponent buildEventRibbon() {
  return WidgetbookComponent(
    name: 'EventRibbon',
    useCases: [
      _playground(),
      for (final kind in CalendarEventKind.values)
        for (final span in _Span.values)
          WidgetbookUseCase(
            name: '${kind.name}-${span.label}',
            builder: (context) => useCaseFrame(
              child: SizedBox(
                width: switch (span) {
                  _Span.compact => _dayWidth,
                  _Span.tile || _Span.tileMember => _tileWidth,
                  _ => _ribbonWidth,
                },
                child: EventRibbon(
                  event: _event(context, kind),
                  semanticLabel: _spoken(context, kind, span),
                  continuesBefore: span.before,
                  continuesAfter: span.after,
                  compact: span == _Span.compact,
                  caption: span.isTile ? _caption(context, kind) : null,
                  member: span == _Span.tileMember ? _member(kind) : null,
                ),
              ),
            ),
          ),
    ],
  );
}

CalendarEventView _event(BuildContext context, CalendarEventKind kind) {
  return CalendarEventView(
    id: kind.name,
    kind: kind,
    title: switch (kind) {
      CalendarEventKind.visit => context.sample(en: 'Visit', es: 'Visita'),
      CalendarEventKind.overnight => context.sample(
        en: 'Overnight',
        es: 'Pernocta',
      ),
      CalendarEventKind.absence => context.sample(
        en: 'Absence · Luis away',
        es: 'Ausencia · Luis fuera',
      ),
      CalendarEventKind.other => context.sample(en: 'Other', es: 'Otro'),
    },
  );
}

String _caption(BuildContext context, CalendarEventKind kind) => switch (kind) {
  CalendarEventKind.visit => context.sample(
    en: 'Visit · Sat 12 Dec, 18:00',
    es: 'Visita · sáb 12 dic, 18:00',
  ),
  CalendarEventKind.overnight => context.sample(
    en: 'Overnight guest · Sat 12 – Sun 13 Dec',
    es: 'Invitado a dormir · sáb 12 – dom 13 dic',
  ),
  CalendarEventKind.absence => context.sample(
    en: 'Away · Wed 9 – Sun 13 Dec',
    es: 'Fuera · mié 9 – dom 13 dic',
  ),
  CalendarEventKind.other => context.sample(
    en: 'Other · Wed 16 Dec, 10:00',
    es: 'Otro · mié 16 dic, 10:00',
  ),
};

String _spoken(BuildContext context, CalendarEventKind kind, _Span span) {
  final base = switch (kind) {
    CalendarEventKind.visit => context.sample(
      en: 'Visit, Marta, Saturday',
      es: 'Visita, Marta, sábado',
    ),
    CalendarEventKind.overnight => context.sample(
      en: 'Overnight, Marta, Saturday',
      es: 'Pernocta, Marta, sábado',
    ),
    CalendarEventKind.absence => context.sample(
      en: 'Absence, Luis, until Fri 6 Nov',
      es: 'Ausencia, Luis, hasta el vie 6 nov',
    ),
    CalendarEventKind.other => context.sample(
      en: 'Other, cleaning day, Saturday',
      es: 'Otro, día de limpieza, sábado',
    ),
  };
  final goes = switch ((span.before, span.after)) {
    (false, false) => '',
    (true, false) => context.sample(
      en: ', started earlier',
      es: ', empezó antes',
    ),
    (false, true) => context.sample(en: ', goes on', es: ', continúa'),
    (true, true) => context.sample(
      en: ', started earlier and goes on',
      es: ', empezó antes y continúa',
    ),
  };
  final who = span == _Span.tileMember && !base.contains(_member(kind).name)
      ? ', ${_member(kind).name}'
      : '';
  return '$base$who$goes';
}

/// Every prop of [EventRibbon] as a knob: the event (its kind and the title to
/// show), the spoken label, the two flat edges, the compact form and the
/// caption that makes it the event tile of a list, and the member it ends in.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final kind = context.enumKnob('kind', CalendarEventKind.values);
      final title = context.textKnob(
        'title',
        context.sample(en: 'Visit', es: 'Visita'),
      );
      final sampleLabel = context.sample(
        en: 'Visit, Marta, Saturday',
        es: 'Visita, Marta, sábado',
      );
      final typedLabel = context.textKnob(
        'semanticLabel',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final continuesBefore = context.knobs.boolean(
        label: 'continuesBefore',
        description: 'A flat start edge: the event started earlier',
      );
      final continuesAfter = context.knobs.boolean(
        label: 'continuesAfter',
        description: 'A flat end edge: the event goes on',
      );
      final compact = context.knobs.boolean(
        label: 'compact',
        description: 'The glyph alone, in the width of a day',
      );
      final caption = context.textKnobOrNull(
        'caption',
        null,
        description: 'The date line of the event tile; set, compact is off',
      );

      final member = context.knobs.boolean(
        label: 'member',
        description:
            'The orb of the member it is about, at the end of the tile; '
            'needs the caption',
      );

      return useCaseFrame(
        child: SizedBox(
          width: caption != null
              ? _tileWidth
              : (compact ? _dayWidth : _ribbonWidth),
          child: EventRibbon(
            event: CalendarEventView(
              id: 'playground',
              kind: kind,
              title: title,
            ),
            semanticLabel: typedLabel.isEmpty ? sampleLabel : typedLabel,
            continuesBefore: continuesBefore,
            continuesAfter: continuesAfter,
            compact: caption == null && compact,
            caption: caption,
            member: caption != null && member ? _member(kind) : null,
          ),
        ),
      );
    },
  );
}
