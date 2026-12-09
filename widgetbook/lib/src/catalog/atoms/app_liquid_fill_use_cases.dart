import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// Whose item the liquid belongs to, which picks the tile under it.
enum _Owner { mine, others }

/// The levels of the goldens, and the reduce motion fallback at half.
enum _State { empty, quarter, half, full, flat }

/// Size of the tile in the stories, near a dashboard tile.
const Size _tileSize = Size(160, 128);

/// Greatest stagger index in the playground: two are enough to show both
/// loop lengths.
const int _maxStaggerIndex = 1;

/// One use case per owner and level. The tickers are off, so the wave stands
/// at phase 0 and the level shows without the rise: the goldens are
/// deterministic and the catalog shows the shape. The flat state is the reduce
/// motion fallback. The playground runs the real motion.
WidgetbookComponent buildAppLiquidFill() {
  return WidgetbookComponent(
    name: 'AppLiquidFill',
    useCases: [
      _playground(),
      for (final owner in _Owner.values)
        for (final state in _State.values)
          WidgetbookUseCase(
            name: '${owner.name}-${state.name}',
            builder: (context) => TickerMode(
              enabled: false,
              child: switch (state) {
                _State.flat => AppAccessibilityScope(
                  reduceMotion: true,
                  child: _tile(context, owner, level: 0.5),
                ),
                _State.empty => _tile(context, owner, level: 0),
                _State.quarter => _tile(context, owner, level: 0.25),
                _State.half => _tile(context, owner, level: 0.5),
                _State.full => _tile(context, owner, level: 1),
              },
            ),
          ),
    ],
  );
}

/// The liquid inside the tile of [owner]: iris-deep on an iris box for the
/// person's own item, iris-soft on Clay for someone else's.
Widget _tile(
  BuildContext context,
  _Owner owner, {
  required double level,
  bool running = true,
  int staggerIndex = 0,
}) {
  final scheme = Theme.of(context).colorScheme;
  final liquid = AppLiquidFill(
    level: level,
    color: switch (owner) {
      _Owner.mine => context.appColors.irisDeep,
      _Owner.others => scheme.primaryContainer,
    },
    running: running,
    staggerIndex: staggerIndex,
  );
  return useCaseFrame(
    child: SizedBox.fromSize(
      size: _tileSize,
      child: switch (owner) {
        _Owner.mine => DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(AppRadius.tile),
          ),
          child: liquid,
        ),
        _Owner.others => AppClay(child: liquid),
      },
    ),
  );
}

/// Every prop of [AppLiquidFill]: the level, the owner (its colour), whether
/// it runs (off drains it) and the stagger index (the loop length).
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final rawLevel = context.knobs.double.slider(
        label: 'level',
        description: 'Remaining time over the usual duration',
        initialValue: 0.5,
        max: 1,
        precision: 2,
      );
      final level = rawLevel.isFinite ? rawLevel.clamp(0.0, 1.0) : 0.0;
      final owner = context.enumKnob(
        'color',
        _Owner.values,
        description: 'mine: iris-deep on iris; others: iris-soft on Clay',
      );
      final running = context.knobs.boolean(
        label: 'running',
        description: 'Off drains the liquid',
        initialValue: true,
      );
      final staggerIndex = context.knobs.int
          .slider(
            label: 'staggerIndex',
            description: 'Even loops the wave over 6 s, odd over 7 s',
            max: _maxStaggerIndex,
            divisions: _maxStaggerIndex,
          )
          .clamp(0, _maxStaggerIndex);
      return _tile(
        context,
        owner,
        level: level,
        running: running,
        staggerIndex: staggerIndex,
      );
    },
  );
}
