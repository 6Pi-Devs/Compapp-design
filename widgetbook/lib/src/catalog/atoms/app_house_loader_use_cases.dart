import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The frozen loop (tickers off, so the dashes and the band stand at their
/// first frame) and the reduce motion fallback (a static outline, no band).
/// The playground runs the real motion.
WidgetbookComponent buildAppHouseLoader() {
  return WidgetbookComponent(
    name: 'AppHouseLoader',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'house-frozen',
        builder: (context) =>
            TickerMode(enabled: false, child: _loader(_label(context))),
      ),
      WidgetbookUseCase(
        name: 'house-reduced',
        builder: (context) => AppAccessibilityScope(
          reduceMotion: true,
          child: _loader(_label(context)),
        ),
      ),
    ],
  );
}

String _label(BuildContext context) =>
    context.sample(en: 'Loading your home…', es: 'Cargando tu hogar…');

/// The loader in a column of [barStoryWidth], so the house shrinks to the
/// width of a golden scenario.
Widget _loader(String label) {
  return barFrame(child: AppHouseLoader(label: label));
}

/// Every prop of [AppHouseLoader]: its label.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) => _loader(
      context.textKnob(
        'label',
        _label(context),
        description: 'What is loading: shown under the house and announced',
      ),
    ),
  );
}
