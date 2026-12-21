import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:widgetbook/widgetbook.dart';

/// The heading over the bought entries of the shopping list, on the page.
WidgetbookComponent buildShoppingGroupHeader() {
  return WidgetbookComponent(
    name: 'ShoppingGroupHeader',
    useCases: [
      _playground(),
      WidgetbookUseCase(
        name: 'default-default',
        builder: (context) => barFrame(
          child: ShoppingGroupHeader(
            title: context.sample(en: 'Bought', es: 'Comprado'),
          ),
        ),
      ),
    ],
  );
}

/// The title as a knob.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final sample = context.sample(en: 'Bought', es: 'Comprado');
      final typed = context.textKnob(
        'title',
        sample,
        description: 'Must not be empty: an empty one falls back to the sample',
      );
      return barFrame(
        child: ShoppingGroupHeader(title: typed.isEmpty ? sample : typed),
      );
    },
  );
}
