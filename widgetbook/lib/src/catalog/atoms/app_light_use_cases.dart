import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The four member lights, in the order of `AppColors.lights`.
enum _MemberLight { rose, azure, amber, teal }

/// Side of an orb in the stories: the largest pebble.
const double _orbSide = AppSizes.pebbleXl;

/// Size of a tile in the stories.
const Size _tileSize = Size(160, 96);

/// One use case per member light, as an orb and as a tile. The light is shown
/// alone: the glow and the ring are what the material adds.
WidgetbookComponent buildAppLight() {
  return WidgetbookComponent(
    name: 'AppLight',
    useCases: [
      _playground(),
      for (final light in _MemberLight.values)
        for (final shape in AppLightShape.values)
          WidgetbookUseCase(
            name: '${light.name}-${shape.name}',
            builder: (context) => _light(context, light, shape),
          ),
    ],
  );
}

Widget _light(
  BuildContext context,
  _MemberLight light,
  AppLightShape shape, {
  Widget? child,
}) {
  final size = switch (shape) {
    AppLightShape.orb => const Size.square(_orbSide),
    AppLightShape.tile => _tileSize,
  };
  return useCaseFrame(
    child: SizedBox.fromSize(
      size: size,
      child: AppLight(
        color: context.appColors.lights[light.index],
        shape: shape,
        child: child,
      ),
    ),
  );
}

/// Every prop of [AppLight]: the member light, the shape and a sample child
/// (an initial in ink).
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final light = context.enumKnob('light', _MemberLight.values);
      final shape = context.enumKnob('shape', AppLightShape.values);
      final child = context.knobs.boolean(
        label: 'child',
        description: 'An initial in ink on the light',
      );
      return _light(
        context,
        light,
        shape,
        child: child ? const _Initial() : null,
      );
    },
  );
}

class _Initial extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        context.sample(en: 'A', es: 'A'),
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: context.appColors.onLight),
      ),
    );
  }
}
