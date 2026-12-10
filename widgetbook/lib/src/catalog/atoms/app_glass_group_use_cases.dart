import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_glass_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The most glass surfaces one group holds.
const _maxSurfaces = 3;

/// The three glass surfaces a screen may have, sharing one backdrop: a room
/// callout, the presence switch and the nav bar, over the four Air lights.
WidgetbookComponent buildAppGlassGroup() {
  return WidgetbookComponent(
    name: 'AppGlassGroup',
    useCases: [
      _playground(),
      for (final look in [GlassLook.glass, GlassLook.reduceTransparency])
        WidgetbookUseCase(
          name: 'screen-${look.storyName}',
          builder: (context) => _screen(look: look, surfaces: _maxSurfaces),
        ),
      WidgetbookUseCase(
        name: 'screen-hidden-tab',
        builder: (context) => _hiddenTab(),
      ),
    ],
  );
}

const _glass = [
  AppGlass(child: GlassCallout()),
  AppGlass(shape: AppGlassShape.pill, child: GlassLabel()),
  AppGlass(
    shape: AppGlassShape.pill,
    child: GlassLabel(en: 'Home', es: 'Inicio'),
  ),
];

/// A router that keeps its tabs mounted: the visible tab and a hidden one
/// (offstage, with its tickers off) hold three glass surfaces each, six in the
/// group, and the budget counts only the visible three.
Widget _hiddenTab() {
  Widget tab({required bool visible}) => Offstage(
    offstage: !visible,
    child: TickerMode(
      enabled: visible,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: _glass,
      ),
    ),
  );
  return barFrame(
    child: AirLightsBackdrop(
      child: GlassLook.glass.wrap(
        AppGlassGroup(
          child: Stack(children: [tab(visible: false), tab(visible: true)]),
        ),
      ),
    ),
  );
}

Widget _screen({required GlassLook look, required int surfaces}) {
  return barFrame(
    child: AirLightsBackdrop(
      child: look.wrap(
        AppGlassGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: _glass.take(surfaces).toList(),
          ),
        ),
      ),
    ),
  );
}

/// The group has only a child: the knobs pick how many of the three sample
/// surfaces it holds and force the Clay fallback.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final surfaces = context.knobs.int
          .slider(
            label: 'surfaces',
            description: 'A group holds at most three',
            initialValue: _maxSurfaces,
            min: 1,
            max: _maxSurfaces,
            divisions: _maxSurfaces - 1,
          )
          .clamp(1, _maxSurfaces);
      final reduceTransparency = context.knobs.boolean(
        label: 'reduce transparency look',
        description: 'Forces the Clay fallback, as reduce transparency does',
      );
      return _screen(
        look: reduceTransparency
            ? GlassLook.reduceTransparency
            : GlassLook.glass,
        surfaces: surfaces,
      );
    },
  );
}
