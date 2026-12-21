abstract final class AppSizes {
  /// Smallest hit area of an interactive element (`target.min`). Passes
  /// `androidTapTargetGuideline`.
  static const double minTarget = 48;

  /// Smallest drawn size of an interactive element (`target.min` drawn).
  static const double minDrawn = 44;

  /// Width of a flat border (`elevation.flat`).
  static const double hairline = 1;

  /// Height of a medium button and chip (`size.control-md`).
  static const double controlMd = 44;

  /// Height of a large button and of a text field (`size.control-lg`).
  static const double controlLg = 52;

  /// Icon or spinner beside a medium label (`size.glyph-md`).
  static const double glyphMd = 16;

  /// Icon or spinner beside a large label (`size.glyph-lg`).
  static const double glyphLg = 18;

  /// Icon of a top bar action, such as the bell or a sheet's close
  /// (`size.glyph-action`).
  static const double glyphAction = 20;

  /// Icon of a navigation destination and of the back arrow
  /// (`size.glyph-nav`).
  static const double glyphNav = 22;

  /// Horizontal padding of the plate behind a navigation icon
  /// (`size.nav-plate-padding`).
  static const double navPlatePadding = 14;

  /// Width of the drag handle of a sheet (`size.sheet-handle-width`).
  static const double sheetHandleWidth = 40;

  /// Height of the drag handle of a sheet, drawn as a pill
  /// (`size.sheet-handle-height`).
  static const double sheetHandleHeight = 4;

  /// Widest the isometric illustration of an empty state draws
  /// (`size.illustration-width`). It shrinks to fit a narrower panel.
  static const double illustrationWidth = 300;

  /// Height of the illustration of an empty state at its widest
  /// (`size.illustration-height`).
  static const double illustrationHeight = 150;

  /// Stroke of the dashed outline and of the details of an empty state
  /// illustration, in screen pixels (`size.illustration-stroke`).
  static const double illustrationStroke = 1.6;

  /// Selected, focused and error borders, spinner stroke
  /// (`size.border-emphasis`).
  static const double borderEmphasis = 2;

  /// Ring around a focused field (`size.focus-ring`).
  static const double focusRing = 4;

  /// Ring of a spinner beside a medium label (`size.spinner-md`).
  static const double spinnerMd = 12;

  /// Ring of a spinner beside a large label (`size.spinner-lg`).
  static const double spinnerLg = 13.5;

  /// Dash of a dashed border 1 px wide (`size.dash`). It scales with the
  /// border width.
  static const double dash = 4;

  /// Gap of a dashed border 1 px wide (`size.dash-gap`).
  static const double dashGap = 3;

  /// Width of one code input cell (`size.code-cell-width`).
  static const double codeCellWidth = 56;

  /// Height of one code input cell (`size.code-cell-height`).
  static const double codeCellHeight = 60;

  /// Side of the smallest pebble (`size.pebble-xs`).
  static const double pebbleXs = 28;

  /// Side of a small pebble (`size.pebble-sm`).
  static const double pebbleSm = 36;

  /// Side of a medium pebble (`size.pebble-md`).
  static const double pebbleMd = 44;

  /// Side of a large pebble (`size.pebble-lg`).
  static const double pebbleLg = 56;

  /// Side of the largest pebble (`size.pebble-xl`). Its initials use the
  /// largest Figtree style (`font.pebble-xl`).
  static const double pebbleXl = 72;

  /// Side of a small member orb (`size.orb-sm`), as on the Items and
  /// Calendar artboards.
  static const double orbSm = 32;

  /// Side of a medium member orb (`size.orb-md`).
  static const double orbMd = 48;

  /// Side of the large member orb of the Account header (`size.orb-lg`). Its
  /// initials use `font.orb-lg`.
  static const double orbLg = 88;

  /// Side of the away and admin badges, drawn on a medium pebble and up
  /// (`size.pebble-badge`).
  static const double pebbleBadge = 20;

  /// Glyph inside [pebbleBadge] (`size.pebble-badge-glyph`).
  static const double pebbleBadgeGlyph = 11;

  /// How far a pebble badge hangs outside the pebble
  /// (`size.pebble-badge-offset`).
  static const double pebbleBadgeOffset = 4;

  /// Border of an invited pebble, drawn dashed (`size.border-dashed`).
  static const double borderDashed = 1.5;

  /// Status dot beside a label (`size.dot`).
  static const double dot = 8;

  /// Unread dot, a little larger than [dot] (`size.dot-unread`).
  static const double dotUnread = 10;

  /// Smallest side of a count badge (`size.badge-count`).
  static const double badgeCount = 18;

  /// Horizontal padding of a count badge (`size.badge-count-padding`).
  static const double badgeCountPadding = 5;

  /// Side of a progress ring (`size.ring`). It grows to hold a large label.
  static const double ring = 56;

  /// Stroke of a progress ring, track and arc (`size.ring-stroke`).
  static const double ringStroke = 4;

  /// Height of the freshness bar (`size.freshness-bar`).
  static const double freshnessBar = 4;

  /// Least height of a list row (`size.row`). It grows with its text.
  static const double row = 64;

  /// Least height of a row of room tiles in the room draw
  /// (`size.row-tall`). It grows with its text.
  static const double rowTall = 72;

  /// Side of the round glyph tile of a Clay row: the task tile with its
  /// freshness ring, the kind tile of an event (`size.row-tile`).
  static const double rowTile = 48;

  /// Side of the glyph tile or the breathing ring of an item beacon
  /// (`size.beacon`).
  static const double beacon = 34;

  /// Side of the glyph tile or the busy ring of the liquid timer tile, the
  /// large item beacon (`size.beacon-lg`).
  static const double beaconLg = 40;

  /// Glyph inside the tile of the liquid timer tile (`size.beacon-lg-glyph`).
  static const double beaconLgGlyph = 22;

  /// Least height of the liquid timer tile, so the tiles of a grid row line
  /// up; it grows with its text (`size.item-tile`).
  static const double itemTile = 204;

  /// How far the surface of a liquid fill rises and falls around its level
  /// (`size.liquid-wave-amplitude`).
  static const double liquidWaveAmplitude = 4;

  /// Length of one wave on the surface of a liquid fill
  /// (`size.liquid-wave-length`).
  static const double liquidWaveLength = 84;

  /// Border of a room tile, solid or dashed (`size.border-room`).
  static const double borderRoom = 1.5;

  /// Ink border of an outlined control, the secondary button
  /// (`size.border-control`).
  static const double borderControl = 1.5;

  /// Least height of an event ribbon (`size.ribbon`). It grows with its text.
  static const double ribbon = 28;

  /// Least side of the disc of a day of the month grid: today and the lens of
  /// the selected day (`size.calendar-day`). It grows with its number.
  static const double calendarDay = 38;

  /// Height of the band under the discs of a week of the month grid, where
  /// its markers and ribbons go (`size.calendar-band`).
  static const double calendarBand = 16;

  /// Side of the dot of a one-day event that is not an absence, in the band
  /// of a week of the month grid (`size.calendar-marker`).
  static const double calendarMarker = 6;

  /// Height of a ribbon in the band of a week of the month grid
  /// (`size.calendar-ribbon`). A lane is a ribbon and a [hairline], so two
  /// lanes fit the band.
  static const double calendarRibbon = 7;

  /// Side of the glyph tile of an activity row (`size.activity-tile`).
  static const double activityTile = 40;

  /// Side of the round glyph tile beside the title of the code card
  /// (`size.code-tile`).
  static const double codeTile = 40;

  /// Least height of a type tile of a tap-first picker (`size.type-tile`). It
  /// grows with its text.
  static const double typeTile = 92;

  /// Side of the round glyph plate of a type tile (`size.type-tile-glyph`).
  static const double typeTileGlyph = 40;

  /// Side of the round check badge in the corner of a selectable tile
  /// (`size.selectable-badge`).
  static const double selectableBadge = 22;

  /// Height of one segment of the step progress bar and the gap between
  /// segments; its corner radius is half of it (`size.step-segment`).
  static const double stepSegment = 6;

  /// Side of the round glyph tile of a feature row (`size.feature-tile`).
  static const double featureTile = 40;

  /// Least height of an option card of the plan selector
  /// (`size.plan-option`). It grows with its text.
  static const double planOption = 96;

  /// Height of the Glass presence switch, which grows with its text, and side
  /// of the round knock button beside it (`size.presence-switch`).
  static const double presenceSwitch = 60;

  /// Height of a tab of the floating nav bar and of its active pill
  /// (`size.nav-tab`).
  static const double navTab = 56;

  /// Padding of the Glass of the floating nav bar around its tabs
  /// (`size.nav-inset`).
  static const double navInset = 6;

  /// Side of a floating round button, such as back or add
  /// (`size.float-button`).
  static const double floatButton = 48;

  /// Side of the ring the knock button shows in place of its glyph while it
  /// waits (`size.knock-ring`).
  static const double knockRing = 24;

  /// Widest a dialog grows on a tablet or in landscape
  /// (`size.dialog-max-width`).
  static const double dialogMaxWidth = 560;

  /// Stroke of the dashed outline of the house loader (`size.wire-stroke`).
  static const double wireStroke = 1.2;

  /// Dash of the outline of the house loader (`size.wire-dash`).
  static const double wireDash = 5;

  /// Gap of the outline of the house loader (`size.wire-dash-gap`).
  static const double wireDashGap = 5;

  /// Widest the house of the house loader draws
  /// (`size.house-loader-width`). It shrinks to fit a narrower column.
  static const double houseLoaderWidth = 344;

  /// Blur sigma of the glow under the house loader
  /// (`size.house-shadow-blur`).
  static const double houseShadowBlur = 14;

  /// White edge of every face and floor of the Glasshouse, at the scale of
  /// the artboard (`size.house-edge`). It scales with the house.
  static const double houseEdge = 0.7;

  /// Least width of the Glass callout of a selected room of the Glasshouse
  /// (`size.callout-width`). It grows with its content up to the width of the
  /// house.
  static const double calloutWidth = 188;

  /// Iris outline of the floor of the selected room of the Glasshouse, at the
  /// scale of the artboard (`size.house-outline`). It scales with the house.
  static const double houseOutline = 2.4;

  /// Diameter of a task bubble that has just started waiting
  /// (`size.bubble-min`).
  static const double bubbleMin = 120;

  /// Diameter of a task bubble that has waited two weeks or more
  /// (`size.bubble-max`).
  static const double bubbleMax = 190;

  /// Every token by its JSON name, checked by the parity test.
  static const Map<String, double> values = {
    'target.min': minTarget,
    'target.min.drawn': minDrawn,
    'elevation.flat.width': hairline,
    'size.control-md': controlMd,
    'size.control-lg': controlLg,
    'size.glyph-md': glyphMd,
    'size.glyph-lg': glyphLg,
    'size.glyph-action': glyphAction,
    'size.glyph-nav': glyphNav,
    'size.nav-plate-padding': navPlatePadding,
    'size.sheet-handle-width': sheetHandleWidth,
    'size.sheet-handle-height': sheetHandleHeight,
    'size.illustration-width': illustrationWidth,
    'size.illustration-height': illustrationHeight,
    'size.illustration-stroke': illustrationStroke,
    'size.border-emphasis': borderEmphasis,
    'size.focus-ring': focusRing,
    'size.spinner-md': spinnerMd,
    'size.spinner-lg': spinnerLg,
    'size.dash': dash,
    'size.dash-gap': dashGap,
    'size.code-cell-width': codeCellWidth,
    'size.code-cell-height': codeCellHeight,
    'size.pebble-xs': pebbleXs,
    'size.pebble-sm': pebbleSm,
    'size.pebble-md': pebbleMd,
    'size.pebble-lg': pebbleLg,
    'size.pebble-xl': pebbleXl,
    'size.orb-sm': orbSm,
    'size.orb-md': orbMd,
    'size.orb-lg': orbLg,
    'size.pebble-badge': pebbleBadge,
    'size.pebble-badge-glyph': pebbleBadgeGlyph,
    'size.pebble-badge-offset': pebbleBadgeOffset,
    'size.border-dashed': borderDashed,
    'size.dot': dot,
    'size.dot-unread': dotUnread,
    'size.badge-count': badgeCount,
    'size.badge-count-padding': badgeCountPadding,
    'size.ring': ring,
    'size.ring-stroke': ringStroke,
    'size.freshness-bar': freshnessBar,
    'size.row': row,
    'size.row-tall': rowTall,
    'size.row-tile': rowTile,
    'size.beacon': beacon,
    'size.beacon-lg': beaconLg,
    'size.beacon-lg-glyph': beaconLgGlyph,
    'size.item-tile': itemTile,
    'size.liquid-wave-amplitude': liquidWaveAmplitude,
    'size.liquid-wave-length': liquidWaveLength,
    'size.border-room': borderRoom,
    'size.border-control': borderControl,
    'size.ribbon': ribbon,
    'size.calendar-day': calendarDay,
    'size.calendar-band': calendarBand,
    'size.calendar-marker': calendarMarker,
    'size.calendar-ribbon': calendarRibbon,
    'size.activity-tile': activityTile,
    'size.code-tile': codeTile,
    'size.type-tile': typeTile,
    'size.type-tile-glyph': typeTileGlyph,
    'size.selectable-badge': selectableBadge,
    'size.step-segment': stepSegment,
    'size.feature-tile': featureTile,
    'size.plan-option': planOption,
    'size.presence-switch': presenceSwitch,
    'size.nav-tab': navTab,
    'size.nav-inset': navInset,
    'size.float-button': floatButton,
    'size.knock-ring': knockRing,
    'size.dialog-max-width': dialogMaxWidth,
    'size.wire-stroke': wireStroke,
    'size.wire-dash': wireDash,
    'size.wire-dash-gap': wireDashGap,
    'size.house-loader-width': houseLoaderWidth,
    'size.house-shadow-blur': houseShadowBlur,
    'size.house-edge': houseEdge,
    'size.callout-width': calloutWidth,
    'size.house-outline': houseOutline,
    'size.bubble-min': bubbleMin,
    'size.bubble-max': bubbleMax,
  };
}
