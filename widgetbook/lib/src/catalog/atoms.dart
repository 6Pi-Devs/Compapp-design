import 'package:compapp_design_widgetbook/src/catalog/atoms/app_air_background_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_badge_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_button_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_chip_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_clay_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_code_input_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_content_swap_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_freshness_bar_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_glass_group_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_glass_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_house_loader_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_icon_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_light_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_liquid_fill_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_list_transition_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_pebble_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_progress_ring_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_reveal_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_selectable_tile_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_skeleton_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_status_dot_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_step_progress_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_switch_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_text_field_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_tick_use_cases.dart';
import 'package:compapp_design_widgetbook/src/catalog/atoms/app_type_tile_use_cases.dart';
import 'package:widgetbook/widgetbook.dart';

/// One component per atom in `components.json`, in manifest order.
List<WidgetbookComponent> buildAtoms() => [
  buildAppButton(),
  buildAppIcon(),
  buildAppChip(),
  buildAppSwitch(),
  buildAppTextField(),
  buildAppCodeInput(),
  buildAppPebble(),
  buildAppStatusDot(),
  buildAppBadge(),
  buildAppProgressRing(),
  buildAppFreshnessBar(),
  buildAppAirBackground(),
  buildAppClay(),
  buildAppLight(),
  buildAppGlass(),
  buildAppGlassGroup(),
  buildAppLiquidFill(),
  buildAppHouseLoader(),
  buildAppSkeleton(),
  buildAppTypeTile(),
  buildAppTick(),
  buildAppStepProgress(),
  buildAppSelectableTile(),
  buildAppListTransition(),
  buildAppContentSwap(),
  buildAppReveal(),
];
