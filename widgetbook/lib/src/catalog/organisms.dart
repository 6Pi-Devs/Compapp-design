import 'package:compapp_design_widgetbook/src/catalog/organisms/activity_list_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/area_overview_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/calendar_month_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/calendar_strip_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/glasshouse_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/item_sheet_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/presence_panel_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/room_draw_board_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/room_editor_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/shopping_add_field_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/suggested_plan_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/task_bubbles_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/organisms/task_composer_use_cases.dart';
import 'package:widgetbook/widgetbook.dart';

/// One component per organism in `components.json`, in manifest order.
List<WidgetbookComponent> buildOrganisms() => [
  buildActivityList(),
  buildPresencePanel(),
  buildCalendarStrip(),
  buildCalendarMonth(),
  buildTaskComposer(),
  buildGlasshouse(),
  buildItemSheet(),
  buildRoomEditor(),
  buildRoomDrawBoard(),
  buildTaskBubbles(),
  buildShoppingAddField(),
  buildAreaOverview(),
  buildSuggestedPlan(),
];
