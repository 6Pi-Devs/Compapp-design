import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The size each shape stands in for on the Dashboard · loading artboard: a
/// line of the greeting, a row (the presence switch) and a tile.
Size _sizeOf(AppSkeletonShape shape) => switch (shape) {
  AppSkeletonShape.pill => const Size(190, 26),
  AppSkeletonShape.row => const Size(barStoryWidth, AppSizes.row),
  AppSkeletonShape.tile => const Size(148, 148),
};

/// Bounds of the playground sliders.
const double _minSide = AppSizes.dot;
const double _maxHeight = 200;

/// One use case per shape: the shimmer frozen at its first frame (tickers
/// off) and the reduce motion fallback, a fixed fill. The playground runs the
/// real shimmer.
WidgetbookComponent buildAppSkeleton() {
  return WidgetbookComponent(
    name: 'AppSkeleton',
    useCases: [
      _playground(),
      for (final shape in AppSkeletonShape.values) ...[
        WidgetbookUseCase(
          name: '${shape.name}-shimmer',
          builder: (context) =>
              TickerMode(enabled: false, child: _block(shape, _sizeOf(shape))),
        ),
        WidgetbookUseCase(
          name: '${shape.name}-reduced',
          builder: (context) => AppAccessibilityScope(
            reduceMotion: true,
            child: _block(shape, _sizeOf(shape)),
          ),
        ),
      ],
    ],
  );
}

Widget _block(AppSkeletonShape shape, Size size, {bool fillsWidth = false}) {
  return useCaseFrame(
    child: SizedBox(
      width: size.width,
      child: AppSkeleton(
        shape: shape,
        height: size.height,
        width: fillsWidth ? null : size.width,
      ),
    ),
  );
}

/// Every prop of [AppSkeleton]: its shape, height and width, or no width so
/// it fills the column.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final shape = context.enumKnob(
        'shape',
        AppSkeletonShape.values,
        description: 'The corner radius: pill, row (26) or tile (32)',
      );
      final initial = _sizeOf(AppSkeletonShape.pill);
      final height = context.knobs.double
          .slider(
            label: 'height',
            initialValue: initial.height,
            min: _minSide,
            max: _maxHeight,
          )
          .clamp(_minSide, _maxHeight);
      final width = context.knobs.double
          .slider(
            label: 'width',
            initialValue: initial.width,
            min: _minSide,
            max: barStoryWidth,
          )
          .clamp(_minSide, barStoryWidth);
      final fillsWidth = context.knobs.boolean(
        label: 'fills width',
        description: 'No width: the block takes the width of its column',
      );
      return _block(
        shape,
        Size(fillsWidth ? barStoryWidth : width, height),
        fillsWidth: fillsWidth,
      );
    },
  );
}
