import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_glass_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/use_case_paths.dart';
import 'package:compapp_design_widgetbook/src/support/air_lights_backdrop.dart';
import 'package:compapp_design_widgetbook/src/support/localized_sample.dart';
import 'package:compapp_design_widgetbook/src/support/playground_knobs.dart';
import 'package:compapp_design_widgetbook/src/support/story_support.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// One use case per title, a short one and a long one that has to wrap, and the
/// Clay the sheet becomes with reduce transparency. The header sits on a
/// stand-in for the Glass sheet that owns the surface, over the Air lights.
WidgetbookComponent buildSheetHeader() {
  return WidgetbookComponent(
    name: 'SheetHeader',
    useCases: [
      _playground(),
      for (final (state, long, look) in const [
        ('default', false, GlassLook.glass),
        ('long-title', true, GlassLook.glass),
        ('reduce-transparency', false, GlassLook.reduceTransparency),
      ])
        WidgetbookUseCase(
          name: 'default-$state',
          builder: (context) => barFrame(
            child: _sheet(
              look: look,
              SheetHeader(
                title: long
                    ? context.sample(
                        en:
                            'Ask Carlos to free the washing machine before '
                            'the evening?',
                        es:
                            '¿Pedirle a Carlos que libere la lavadora antes '
                            'de la noche?',
                      )
                    : context.sample(
                        en: 'Ask Carlos to free the washer?',
                        es: '¿Pedirle a Carlos que libere la lavadora?',
                      ),
                onClose: _noop,
                closeLabel: context.sample(en: 'Close', es: 'Cerrar'),
              ),
            ),
          ),
        ),
    ],
  );
}

void _noop() {}

/// The Glass sheet around the header (radius.sheet, 36), over the four Air
/// lights, as the sheet that owns the surface draws it.
Widget _sheet(Widget child, {GlassLook look = GlassLook.glass}) {
  return AirLightsBackdrop(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: look.wrap(AppGlass(shape: AppGlassShape.sheet, child: child)),
  );
}

/// The close button asserts a spoken label, so a hand-edited empty one falls
/// back.
String _nonEmpty(String value, String fallback) =>
    value.isEmpty ? fallback : value;

/// Every prop of [SheetHeader] as a knob. `onClose` is plumbing the story
/// owns, and the title node is a "focused look" knob: the ring itself also
/// needs keyboard highlight.
WidgetbookUseCase _playground() {
  return WidgetbookUseCase(
    name: playgroundUseCaseName,
    builder: (context) {
      final title = context.textKnob(
        'title',
        context.sample(
          en: 'Ask Carlos to free the washer?',
          es: '¿Pedirle a Carlos que libere la lavadora?',
        ),
      );
      final closeSample = context.sample(en: 'Close', es: 'Cerrar');
      final closeLabel = _nonEmpty(
        context.textKnob(
          'closeLabel',
          closeSample,
          description:
              'Spoken name of the close button. An empty text falls '
              'back to the sample',
        ),
        closeSample,
      );

      final focused = context.knobs.boolean(
        label: 'focused look',
        description:
            'Gives the title a focus node that reports focus. The ring '
            'shows for keyboard users only',
      );

      final namesRoute = context.knobs.boolean(
        label: 'namesRoute',
        description: 'The title names the route that shows the sheet',
      );

      Widget header(FocusNode? node) => SheetHeader(
        namesRoute: namesRoute,
        title: title,
        onClose: _noop,
        closeLabel: closeLabel,
        titleFocusNode: node,
      );

      return useCaseFrame(
        child: _sheet(
          focused
              ? FocusedNodeHost(builder: (context, node) => header(node))
              : header(null),
        ),
      );
    },
  );
}
