import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per size and state. The states are the ones of the Atoms
/// board: plain (home), away (moon badge), invited (dashed outline), unknown
/// (neutral body, solid ring), you (inset dark ring) and admin (key badge).
/// Home, away, you and admin are four people in join order, so every size
/// shows the four member lights: rose, azure, amber and teal.
///
/// Badges render only from s44 up. The s28, s32 and s36 away and admin use
/// cases render the plain orb on purpose: their goldens document that rule.
/// The idle float is off in every fixed use case: lists stay still, and a
/// golden is a still frame.
WidgetbookComponent buildAppPebble() {
  return WidgetbookComponent(
    name: 'AppPebble',
    useCases: [
      _playground(),
      for (final size in AppPebbleSize.values)
        for (final state in _PebbleState.values)
          WidgetbookUseCase(
            name: '${size.name}-${state.name}',
            builder: (context) => useCaseFrame(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _pebble(context, size, state),
              ),
            ),
          ),
    ],
  );
}

enum _PebbleState { home, away, invited, unknown, you, admin }

Widget _pebble(BuildContext context, AppPebbleSize size, _PebbleState state) {
  final ana = context.sample(en: 'Ana', es: 'Ana');
  return switch (state) {
    _PebbleState.home => AppPebble(
      key: const Key('pebble.ana'),
      initials: 'A',
      joinOrder: 0,
      size: size,
      semanticLabel: ana,
    ),
    _PebbleState.away => AppPebble(
      key: const Key('pebble.carlos'),
      initials: 'C',
      joinOrder: 1,
      size: size,
      status: AppPebbleStatus.away,
      semanticLabel: context.sample(en: 'Carlos, away', es: 'Carlos, ausente'),
    ),
    _PebbleState.invited => AppPebble(
      key: const Key('pebble.marta'),
      initials: 'M',
      joinOrder: 3,
      size: size,
      status: AppPebbleStatus.invited,
      semanticLabel: context.sample(
        en: 'Marta, invited',
        es: 'Marta, invitada',
      ),
    ),
    _PebbleState.unknown => AppPebble(
      key: const Key('pebble.roommate'),
      initials: 'R',
      joinOrder: 0,
      size: size,
      status: AppPebbleStatus.unknown,
      semanticLabel: context.sample(en: 'Roommate 1', es: 'Compañero 1'),
    ),
    _PebbleState.you => AppPebble(
      key: const Key('pebble.luis'),
      initials: 'L',
      joinOrder: 2,
      size: size,
      isYou: true,
      semanticLabel: context.sample(en: 'Luis, you', es: 'Luis, tú'),
    ),
    _PebbleState.admin => AppPebble(
      key: const Key('pebble.teo'),
      initials: 'T',
      joinOrder: 3,
      size: size,
      isAdmin: true,
      semanticLabel: context.sample(en: 'Teo, admin', es: 'Teo, administrador'),
    ),
  };
}

/// Two rounds of the four member lights, so the knob shows the wrap.
const _maxJoinOrder = 7;

/// Every prop of [AppPebble] as a knob. The away and admin badges only draw
/// from s44 up, so below it those knobs change nothing: that is the rule, not
/// a broken knob. The float knob does nothing under the reduce motion setting
/// of the accessibility addon, for the same reason.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final size = context.enumKnob(
        'size',
        AppPebbleSize.values,
        initial: AppPebbleSize.s44,
      );
      final status = context.enumKnob(
        'status',
        AppPebbleStatus.values,
        description: 'The away badge draws from s44 up',
      );
      final isYou = context.knobs.boolean(label: 'isYou');
      final isAdmin = context.knobs.boolean(
        label: 'isAdmin',
        description: 'The admin badge draws from s44 up',
      );
      final floating = context.knobs.boolean(
        label: 'floating',
        description: 'Idle float; off under reduce motion',
      );
      final initials = context.textKnob('initials', 'A');
      final joinOrder = context.knobs.int
          .slider(
            label: 'joinOrder',
            description: 'Picks the member light, cycling through the four',
            max: _maxJoinOrder,
            divisions: _maxJoinOrder,
          )
          .clamp(0, _maxJoinOrder);
      final sampleLabel = context.sample(en: 'Ana', es: 'Ana');
      final typedLabel = context.textKnob(
        'semanticLabel',
        sampleLabel,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      final semanticLabel = typedLabel.isEmpty ? sampleLabel : typedLabel;

      return useCaseFrame(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppPebble(
            initials: initials,
            joinOrder: joinOrder,
            size: size,
            status: status,
            isYou: isYou,
            isAdmin: isAdmin,
            floating: floating,
            semanticLabel: semanticLabel,
          ),
        ),
      );
    },
  );
}
