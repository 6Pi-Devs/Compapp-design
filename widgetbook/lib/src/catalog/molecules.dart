import 'package:compapp_design_widgetbook/src/catalog/molecules/activity_row_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/app_confirm_dialog_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/app_counter_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/app_empty_state_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/app_nav_bar_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/app_snackbar_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/app_top_bar_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/area_row_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/calendar_legend_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/code_card_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/event_ribbon_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/feature_row_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/item_beacon_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/knock_button_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/member_row_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/plan_row_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/plan_selector_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/presence_switch_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/room_chip_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/room_tile_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/sheet_header_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/shopping_group_header_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/shopping_list_skeleton_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/shopping_row_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/task_row_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/molecules/turn_tile_use_cases.dart';
import 'package:widgetbook/widgetbook.dart';

/// One component per molecule in `components.json`, in manifest order.
List<WidgetbookComponent> buildMolecules() => [
  buildMemberRow(),
  buildItemBeacon(),
  buildRoomTile(),
  buildRoomChip(),
  buildTaskRow(),
  buildEventRibbon(),
  buildTurnTile(),
  buildFeatureRow(),
  buildPlanSelector(),
  buildCalendarLegend(),
  buildAppTopBar(),
  buildAppNavBar(),
  buildSheetHeader(),
  buildAppEmptyState(),
  buildAppSnackbar(),
  buildActivityRow(),
  buildPresenceSwitch(),
  buildKnockButton(),
  buildCodeCard(),
  buildAppConfirmDialog(),
  buildShoppingRow(),
  buildShoppingGroupHeader(),
  buildShoppingListSkeleton(),
  buildAppCounter(),
  buildAreaRow(),
  buildPlanRow(),
];
