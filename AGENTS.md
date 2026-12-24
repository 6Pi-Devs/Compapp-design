# AGENTS.md

Rules for anyone writing code in this repo, human or AI agent. Read this before changing anything. Humans onboarding should start with [README.md](README.md).

## Mission and golden rules

`compapp_design` is the design system of [Compapp](https://github.com/6Pi-Devs/Compapp-app): design tokens, a Material 3 theme and reusable widgets, organized by atomic design and cataloged in Widgetbook. The look is **Design 2.0 · Glasshouse**, defined in the [Claude Design canvas](https://claude.ai/artifact/XRN3NJsKyxv3FgVhGgFPpo) (see [Design direction](#design-direction)). The app consumes this package as a git dependency pinned to a release tag. Work is tracked in [Compapp-app#225](https://github.com/6Pi-Devs/Compapp-app/issues/225).

1. **Compose down, never up.** `tokens, models <- foundation <- atoms <- molecules <- organisms <- templates`. See [Import rules](#import-rules).
2. **Components are pure presentation.** Props are plain data and callbacks. No app or feature types, no repositories, cubits, use cases, `GetIt` or l10n delegates.
3. **Every visible string is a prop.** The app owns localization and passes strings in. Stories pass English and Spanish samples.
4. **Colors, sizes and motion come from tokens.** No `Color(0x...)` outside `lib/src/tokens/`, no magic numbers.
5. **Every interactive widget takes a required `semanticLabel`**, unless it renders a visible text label passed in as a prop (that label names it). Icon-only widgets always require it.
6. **The manifest is the contract.** A widget that is not in `components.json` does not exist. Add its entry in the same commit.
7. **Tokens have one source of truth**: `tokens/compapp.tokens.json`. The Dart tokens are hand-written and a parity test keeps them equal.
8. **Everything is in English**, including code, comments, docs, commits and PRs.
9. **Tests ship with the code** in the same commit.
10. **Never commit generated code** (`*.g.dart`, Widgetbook builds).

## Design direction

The official design of Compapp is **Design 2.0 · Glasshouse**, approved on 2026-12-04 in [Compapp-app#225](https://github.com/6Pi-Devs/Compapp-app/issues/225). The home is a glass model lit from inside by the people in it: each flatmate is a light, rooms glow where someone is, items fill with liquid while they run, chores swell while they wait.

### Sources

| Page of the [canvas](https://claude.ai/artifact/XRN3NJsKyxv3FgVhGgFPpo) | Use it for |
|------|------------|
| [Official · Design 2.0 Glasshouse](https://claude.ai/artifact/XRN3NJsKyxv3FgVhGgFPpo#page-g2) | The screens: Dashboard, Dashboard · loading, Items, Items · empty, Tasks, Calendar, Onboarding, Account |
| [Official · 2.0 system & feasibility](https://claude.ai/artifact/XRN3NJsKyxv3FgVhGgFPpo#page-g2sys) | Tokens, the computed contrast table, type, shape and material, the motion spec, the feasibility of the signature widgets and the rollout |
| Design system | The v1 component boards (Foundations, Atoms, Molecules, Organisms, Contracts). The Contracts board still defines the props, states and keys of the existing components (the manifest `notes` call it "the board"); their look comes from the two official pages |
| Superseded · Redesign key screens (Lived-in), Archived · Previous direction (v1) | Archive. Nothing is implemented from them |

The backlog, in rollout order (tokens and materials, then liquid tiles, code card, nav and calendar ribbons, then the Glasshouse behind a flag, then task bubbles, Air shader, night theme and glass tier 2), is in [Compapp-app#225](https://github.com/6Pi-Devs/Compapp-app/issues/225). A screen with no artboard follows these rules and the nearest artboard, and its issue says so.

### Materials

Every surface is one of four materials. A reviewer checks each new or re-skinned surface against this list.

- **Air** is the ground (`AppAirBackground`, `color.air` and the four mesh lights, which drift in one shader draw and lean towards the tint of the daypart the app passes; still under reduce motion). Only `ink` and `ink-muted` text sits on it directly; anything else people read goes on Clay. The one exception is the display numeral in `iris` (see `color.iris` under [Token to Flutter target](#token-to-flutter-target)).
- **Glass** is for what floats: the nav bar, callouts, the presence switch and sheets. At most three glass surfaces per screen, none inside a scrolling list, a blur sigma of 22 or less, and never body text over busy content. Under reduce transparency or high contrast it becomes Clay (see [Accessibility settings](#accessibility-settings)). Each screen puts its glass under one `AppGlassGroup`, so the surfaces share one backdrop read; debug builds fail on a fourth visible surface in one group (a surface under a disabled `TickerMode`, such as a hidden tab, is not counted).
- **Clay** (`color.clay`, opaque) is for anything people read or scan in a list: rows, cards, forms.
- **Light**: people and running things emit colour (the member lights, iris, ember, mint). A glow in that colour replaces the neutral drop shadow; a new component adds no grey shadow.
- **Ember and mint** (late or waiting, free or done) always come with a word or an icon, never colour alone.

### Motion

The durations, curves and springs are the `motion.*` and `spring.*` tokens ([Tokens](#tokens)); these rules decide which one a change uses.

- Anything a finger moves (press, drag, toggle, a sheet following the finger) runs on a spring through `SpringMotion.animateTo`.
- Colour and opacity changes use a short eased duration, not a spring.
- Ambient life (float, the Air drift, the liquid wave, the breathing "in use") is a slow loop.
- One orchestrated moment per screen at most: a second entrance sequence on the same screen is a review finding.
- Nothing loops faster than 2 seconds per cycle. The loading indicators are the one exception, with their own tokens from the motion spec (`motion.spin`, `loading-dash`, `shimmer`), and they stop once the content arrives.
- Every motion has a reduced-motion equivalent taken from its token (`<name>Reduced`, `AppSpring.reduced`), as the Motion row of [Components](#rules) requires.

### Rollout status

Done on `main`: the palette (light and night), the Unbounded and Figtree type scale, the radii, glow shadows and sizes, the motion and spring tokens, the accessibility plumbing (`AccessibilityPreferences`, `AppAccessibilityScope`), `AppAirBackground` with its drift and daypart tint ([#78](https://github.com/6Pi-Devs/Compapp-design/issues/78): `shaders/air.frag` at 15 fps behind the still mesh, its frame time on devices tracked by [Compapp-app#380](https://github.com/6Pi-Devs/Compapp-app/issues/380)), the Glass, Clay and Light materials (`AppGlass` and `AppGlassGroup`, painted by `GlassSurface`, with the tier 2 lens shader on Impeller ([#80](https://github.com/6Pi-Devs/Compapp-design/issues/80)); `AppClay`, `AppLight`, painted by `ClayDecoration` and `LightDecoration`), `CompappTheme` with its component themes, which give the Material widgets the app uses without a wrapper the Glasshouse look, and the member lights and signals ([#59](https://github.com/6Pi-Devs/Compapp-design/issues/59)): `AppPebble` is a member orb painted with Light, `AppStatusDot`, `AppBadge`, `AppFreshnessBar` and `AppProgressRing` follow the mint, ember and iris signals, and `AppIcons` has the glyphs of the artboards, and the liquid fill ([#63](https://github.com/6Pi-Devs/Compapp-design/issues/63)): `AppLiquidFill`, drawn by `LiquidFillPainter`, rises, idles as a wave and drains, and the liquid timer tile ([#64](https://github.com/6Pi-Devs/Compapp-design/issues/64)) composes it: the large `ItemBeacon` is a tile of the item grid, free on Clay, the person's own on iris with an iris-deep liquid, someone else's on Clay with a liquid in their light, overdue on ember-soft with a wiggle, and an untracked item a row under the grid (Glass outside a scroll view, else Clay), and the loading state ([#69](https://github.com/6Pi-Devs/Compapp-design/issues/69)): `AppHouseLoader` draws the house as an isometric wireframe with marching dashes and a scan band, and `AppSkeleton` blocks shimmer in place of the content, and the static layer of the Glasshouse ([#72](https://github.com/6Pi-Devs/Compapp-design/issues/72)): `Glasshouse` draws the plan of the home as glass walls, floors and furniture, recorded once into a picture, and its animated layer ([#73](https://github.com/6Pi-Devs/Compapp-design/issues/73)): the people at home as floating orbs over pools of their light, running items as beacons, and the windows of a room that glows lit, and its selection ([#74](https://github.com/6Pi-Devs/Compapp-design/issues/74)): a tap on the house or on a room chip selects a room, outlined on its floor and with a Glass callout, and the house collapses to the chips under a row of orbs when it is crowded, on large text or on a short screen. The controls ([#58](https://github.com/6Pi-Devs/Compapp-design/issues/58)) are re-skinned too: `AppButton` (the glow of primary, a glass variant and round `AppButton.icon`), `AppChip` and `AppSwitch` (its thumb on `spring.toggle`) react to a press with `PressFeedback`, and `AppTextField` and `AppCodeInput` sit on Clay. The reading rows ([#60](https://github.com/6Pi-Devs/Compapp-design/issues/60)) are on Clay: `MemberRow`, `ActivityRow`, `TaskRow` (its freshness now a ring around its tile) and `EventRibbon` with a `caption` (the event tile of a list) are Clay rows alone in a list and flat inside a Clay group (`ClayRowSurface`, `ClayGroupScope`), and `RoomChip` is the room chip under the house, Clay at rest and iris when selected. The floating chrome ([#61](https://github.com/6Pi-Devs/Compapp-design/issues/61)) is moving onto Glass: `PresenceSwitch` is a Glass track with an iris thumb on `spring.toggle` (a light haptic on change), and `KnockButton` a round Glass button beside it; `AppTopBar` sits on Air with round Glass buttons (a home greeting with a caption, a new tab bar and a pushed bar with the back button beside its Display title and a text action or up to two round actions), and `SheetHeader` reads on the Glass sheet; `AppSnackbar` is a floating Glass pill with a mint-ink check, and `AppConfirmDialog` a Clay dialog with pill actions. The personal code card ([#65](https://github.com/6Pi-Devs/Compapp-design/issues/65)) is holographic: `CodeCard` lays its title, hint, code plate and pills on a foil whose sheen sweeps on `motion.sheen`, or stands where the app's `sheenPosition` says (the app may drive it from the gyroscope; the package reads no sensor), with no sheen under reduce motion. The organisms ([#62](https://github.com/6Pi-Devs/Compapp-design/issues/62)) are following: `TaskComposer` is a Glass form (radius 32) with its question as the title, iris-soft suggestion pills and the primary pill, `ActivityList` and `PresencePanel` put their rows in Clay cards under Title headings, and the panel leads with the count of the members at home as the iris numeral beside their orbs, its `KnockButton` on Clay (`floating: false`) so a panel that scrolls adds no glass. `ItemSheet` is a Glass sheet (radius 36, Clay fallback) with the person on a Clay card, `RoomEditor`, `RoomDrawBoard` and `CalendarStrip` are Clay groups, and the editor's actions are secondary pills under Title headings. The month grid ([#67](https://github.com/6Pi-Devs/Compapp-design/issues/67)) is a Clay card: `CalendarMonth` draws each day as a disc over the band of its week, today an iris disc and the selected day the lens (clay ringed in iris), with the ribbons of its events in the band of each week ([#68](https://github.com/6Pi-Devs/Compapp-design/issues/68): an absence in the light of the member away, any other kind in its kind's fill, a one-day event as a dot, flat ends where a range goes on past the week), under the name of the month and its two round Glass buttons. The templates follow: `AppSheet` is a Glass sheet (radius 36, Clay fallback), and `AppFormPage` and `AppHomeShell` paint Air once behind a transparent `Scaffold`, the form's fields on one Clay card and its submit button a pinned primary pill on the Air. The nav ([#66](https://github.com/6Pi-Devs/Compapp-design/issues/66)) floats: `AppNavBar` is a Glass bar whose selected tab is an iris pill that slides and widens under the new tab on `spring.glide`, and `AppHomeShell` lays it over the body, which scrolls behind it, gives the body the bar's height as its bottom padding, fades the body in on a tab change and holds the screen's `AppGlassGroup`, the nav bar one of its three surfaces. The count of `PresencePanel` moved into its Clay card: iris does not keep 4.5:1 over every Air light or on a Glass sheet at night. The empty state ([#70](https://github.com/6Pi-Devs/Compapp-design/issues/70)) is a Glass panel (radius 36) with a small static isometric scene of what is missing (`AppEmptyIllustration`: items, tasks, calendar, activity, rooms) over its title, body and action, and Clay (`floating: false`) where it stands in for the content of a list or a card, as in `ActivityList`. `AppTypeTile` is the Clay type tile of the tap-first pickers under it ("What are you adding?"), `AppSelectableTile` the tile of a multi-choice picker (a dashed outline unselected, an iris border and a check badge selected) and `AppStepProgress` the row of segments that shows the step of a flow. The task bubbles ([Compapp-app#311](https://github.com/6Pi-Devs/Compapp-app/issues/311)) are done: `TaskBubbles` packs up to five ember-soft bubbles with an ember-edge rim, sized by the days each task has waited, and a tap on one reports the task and leaves it in place; from text scale 1.5 it tells the app to show the plain list. The shopping list ([Compapp-app#403](https://github.com/6Pi-Devs/Compapp-app/issues/403)) has its components: `AppTick` is a round tick (an outline ring on Clay, iris with a check when ticked, a spinner while busy), `ShoppingRow` a Clay row with the tick, the name, the quantity, who added it and a round delete button with the new `trash` glyph, removed by a calm swipe too and one node with a delete action for screen readers, `ShoppingGroupHeader` the Title heading over the bought entries, `ShoppingAddField` the inline form that adds an entry (a name field, an optional quantity field and the add button, plain Clay fields and a primary pill on the Air, the quantity under the name from text scale 1.3), `ShoppingListSkeleton` the loading page (`AppSkeleton` blocks for the form over Clay rows shaped like `ShoppingRow`), and the empty list is `AppEmptyState` with the items scene and the words of the list. The transitions of a change ([Compapp-app#609](https://github.com/6Pi-Devs/Compapp-app/issues/609)) are done: `AppListTransition` for the rows of a list, `AppContentSwap` for a skeleton that gives way to its content and `AppReveal` for a block that appears inside a page. Every other component already reads the Glasshouse colours and type through the tokens, but keeps the v1 shapes, surfaces and motion until its issue lands:

| Still in the v1 look | Re-skinned by |
|----------------------|---------------|
| No component but `AppButton` (its glass variant), `PresenceSwitch`, `KnockButton`, `AppTopBar`, `AppNavBar`, `AppSnackbar`, `TaskComposer`, `ItemSheet`, `AppSheet`, `AppEmptyState` and the untracked row of `ItemBeacon` paints Glass yet, and none but `AppPebble`, `AppTextField`, `AppCodeInput`, the rows of #60, `RoomChip`, `AppTypeTile`, `AppTick`, `ShoppingRow`, `ShoppingAddField`, `ShoppingListSkeleton`, `AreaRow`, `PlanRow`, `AppConfirmDialog`, the cards of `ActivityList`, `AreaOverview`, `SuggestedPlan`, `PresencePanel`, `RoomEditor`, `RoomDrawBoard`, `CalendarStrip` and `CalendarMonth` and the tile of `ItemBeacon` paints Clay or Light: they still use the neutral `AppShadows.sheet` | The re-skins below |
| `CalendarLegend` | No issue yet: it is not named in the backlog of [Compapp-app#225](https://github.com/6Pi-Devs/Compapp-app/issues/225) |
| `RoomTile`, the last v1 piece: the tiles of `RoomDrawBoard`. `FloorplanMap`, its other reader, is gone ([#75](https://github.com/6Pi-Devs/Compapp-design/issues/75)): the Glasshouse organisms and `RoomChip` draw the home | No issue yet: the room draw is not named in the backlog of [Compapp-app#225](https://github.com/6Pi-Devs/Compapp-app/issues/225) |

When an issue lands, its row leaves this table in the same PR.

## Commands

| Task | Command |
|------|---------|
| Install | `flutter pub get` |
| Format | `dart format $(git ls-files '*.dart')` |
| Format check (as CI) | `dart format --output=none --set-exit-if-changed $(git ls-files '*.dart')` |
| Analyze (must be clean) | `flutter analyze --fatal-infos` |
| Test | `flutter test --coverage` |
| Fix constructor shorthand | `dart fix --apply` |

The Widgetbook catalog is its own Flutter package in `widgetbook/`. Run these from that folder:

| Task | Command |
|------|---------|
| Install | `flutter pub get` |
| Run the catalog | `flutter run -d chrome` |
| Build check (CI does this, no deploy) | `flutter build web` |
| Build as published (served under `/Compapp-design/`) | `flutter build web --release --base-href /Compapp-design/` (in Git Bash on Windows prefix it with `MSYS_NO_PATHCONV=1`) |
| Analyze (must be clean) | `flutter analyze --fatal-infos` |
| Test (use case contract, goldens, semantics) | `flutter test` |
| Add or update a golden | Push and let CI render it, see [Golden tooling](#golden-tooling). `--update-goldens` refuses to write CI goldens off Linux |
| Add local platform goldens (never committed) | `flutter test --dart-define=PLATFORM_GOLDENS=true --update-goldens` (the CI variant refuses to write and reports it, which is expected) |

The root `flutter analyze` and `flutter test` skip `widgetbook/`, so run both packages before you push. `widgetbook/pubspec.lock` is committed: whenever the root dependencies change, run `flutter pub get` in `widgetbook/` and commit its lock, or `--enforce-lockfile` fails in CI.

## Architecture

```
lib/
  compapp_design.dart     barrel: the only import an app needs
  src/
    tokens/               AppColors, AppSpacing, AppRadius, AppShadows, AppMotion (with AppSpring, ReducedMotion), AppMaterials, AppSizes, AppStateLayers, AppOpacity, AppProgress, AppDecor, AppTypography (AppPalette is internal)
    theme/                CompappTheme.light / dark, with the internal ControlThemes and SurfaceThemes
    models/               view models and shared enums (MemberView, RoomView, AppIcons)
    foundation/           internal building blocks shared by components, not components: the accessibility reader, spring and press motion, the materials (Glass, its tier and lens, Clay, Light), the Air and Glasshouse painters, the isometric and circle packing math, the calendar lanes and band painter, the empty illustrations and the equal-width and focus layout helpers, the focus ring and halo and the text scale. Read the folder for the list, see [Foundation](#foundation)
    accessibility/        AppAccessibilityScope: public, the app feeds the accessibility settings Flutter does not report
    atoms/                single-purpose controls (AppButton, AppPebble, AppChip)
    molecules/            atoms composed into a unit (MemberRow, RoomTile)
    organisms/            sections made of molecules (Glasshouse, PresencePanel)
    templates/            page scaffolds with slots and plain data, no data access and no routing (AppSheet, AppFormPage, AppHomeShell)
tokens/compapp.tokens.json   source of truth for every token (DTCG-style JSON)
shaders/                    fragment shaders bundled with the package (air.frag, the drifting Air; glass_lens.frag, the tier 2 lens of Glass)
components.json             machine-readable component manifest
widgetbook/                 catalog app (path dependency on this package)
tool/                       repo tooling such as next_version.dart, not part of the package API
fonts/                      bundled Unbounded and Figtree (variable fonts), with OFL licenses
```

### Import rules

| Level | May import | Must not import |
|-------|------------|-----------------|
| `tokens` | Flutter `painting` types and the `material_ui` types (`ThemeData`, `ColorScheme`) | everything else in `src/` |
| `models` | Dart SDK, Flutter `painting` and `foundation` types (`@immutable`), other `models` | `tokens` and everything above |
| `theme` | `tokens` | atoms and above |
| `foundation` | `tokens`, `models`, other `foundation` files | atoms and above, `theme`, `accessibility` |
| `accessibility` | `foundation` (`AccessibilityOverrides`) | everything else in `src/` |
| `atoms` | `tokens`, `models`, `foundation`, and `AppIcon` (the only atom an atom may use, so a button can show an icon) | every other atom, molecules and above |
| `molecules` | `tokens`, `models`, `foundation`, `atoms` | other molecules, organisms and above |
| `organisms` | `tokens`, `models`, `foundation`, `atoms`, `molecules` | other organisms, templates |
| `templates` | `tokens`, `models`, `foundation`, `atoms`, `molecules`, `organisms` | other templates, app or feature code |
| all levels | Flutter, `material_ui`, Dart SDK, `path_parsing`, `package:compapp_design/...` | `flutter_bloc`, `get_it`, `dio`, `go_router`, l10n delegates, anything from Compapp-app |

`BuildContext` is read only for `Theme`, `IconTheme`, `MediaQuery` and `Directionality`. View models (`MemberView`, `RoomView`) and shared enums (`AppIcons`) live in `lib/src/models/`: plain immutable data owned by this package, importable from every level, exempt from the manifest. The app maps its business objects to them. Nothing in `models` imports upward.

One exception: the static `AppConfirmDialog.show` reads the `Navigator` and `MaterialLocalizations` of its context, because `showDialog` needs both to push the route and pop the answer. It is the only way to hand the app a `Future<bool>` without a router dependency. The widget itself stays pure presentation. A new exception needs the same written reason here.

Material comes from the standalone `material_ui` package (`package:material_ui/material_ui.dart`), never from `package:flutter/material.dart`, and Cupertino from `cupertino_ui` when a Cupertino widget is needed: the bundled and the standalone libraries define different types with the same names, and `CompappTheme` is a `material_ui` `ThemeData`. This holds for `lib/`, `test/`, `tool/` and `widgetbook/`, and `test/standalone_ui_imports_test.dart` fails on the bundled imports. Widgetbook's own Material app builder and theme addon use the bundled types, so the catalog uses the generic `Widgetbook` with its own `appBuilder` and `ThemeAddon<ThemeData>` (see `widgetbook/lib/src/catalog_app.dart`). The app that consumes this package imports `material_ui` too.

Imports under `lib/` are `package:compapp_design/...`. Tests may import `test/helpers/` and `tool/` with a relative path (`tool/` sits outside `lib/`, so it has no package URI).

### Foundation

`lib/src/foundation/` holds the building blocks that more than one component needs and that are not components themselves: a render object (`RenderEqualPair`, with its widget `EqualPair`; `RenderTitleAction`, with `TitleAction`, a leading button, a title and a text action, where the action takes the width of its label; `RenderTitleButtons`, with `TitleButtons`, a title between an optional leading and an optional trailing button, the trailing ones moving under it when its longest word does not fit; in both the title moves under the leading button, at full width, when its longest word does not fit beside it; `FitWord`, which shrinks a text just enough for its longest word, or a longest width shared by several texts, to fit the width; `RenderHeaderBody`, with `HeaderBody`, a header over a body that scrolls together when the header is too tall), a border (`DashedBorder`), a dash routine (`paintDashedOutline`, `paintDashedPath`). It exists so a layout or a drawing is written once instead of copied into each component that needs it. Atoms, molecules, organisms and templates may import it, and it imports only tokens, models, its own files and what every level may import (Flutter, the Dart SDK), never a component.

It is internal: the barrel does not export it, so an app cannot reach it, and it is not in `components.json` (it has no widget to catalog, no story and no golden of its own). `test/manifest_test.dart` skips it on purpose and fails if `components.json` lists a file in it or any `export` under `lib/` points into it. What it draws is covered by the tests of the components that use it and by its own tests in `test/foundation/`. A piece moves here when a second component needs the same code, not before, and the pieces of one family move together.

Focus is drawn once here too. `FocusRing` (`lib/src/foundation/focus_ring.dart`) is the keyboard focus ring of every component: 2 px of ink (`colorScheme.onSurface`) outside the child's shape, shown only while its node holds the primary focus and the highlight mode is traditional (a keyboard), never for a touch focus. It paints and creates no `Focus`, so the component attaches the node. `FocusHalo` (`lib/src/foundation/focus_halo.dart`) is the soft `size.focus-ring` band of a field and a code cell, shown for any focus. A component wraps itself in one of them and never paints its own ring or halo, nor listens to the highlight mode to draw one.

The materials are the one kind of piece that starts here: Glass (`GlassSurface`), Clay (`ClayDecoration`) and Light (`LightDecoration`) are painted by many components at every level (a field and a code cell are atoms, a row a molecule, a dialog and the Glass fallback above), and an atom may not import another atom, so each is written once here. Screens compose them too (the Account details group), so each also has a public atom that wraps it, `AppGlass`, `AppClay` and `AppLight`, with its story, goldens and manifest entry. A component paints a material through its decoration, never by copying its values. A reading row paints Clay through `ClayRowSurface`: Clay with `radius.row` when it stands alone in a list, nothing inside a `ClayGroupScope`, which `AppClay` and the cards of the organisms (`PresencePanel`, `ActivityList`, the usage well of `ItemSheet`) put around their rows, so Clay is never stacked on Clay and a group owns its dividers. `GlassSurface` is the only widget that builds a `BackdropFilter` (`test/foundation/glass_surface_test.dart` fails on any other); `AppGlassGroup`, the public atom a screen puts once above its glass, shares its backdrop through a `BackdropGroup` and holds the budget of three surfaces (`GlassGroupRegistry`).

The transitions of a change share their pieces here: `TransitionRun` is the clock (at rest on the first build unless its component starts a run then, as `AppReveal` does with `animateFirstBuild`, one run per change, the reduced fade, at rest again when reduce motion turns on or the tickers stop), `TransitionChild` fades a child and takes a leaving one out of taps, focus and semantics, `HeightFactor` opens and closes a height without a `LayoutBuilder`, `MovingSliverList` is a lazy `SliverList` whose rows travel from where they stood, and through `ListRowScope` a row that leaves by itself, as a swiped `ShoppingRow` does, tells its list not to build it again. The public atoms are `AppListTransition`, `AppContentSwap` and `AppReveal`: a component or a screen animates such a change with one of them, never with a copy.

The liquid fill starts here the same way: `LiquidFillPainter` draws a liquid from its level, its phase and its colour (two sine paths clipped to a rounded box) and holds no clock, so it is written and tested on its own. The public atom `AppLiquidFill` owns the tickers around it (rise, idle wave, drain, the reduce motion fallback, `TickerMode`) and carries the story, the goldens and the manifest entry; the liquid timer tile ([#64](https://github.com/6Pi-Devs/Compapp-design/issues/64)) composes the atom, never the painter.

Circle packing starts here for the task bubbles ([#77](https://github.com/6Pi-Devs/Compapp-design/issues/77)): `CirclePacking` is pure Dart, with no widget, no `dart:ui` and no clock. It relaxes 1 to 5 `CirclePackingItem`s (a stable id and a diameter) in a box: each `step` moves the circles apart and towards the centre and the walls keep each one inside, and it reports `settled` so the caller stops its ticker (a settled `step` is a no-op returning false). It is deterministic: the start of a circle comes from the seed and its id, so the same ids, diameters, box and seed always end in the same layout, and `CirclePacking.layout` runs the very same steps to rest, so a static layout and an animated one are identical. `update` re-packs a changed list: a circle whose id survives keeps its place, a new id is seeded, and the packing wakes. Settling is bounded by `maxSteps`, and for a feasible input (the circles fit, their area well below a third of the box) a settled layout has no overlap beyond `overlapTolerance` and nothing outside the box. The organism owns the ticker and the painting, never the packing: `TaskBubbles` takes one `layout` per list of bubbles and width, and springs each surviving bubble from where it stands to its place in the new settled layout on `spring.reflow`, so its stories and goldens show a layout at rest. `test/foundation/circle_packing_test.dart` checks all of it.

The Air ground follows the same split ([#78](https://github.com/6Pi-Devs/Compapp-design/issues/78)): `AirPool` places the four pools at a time (their Lissajous drift), `AirLights.of` tints the lights for a daypart, `AirMeshPainter` draws them still as radial gradients and `AirShaderPainter` in one draw of `shaders/air.frag`, and `AirShaderLoader` loads the program once, null when it cannot. None holds a clock: `AppAirBackground` owns the ticker, its reduce motion and `TickerMode` fallbacks, and keeps the still mesh until the shader loads. The package's own tests load the shader as `shaders/air.frag` (`AirShaderLoader.useLoaderForTesting`); an app, and Widgetbook, find it under `packages/compapp_design/`, so a story that paints Air settles only under `FrozenMotion`.

The isometric projection starts here too, because two components draw the home in it: `IsometricProjection` is the 30 degree projection of the artboards (x axis 0.866, y axis 0.5) and its inverse, the only isometric math in the package (`test/foundation/isometric_projection_test.dart` fails on `0.866`, `sqrt(3)` or `pi / 6` anywhere else under `lib/`). `IsometricBox` is a box on the plan and the three faces the projection shows, `WireframeHouse` the geometry of a house (its `preset` is the house of the Dashboard · loading artboard) and `HouseOutlinePainter` draws one as dashed wireframe from a march phase and a scan position, holding no clock. `AppHouseLoader` owns the tickers around it; the Glasshouse organism reuses the projection and the boxes, and its taps ([#74](https://github.com/6Pi-Devs/Compapp-design/issues/74)) go through `unproject`. `IsometricProjection.fitting` fits either drawing in its box from its bounds at scale 1. The illustrations of `AppEmptyState` ([#70](https://github.com/6Pi-Devs/Compapp-design/issues/70)) are a family of the same kind: `EmptyIllustration.of` is a small scene per `AppEmptyIllustration` (plain data, `IllustrationBox`es back to front, the rooms scene standing `GlasshouseFurniture` on two floors), `IllustrationMark` a detail on the front face of a box, drawn under `IsometricProjection.frontFaceTransform`, and `EmptyIllustrationPainter` draws a scene once in the colours of `EmptyIllustrationPalette`, with static dashes through `paintDashedPath`, no clock, no blur and no `saveLayer`.

The plan of the Glasshouse starts here as well, as data for the painters of [#72](https://github.com/6Pi-Devs/Compapp-design/issues/72) and [#73](https://github.com/6Pi-Devs/Compapp-design/issues/73). The API has no room geometry, so `GlasshousePlan.pack` generates it from the public view models (`GlasshouseView`, `GlasshouseRoom`, `GlasshouseRoomKind`, `GlasshouseBeacon` in `models/`): lists in, rectangles out, no widgets. Bedrooms fill the back strip and every other kind the front strip, with a hall between, left to right in rows no wider than `maxRowWidth`; bedroom rows grow towards the back and common rows towards the front, and each kind has one size. A room's place depends only on the rooms before it in its own strip, so the same rooms in the same order give the same plan and appending a room never moves or resizes another. Archived rooms are left out by the app and the gap closes, which moves only the later rooms of that strip. Above `maxDrawnRooms` (12) the plan is `crowded` and the organism shows its collapsed layout ([#74](https://github.com/6Pi-Devs/Compapp-design/issues/74)). `GlasshouseFurniture` holds one preset of `FurniturePiece`s (`IsometricBox`es relative to the floor) per kind. `test/foundation/glasshouse_plan_test.dart` checks determinism, stability on append and archive, no overlaps and the bounds over every kind mix from 1 to 30 rooms.

The plan is only as stable as the order of the rooms, so the app must pass the rooms that are not archived, each once, in creation order: the same rooms always in the same order, a new room always after every existing one, and nothing else (a rename, presence, a running item) changing the order. The `GlasshouseView` docs hold this contract; [Compapp-app#288](https://github.com/6Pi-Devs/Compapp-app/issues/288) checks it against the backend.

The static layer of the Glasshouse ([#72](https://github.com/6Pi-Devs/Compapp-design/issues/72)) draws that plan. `GlasshouseScene.of(plan)` turns it into the parts of the house of the Dashboard artboard, in plan units: a slab, two glass walls along the far edges of the bounds with a window for each room against them, the floors and the hall with its runner, and the partitions (one with a doorway on the hall side of every room, one between neighbours in a row), the curbs and the furniture as `GlasshouseSceneBox`es sorted back to front (`backToFront`: a box goes before every box it lies behind and overlaps on the screen; `test/foundation/glasshouse_scene_test.dart` checks it over random plans of 1 to 30 rooms). `GlasshousePalette` derives every colour from the theme (one light from the front right: iris shades the side and front faces by `decor.house-side` and `decor.house-front`). `GlasshouseStaticPicture` records the scene into a `ui.Picture` once per size and pixel ratio, with no blur and no `saveLayer`, and rasterizes it into a `ui.Image` (`toImageSync`), which `GlasshouseStaticPainter` draws: a picture alone would be replayed by the raster thread on every frame anything else on the screen changes. The public organism `Glasshouse` keeps one per plan and theme, so a rebuild with equal rooms paints nothing.

The animated layer ([#73](https://github.com/6Pi-Devs/Compapp-design/issues/73)) sits above it in a `RepaintBoundary` of its own, so it never repaints the static image. `GlasshouseLife.of` places who is in and what runs on the plan (plain data, like the scene): an orb for each occupant, a beacon for each running item (the far part of the floor when people are in the room too), spread across the screen so two orbs never stack, and the windows of a room that glows (`GlasshouseWindow.roomId`). `GlasshouseLifeMotion` remembers when each dweller arrived, left or moved against a clock it does not own, and `GlasshouseLifePainter` draws the pools, lit windows, orbs and beacons at the time of a `ValueListenable<Duration>` clock, with no blur and no `saveLayer`. The organism owns the one `Ticker` that advances the clock, and runs it only while something moves; under reduce motion nothing idles, so it runs only during the 150 ms fades. A glyph inside a drawing goes through `GlyphPath`, the parsed path `AppIcon` draws too.

Selection ([#74](https://github.com/6Pi-Devs/Compapp-design/issues/74)) is a prop and a callback: the app passes `GlasshouseView.selectedRoomId` and gets taps back through `onSelect`, and the organism keeps no selection of its own. A tap goes through `GlasshousePlan.roomAt`, which turns the screen point back into the plan with `unproject` at every height up to the partitions and lets the room in front win (arithmetic, no path is hit tested). The floor outline of the selected room lives in the animated layer: `GlasshouseOutlineMotion` remembers when the selection changed against the same clock, and the painter draws the outline under the pools while it fades over `motion.room-outline`. Under the house a `RoomChip` stands for each room, in creation order, named by the room's `semanticLabel`: the chips are the semantic twin of the house, which stays excluded from semantics. The house collapses to the chips under a row of orbs (the collapsed layout) above 12 rooms, from text scale 1.5 (`Glasshouse.collapseTextScale`), on a screen less than 600 tall (`Glasshouse.collapseHeight`) or when the app passes `collapsed` (its fallback with the Glasshouse flag off). The size is read from `MediaQuery`, never a `LayoutBuilder`, so the stories pin it to the artboard's phone. The selected room gets a Glass callout (its name, its `status` and one action, its `actionLabel`, reported through `onAction`), beside the room over the house or under the chips when collapsed; it pops from `motion.pop-from-scale` on `spring.pop`, fades under reduce motion, and is one of the three glass surfaces of the Dashboard.

### Accessibility settings

Three system settings choose the accessibility fallback of a component: reduce motion (idle motion off, springs become fades), reduce transparency and high contrast (glass becomes clay, air becomes its plain colour). A component reads them only through the internal reader `AccessibilityPreferences` (`lib/src/foundation/accessibility_preferences.dart`): `reduceMotionOf`, `reduceTransparencyOf` and `highContrastOf`. It never reads `MediaQuery.disableAnimations`, `MediaQuery.highContrast` or `PlatformDispatcher.accessibilityFeatures` itself, nor `AppAccessibilityScope`; `test/foundation/accessibility_preferences_test.dart` fails if a file under `atoms/`, `molecules/`, `organisms/` or `templates/` names any of them.

The app puts the public `AppAccessibilityScope` (`lib/src/accessibility/`) above its `MaterialApp`. Each value it passes wins; null follows the system:

| Setting | Without a value from the app (Flutter 3.50.4) |
|---------|-----------------------------------------------|
| Reduce motion | `MediaQuery.disableAnimations` (Android "Remove animations", which sets the transition animation scale to 0) or `AccessibilityFeatures.reduceMotion` (iOS Reduce Motion, which does not set `disableAnimations` and is not in `MediaQuery`; the scope listens to it, so a change applies without a restart) |
| High contrast | `MediaQuery.highContrast` (iOS Increase Contrast; Android 14+ when the contrast setting is above standard) |
| Reduce transparency | High contrast. Flutter does not report iOS Reduce Transparency and Android has no such setting, so the app reads it through its own platform channel and passes it in |

The catalog's "Accessibility settings" addon turns each setting on through the same scope, and `withAccessibilitySetting` / `pumpUseCaseWith` (`widgetbook/test/helpers/use_case_harness.dart`) pump a use case the same way. A component with a fallback shows it in a fixed use case wrapped in `AppAccessibilityScope`, so its golden holds it.

### Templates

A template is a layout skeleton: it arranges slots (widgets the app passes in) and plain data, and owns only the layout and the accessibility of that layout (insets, scrolling, focus order, how a modal names its route). It has no routing, no navigation stack and no state beyond what the layout needs: the app owns `GoRouter` and the cubits, and fills the slots. A template composes the levels below it and never another template, so two templates never depend on each other. Code two templates share moves to `foundation/`. A slot is typed as narrowly as it can be (`AppTopBar` for a bar, `List<Widget>` for fields) so the app cannot put in something the layout does not expect.

A page template may own a `Scaffold` (`AppFormPage` does, and so does the shell, `AppHomeShell`), and then it owns what a `Scaffold` brings, which the template documents and tests:

- **Insets.** The body is laid out above the keyboard, so the template takes the safe-area insets it needs from `MediaQuery` (top for the bar, bottom for the bottom bar) and needs no `SafeArea` around it. A modal template has no `Scaffold`: the route that hosts it must keep the top inset (`showModalBottomSheet(useSafeArea: true)`), or the header slides under the status bar once the keyboard is up.
- **SnackBars.** A `SnackBar` sits above the `Scaffold`'s bottom bar, so a pinned action goes in `bottomNavigationBar`, never in the body, or the `SnackBar` covers it.
- **Nesting.** A page template is a route of its own, pushed above the shell. A tab body inside a shell must not contain one: two `Scaffold`s would both take the insets and the `SnackBar` would go to the wrong one.
- **Shell.** A shell template (`AppHomeShell`) is the outer `Scaffold` of the main screens: the header of the selected tab, its body and the nav bar. Each tab brings its own header as an `AppTopBar` (`AppTopBar.home` for the home tab, `AppTopBar.tab` for the others, never the pushed bar, built with `namesRoute: true`), and the shell keeps it on screen, collapses it under the keyboard and puts it first in the focus order, whichever it is. It takes the selected index and reports taps, and owns no tab state, no routing and no navigator: the app's router supplies the body. A page pushed from a tab goes on the root navigator, above the shell, and owns its own `Scaffold`; a tab body is not a page template and holds no `Scaffold`. The nav bar floats over the body, which runs under it and sees its height as its bottom padding (a list pads itself by it; a scroll view with its own padding adds `MediaQuery.paddingOf(context).bottom`; a body that does not scroll uses a `SafeArea`), and no top inset. The shell puts the screen's `AppGlassGroup` around the body and the nav bar, so a tab body has two of the three glass surfaces and puts no group of its own, and fades the body in on a tab change. It keeps the nav bar under the keyboard (out of the focus order and the semantics while it is covered) and gives the body the room, and puts the header out of the layout when it alone would take more than half of the room the keyboard leaves. It announces nothing on a tab change, as Material's `NavigationBar` does not.
- **Ground.** A page template paints Air once: `AppAirBackground` behind its `Scaffold`, which is transparent. A page whose host already paints Air opts out (`AppFormPage.paintsGround: false`), so the screen still has one ground and never two. A tab body and the slots paint no ground of their own; their Clay and Glass sit straight on that Air. A modal template has no ground: `AppSheet` is a Glass sheet, Clay under reduce transparency or high contrast.
- **Focus.** Traversal order is set by the template where position on screen would lie (a field scrolled below the bottom bar), in its own `FocusTraversalGroup`, and stays local to it: an order the app sets inside a slot never reaches the template's own order.

### Naming

Classes are `PascalCase`, files `snake_case`. The file is the class name under its atomic level: `AppButton` lives in `lib/src/atoms/app_button.dart`. One public class per file. Exceptions: a sealed family or a small enum used only by one widget may share its widget's file.

### Constructors

The analyzer enforces the Dart 3.13 shorthand. Write `const new(this.x)` for the unnamed constructor and `factory fromJson(...)` or `new named(...)` for named ones. Run `dart fix --apply` if you wrote the long form.

## Components

### Rules

| Rule | Detail |
|------|--------|
| Props | Plain data and callbacks. Nullable callbacks mean disabled. |
| Strings | Labels, hints, errors and semantic labels arrive as `String` props. No literals in widgets. |
| Semantics | Interactive widgets take a required `semanticLabel`, unless they render a visible text label passed in as a prop (that label names them). Icon-only widgets always require it. Decorative widgets are excluded from semantics. |
| Keys | Stable `Key('<scope>.<thing>.<id>')` pattern, copied from the manifest, for example `Key('item.beacon.<itemId>')`. The id comes from a prop, never from list position. |
| Motion | Respect reduce motion, read through `AccessibilityPreferences` (see [Accessibility settings](#accessibility-settings)). Durations, curves and springs come from `AppMotion`, and so does each one's reduced equivalent (`<name>Reduced`, `AppSpring.reduced`): a component never invents one. A spring runs only through `SpringMotion.animateTo` (`lib/src/foundation/spring_motion.dart`), the one place that branches on reduce motion for springs; `test/foundation/spring_motion_test.dart` fails if a component names `SpringSimulation` or calls `animateWith`. The press of a control (`spring.press`: scale to 0.94 and back, an opacity dip with reduce motion) is written once in `PressFeedback` (`lib/src/foundation/press_feedback.dart`): a control wraps itself in it, never a copy. So is the spinner a busy control shows in place of its glyph (`Spinner`, `lib/src/foundation/spinner.dart`, still under reduce motion), drawn by `AppButton` and `AppTick`. |
| Calm | Danger colors only in destructive flows. Never show who is behind on a task. |
| Text scale | Text grows with the system text scale and is never clamped, so layouts wrap and grow. One exception is `AppNavBar`: its labels and badge counts stop growing at 1.3, as the labels of Material's `NavigationBar` do (`_kMaxLabelTextScaleFactor` in `flutter/lib/src/material/navigation_bar.dart`, which says a bottom bar loses its usability at larger sizes), because four tabs of a phone cannot hold a word at 2.0. The semantics keep the full label. Another is a title whose longest word is wider than the most its layout can give it, the titles of `AppTopBar` and the month name of `CalendarMonth`: it is scaled down only as far as that word needs (`FitWord`), because a word broken in two reads worse than a title that grows less than the rest of the text. The pushed and tab titles can get the whole bar before that; the home greeting cannot below 1.3, where its buttons stay beside it. The last is the day numbers of `CalendarMonth`: seven columns of a phone cannot hold two digits at the largest text, and a number broken in two reads as two days, so all of them shrink by one factor, as far as the widest needs to fit its column (`FitWord`), and the grid stays even. The spoken labels of the days are not affected. A new exception needs the same written reason here. |
| Contrast and targets | Text contrast at least 4.5:1. The boundary of an interactive component (field border, switch off track outline, chip and outlined button border, empty code cell) is `colorScheme.outline` (ink-muted) so it keeps 3:1 against the page (WCAG 1.4.11); `outlineVariant` (line) is for decorative hairlines only. Hit area at least `AppSizes.minTarget` (48), drawn size at least `AppSizes.minDrawn` (44). |

### Manifest

`components.json` holds one entry per widget. `test/manifest_test.dart` fails when an entry's `path` does not exist, when `components.json` lists a file of the internal `foundation/` folder or any `export` under `lib/` points into it (see [Foundation](#foundation)), when a Dart file under `lib/src/{atoms,molecules,organisms,templates}/` has no entry, when `id`s or classes repeat, or when a `playground` is missing, is not `<Level>/<Class>/playground`, repeats or is also a story. The schema version is 2: version 2 added the required `playground` field.

```json
{
  "$schema-version": 2,
  "components": [
    {
      "id": "app-button",
      "level": "atom",
      "class": "AppButton",
      "playground": "Atoms/AppButton/playground",
      "path": "atoms/app_button.dart",
      "props": [{ "name": "label", "type": "String", "required": true }],
      "variants": ["primary", "secondary", "ghost", "danger"],
      "states": ["default", "pressed", "disabled", "loading"],
      "semantics": "Button named by label; icon-only requires semanticLabel",
      "key": "button.<action>",
      "stories": ["Atoms/AppButton/primary-default"]
    }
  ]
}
```

`path` is relative to `lib/src/`. `level` is `atom`, `molecule`, `organism` or `template`, and the path starts with its folder. `notes` is optional, an array of strings: each records a known gap with the board or a decision a reader would otherwise have to rediscover.

### Widgetbook and golden tests

- One fixed use case per variant x state listed in the manifest, plus any extra use case a component needs to show a variant with one more prop, plus exactly one `playground` per component (see [Playgrounds](#playgrounds)).
- Use case names follow `<Level>/<Class>/<variant>-<state>` (`Atoms/AppButton/primary-disabled`), or `<variant>-<extra>` for an extra one: it starts with a declared variant and a dash. The manifest `stories`, the Widgetbook tree and the golden file names use the same string.
- A fixed use case is a plain builder with fixed props, no knobs. The same builder feeds the Widgetbook tree and the tests, so the catalog and the goldens cannot drift. Knobs live only in the `playground`.
- The tree is written by hand in `widgetbook/lib/src/catalog/` (`catalog.dart` composes `atoms.dart`, `molecules.dart`, `organisms.dart` and `templates.dart`, one file of use cases per component under `atoms/`, `molecules/`, `organisms/` and `templates/`). There is no `widgetbook_generator` and no `build_runner`: generated files are never committed, and an explicit tree is easier for agents to read.
- Strings in use cases come in English and Spanish: `context.sample(en: ..., es: ...)` picks one by the locale the Widgetbook localization addon sets. Goldens render `en` only.
- Generic tests in `widgetbook/test/` loop over the catalog, so a new atom, molecule, organism or template is covered without touching them:
  - `catalog_contract_test.dart`: the fixed use case paths equal the union of every manifest `stories` entry, in both directions, follow the naming pattern, each manifest entry has a story for every variant x state, a cross product story splits into exactly one variant and one state, and an extra story starts with a declared variant followed by a dash. The playgrounds in the tree equal the manifest `playground` paths, one per component.
  - `catalog_goldens_test.dart`: one golden per fixed use case, named after its path, holding four scenarios (light and dark, text scale 1.0 and 2.0).
  - `catalog_semantics_test.dart`: every fixed use case, light and dark, meets `androidTapTargetGuideline`, `iOSTapTargetGuideline` and `labeledTapTargetGuideline`. It also runs `textContrastGuideline`, which finds a text by its semantics label and so is blind to a merged or replaced label: do not rely on it for contrast.
  - `catalog_text_contrast_test.dart`: owns the contrast of every rendered text. It walks the `RenderParagraph`s of every fixed use case, light and dark, reads the text color (`color` or `foreground`, times the opacity of its ancestors) and the nearest opaque fill among the render ancestors (the painted pixels around it when the nearest painting ancestor is a custom painter), and holds each text to 4.5:1. A text it cannot read is reported, not skipped, and a fully transparent one is not painted, so it is not read. `widgetbook/test/helpers/rendered_text_contrast_test.dart` holds the cases it must pass and fail.
  - `catalog_layout_test.dart`: every fixed molecule, organism and template use case is laid out the way the goldens do (intrinsic sizing, real fonts), draws at a visible size in all four scenarios and overflows nowhere. A component that expands (a row, an organism) gets a fixed width in its use case (`barFrame`), and must not use `LayoutBuilder` (the golden harness measures intrinsic sizes). An organism may be tall: a scenario is as tall as its content, so the golden shows all of it, and an organism that scrolls gets a bounded height in its use case instead.
- `calendar_month_largest_text_golden_test.dart` is the one golden past 2.0: a month at text scale 3.1, light and dark, where its two-digit days no longer fit their columns.
- States a static builder cannot reach by gesture are rendered deterministically without a test-only prop on the component, so every golden scenario shows them. Buttons take Material's `statesController` holding `WidgetState.pressed` or `WidgetState.focused` (`StatesControllerHost`). Fields and the code input take a `FocusNode` that reports focus (`FocusedNodeHost`), because only one widget can really hold the primary focus and the four scenarios of a golden render side by side. Spinners freeze under `FrozenMotion` (`MediaQuery.disableAnimations`), so `pumpAndSettle` can finish. The helpers live in `widgetbook/lib/src/support/story_support.dart`.
- alchemist draws the text of an editable field as blocks, so a golden never proves its text color: component widget tests read the painted pixel instead.
- Widgetbook shows light and dark (`CompappTheme`), `en` and `es`, text scale and phone viewports through addons.

#### Playgrounds

Every component has one extra use case named `playground` (`Atoms/AppButton/playground`), built with Widgetbook knobs for every public prop, so the catalog can be explored by hand. It is the only use case with knobs and it is never a golden.

| Prop | Knob |
|------|------|
| Enum | `context.enumKnob` (dropdown), `enumKnobOrNull` for a nullable one |
| `bool` | `context.knobs.boolean` |
| Number | a slider limited to the valid range (story-only bounds are named constants), for example ring value 0 to 1 with an "in use" toggle, `ageDays` 0 to 30, `joinOrder`, code length |
| `String` | `context.textKnob` with the `context.sample` English or Spanish text as default, `textKnobOrNull` for `String?` |
| Nullable callback | an "enabled" boolean: null means disabled |
| `AppIcons` | `enumKnob` over `AppIcons.values` |
| Controller, `FocusNode`, `WidgetStatesController`, callbacks | plumbing: the story owns them. A knob forces the look instead ("focused look", "forced state") |

Rules:

- A knob is the initial value. Stateful atoms stay interactive: typing, toggling and selecting drive local state, held by `SeededState` (switch value, chip selected) or `TextControllerHost` (text). Widgetbook keys a use case by the URL, so any knob change rebuilds the preview from the knob values: whatever the user typed or toggled starts over, and a field with `autofocus` takes focus again (the autofocus knobs say to turn it off before editing other knobs). Never wire a knob straight to a value the user can also change.
- A playground reads knobs, so it only builds inside a Widgetbook app. Goldens, the semantics test, the freshness bar layout test and the contract use `collectFixedUseCases`, which leaves playgrounds out, and `playground_paths_test.dart` fails if one of those files goes back to `collectUseCases`.
- `catalog_playgrounds_test.dart` opens every playground in a real Widgetbook app (`CatalogApp(initialRoute: ...)` with `path`, `preview` and `knobs` query parameters), checks that the component builds with its default knobs, and that the full catalog builds with a knobs panel that has knobs (not "No Knobs available"). A table lists every knob of every playground with a value other than its default and a check on the rendered component: the test fails when a knob is missing from the table, registered but unlisted, or not connected to the component (the check also has to fail on the default state). Values are set through the URL and through `WidgetbookState.updateQueryField`. A new knob needs a row in that table.
- Show a rule, do not hide a knob: the pebble badges draw from s44 up, so the badge knobs stay and have no effect below it.

#### Golden tooling

Goldens use [`alchemist`](https://pub.dev/packages/alchemist), configured in `widgetbook/test/flutter_test_config.dart`. Only its **CI goldens** are committed, under `widgetbook/test/goldens/ci/`. They draw text as solid blocks (sized by the real font metrics) and skip shadows.

**Linux, meaning CI, is the only reference platform for CI goldens.** Windows and macOS rasterize curves slightly differently, so a golden rendered there fails on Linux CI. `CiGoldenComparator` (`widgetbook/test/helpers/`) enforces it:

- On Linux the match is exact.
- On any other OS a local run uses a tolerant comparison (`nonLinuxGoldenTolerance`, 3.5% of the pixels) and prints a line saying the strict check runs on Linux CI. It catches gross breaks, not anti-aliasing.
- On any other OS, writing a CI golden throws, so `--update-goldens` cannot produce a golden that fails CI. `--dart-define=ALLOW_NON_LINUX_GOLDENS=true` lifts the guard for local experiments: never commit what it writes.

To add or update a golden (a new atom, or an intentional visual change):

1. Commit the code and push. CI fails the golden check.
2. The failed run renders the proposed goldens on Linux and uploads them as the `ci-goldens` artifact. The artifact holds every CI golden, not only the ones that changed, so copying all of it can put back older goldens of components you never touched. Copy only the goldens the failed tests name, from the run of your current head commit.

   First check that `main` did not move any of them: after `git fetch origin`, `git diff --name-only HEAD...origin/main -- widgetbook/test/goldens/ci` must not list a golden that a failed test names. If it does, copy nothing: merge `origin/main` (a conflicting golden takes the file of `main`), push and use the new run.

   Then download the artifact to a scratch folder, never into the golden folder, and copy from there. From the repository root:

   ```sh
   d=$(mktemp -d)
   gh run download <run-id> -n ci-goldens -D "$d"
   gh run view <run-id> --log-failed \
     | sed -n 's/.*catalog_goldens_test\.dart: \(.*\) (variant: CI) (failed).*/\1/p' \
     | while read -r name; do
         mkdir -p "widgetbook/test/goldens/ci/$(dirname "$name")"
         cp "$d/$name.png" "widgetbook/test/goldens/ci/$name.png"
       done
   ```

   A new golden is named too: its test fails on a missing file. A removed or renamed use case is not: no test fails for its old golden, so `git rm` it. Review with `git status` and `git diff --stat`: only the goldens you meant to change should differ.
3. Review every image, commit them with the code that changed them, and push.

**Never commit a golden rendered outside Linux.**

- Platform goldens (real glyphs and shadows, for looking at a component) are off by default, gitignored, and opt in with `--dart-define=PLATFORM_GOLDENS=true`. Alchemist registers every font in the font manifest itself, including the `packages/compapp_design/` families the text styles resolve to (they carry `package: 'compapp_design'`), so no font loading code is needed. A platform golden run with `--update-goldens` would also rewrite the CI goldens on that machine, so the comparator refuses unless `ALLOW_NON_LINUX_GOLDENS` is set. Never set it for that run.
- If CI reports a mismatch you cannot reproduce, download the `golden-failures` artifact of the run: it holds the master, test, isolated and masked diff images, named after the whole golden path (`ci_Atoms_AppIcon_gallery-default_testImage.png`), so same-named use cases never overwrite each other.
- Never raise a diff threshold to silence a mismatch. Find out why the pixels differ.

### Add a component

1. Add its entry to `components.json` first (level, class, playground, path, props, variants, states, semantics, key, stories). `playground` is `<Level>/<Class>/playground`.
2. Create `lib/src/<level>/<name>.dart` following the [Import rules](#import-rules). Export it from the barrel.
3. Add `widgetbook/lib/src/catalog/<level>s/<name>_use_cases.dart` (`atoms/`, `molecules/`, `organisms/` or `templates/`) with one use case per variant x state, and register it in `atoms.dart`, `molecules.dart`, `organisms.dart` or `templates.dart`. The goldens and the semantics test pick it up on their own.
4. In the same file add the `playground` use case with a knob for every prop (see [Playgrounds](#playgrounds)). The playground smoke test picks it up on its own.
5. Push, let CI render the Linux golden, download the `ci-goldens` artifact, review the new PNGs and commit them (see [Golden tooling](#golden-tooling)).
6. Run the [Definition of Done](#definition-of-done) checklist.

## Tokens

- `tokens/compapp.tokens.json` (DTCG-style JSON: string values, `px` line heights, un-namespaced `$extensions`) is the source of truth. Edit it first. It does not claim strict compliance with a specific DTCG spec revision.
- The Dart tokens in `lib/src/tokens/` are **hand-written**, not generated. The app consumes this package as a git dependency, and a git dependency never runs `build_runner`. Generated files would have to be committed, which is forbidden.
- Every token class exposes a `values` map keyed by JSON token name (`AppSpacing.values`, `AppPalette.values`, `AppColors.values`, `AppTypography.values`, and so on). `test/tokens/parity_test.dart` loads the JSON and compares it with those maps in both directions: a token on one side only, or with a different value, fails CI. Add every new token to its class and to `values`, and to the JSON, in the same commit. A constant that is not added to `values` is invisible to the test.
- `test/tokens/font_manifest_test.dart` checks that `pubspec.yaml` declares exactly the families `AppTypography` uses, so renaming a family there fails CI.
- Dark values live under `$extensions.mode.dark`, as on the canvas Contracts board.
- Dark is the Glasshouse night set: `air` is night, `clay` night-raise, `ink` on-night, `ink-muted` on-night-muted, `iris` iris-bright. The night review ([#79](https://github.com/6Pi-Devs/Compapp-design/issues/79)) closed the rest of the set: every other night value was reviewed against its text at 4.5:1. Member lights have no dark value: they are the same in both themes. The shadows that change at night (sheet, clay, glass, glass edge) carry `{color, opacity}` lists under `$extensions.mode.dark`, mirrored by the `*Night` constants of `AppShadows`; a component picks the set with `AppShadows.<name>For(Theme.of(context).brightness)`, never the light constant.
- `test/tokens/glasshouse_contrast_test.dart` computes the "Text contrast, computed" table of the system page from the tokens: each text against the worst backdrop it can sit on (Air and its four mesh lights, untinted and tinted for every daypart through `AirLights.of`, Glass composited over each of them), the soft pairs, ink on the lights, and the night pairs. It fails under 4.5:1. A new text color or backdrop gets a row there.
- Two families: Unbounded (wide, rounded, loud) only for numerals and short titles, never for sentences; Figtree for everything people read. Reading text is 12 px or larger; pebble initials are the one exception (an identity mark, with the name in the semantics).
- Both are variable fonts, bundled as one file each, and `fontWeight` drives their `wght` axis. No style sets a font variation: an explicit `FontVariation.weight` would override `copyWith(fontWeight:)` and iOS Bold Text. `test/tokens/parity_test.dart` and `font_manifest_test.dart` fail on any variation, and the manifest test reads each file's `fvar` table to check that its `wght` range covers every weight `AppTypography` uses and that it has `tnum`.
- Styles without tracking in the spec set `letterSpacing: 0`, so Material defaults do not leak in.
- Fonts are bundled (Unbounded, `wght` 200 to 900, and Figtree, `wght` 300 to 900, from the Google Fonts repository) and declared in `pubspec.yaml`. Text styles carry `package: 'compapp_design'` so a consuming app resolves them, and `ThemeData.fontFamily` is Figtree so the slots without a token never fall back to Roboto. Numbers are always tabular, so every style carries `FontFeature.tabularFigures()` and the digits of a timer or counter do not jump.
- The fonts are SIL OFL. The app calls `CompappDesign.registerLicenses()` once in `main` so the license page lists them.
- `AppPalette` (colors that have a Material slot) is internal and not exported. Widgets read those colors from `Theme.of(context).colorScheme`, the rest with `context.appColors`. Air has no `ColorScheme` slot (`surface` is Clay), so it is `context.appColors.air`.

### Token to Flutter target

| Token | Flutter target |
|-------|----------------|
| `color.air` | `AppColors.air`, `ThemeData.scaffoldBackgroundColor`, the app bar, `ColorScheme.onInverseSurface`: the ground under the Air mesh. It has no `ColorScheme` surface slot, since `surface` is Clay |
| `color.clay` | `ColorScheme.surface`, `surfaceContainerLowest` (also `surfaceBright`, `surfaceContainerLow`): what people read on, and the fill of dialogs, sheets, cards, menus, pickers and the navigation bar |
| `color.clay-sunken` | `ColorScheme.surfaceContainer`, `surfaceContainerHigh` (also `surfaceDim`, `surfaceContainerHighest`): sunken tracks and the fill of a disabled control |
| `color.ink` | `ColorScheme.onSurface`, `ThemeData.iconTheme` color |
| `color.ink-muted` | `ColorScheme.onSurfaceVariant` (also `outline`). Also the away color: the away badge and dot, with `clay` for a glyph on it, and the thumb of a disabled `PresenceSwitch` |
| `color.line` | `ColorScheme.outlineVariant` |
| `color.iris` | `ColorScheme.primary`. On Air only for the display numeral at 54 px and above (3.9:1) |
| `color.on-iris` | `ColorScheme.onPrimary` |
| `color.iris-soft` | `ColorScheme.primaryContainer` |
| `color.danger` | `ColorScheme.error` |
| `color.danger-soft` | `ColorScheme.errorContainer`. Not on the Glasshouse sheet, kept for the error container |
| `color.air-peach`, `air-lilac`, `air-sky`, `air-butter` | `AppColors.airPeach`, `airLilac`, `airSky`, `airButter`: mesh lights of the Air ground (lilac is the worst backdrop for text) |
| `color.air-tint-morning`, `-day`, `-evening`, `-night`, `decor.air-tint` | `AppColors.airTintMorning` to `airTintNight`: the tint of each `AppDaypart`; `AirLights.of` leans each mesh light towards it by `AppDecor.airTint` (30%) |
| `color.glass` | `AppColors.glass`: tint of the Glass material, white at 52% (10% at night), written `#RRGGBBAA` in the JSON |
| `color.foil-sky`, `foil-butter`, `foil-plate`, `foil-sheen` | `AppColors.foilSky`, `foilButter` (the two pale stops of the code card foil, between iris-soft, ember-soft and mint-soft), `foilPlate` (the plate under the code, white at 70%), `foilSheen` (the heart of the sheen band, white at 85%) |
| `color.iris-deep`, `on-iris-muted` | `AppColors.irisDeep` (links and iris text on Glass, the liquid fill), `onIrisMuted` (secondary text on iris) |
| `color.ember`, `ember-ink`, `ember-soft`, `ember-edge` | `AppColors.ember` (late or waiting, a fill with `on-light` text, such as the count of `AppBadge`), `emberInk` (in-use text, ring and lock, the busy `AppStatusDot` and the stale `AppFreshnessBar`; also `ColorScheme.tertiary`), `emberSoft` (fill of something in use and of a task bubble; also `tertiaryContainer`), `emberEdge` (the decorative rim of a task bubble, ember-soft a quarter of the way to ember at night; ember-ink keeps 4.5:1 on it) |
| `color.mint`, `mint-ink`, `mint-soft` | `AppColors.mint` (free or done, a fill or glow with `on-light` text; the edge of a home `RoomTile`), `mintInk` (the home `AppStatusDot` and the `AppFreshnessBar` until stale, where a small mark needs 3:1; also `ColorScheme.secondary`), `mintSoft` (also `secondaryContainer`) |
| `light.*` | `AppColors.lights` (rose, azure, amber, teal), `AppColors.lightAt(joinOrder)`: member lights, wrapping after four. `AppPebble` paints them as orbs with `LightDecoration` |
| `color.on-light` | `AppColors.onLight`: initials and ring on a member light, text on mint or ember. Ink in both themes, because those fills stay bright at night |
| `font.numeral`, `display`, `headline`, `title` | `TextTheme.displayLarge` (Unbounded 800, 64/64, -3 tracking: the one huge number of a screen, the only iris text on Air), `displayMedium` (Unbounded 800, 30/36, -1), `headlineSmall` (Unbounded 800, 28/32, not on the specimen), `titleLarge` (Unbounded 700, 18/24) |
| `font.body-lg`, `body`, `caption` | `TextTheme.bodyLarge` (Figtree 500, 17/24), `bodyMedium` (Figtree 500, 15/22, not on the specimen), `bodySmall` (Figtree 500, 13/18) |
| `font.label`, `label-sm` | `TextTheme.labelLarge` (Figtree 700, 15/20: names, button labels, the button themes), `labelMedium` (Figtree 700, 14/18, not on the specimen: room names, chips, top bar actions) |
| other `TextTheme` slots | No token: Material's geometry in Figtree (`ThemeData.fontFamily`), except `labelSmall`, which is `font.nav-label` (Material's 11 px is under the 12 px floor of reading text) |
| `font.code` | `AppTypography.code` (Unbounded 700, 26/32, 3 px tracking): the code of `CodeCard`. No `TextTheme` slot |
| `font.loader-label` | `AppTypography.loaderLabel` (Unbounded 600, 15/22): the short line under `AppHouseLoader`. No `TextTheme` slot |
| `font.plan-price` | `AppTypography.planPrice` (Unbounded 700, 22/28): the price of an option of `PlanSelector`. No `TextTheme` slot |
| `font.code-input` | `AppTypography.codeInput` (Figtree 700, 28/32): one character per cell of `AppCodeInput`. Figtree, because six Unbounded digits do not fit the cells of a 360 px phone at text scale 2.0. No `TextTheme` slot |
| `space.xs` to `xxl` | `AppSpacing.xs`, `sm`, `md`, `lg`, `xl`, `xxl` (4, 8, 16, 24, 32, 48) |
| `radius.pill` | `AppRadius.pill` (9999, a stadium): everything tappable, buttons, chips, switches, the nav plate, ribbons, badges, the freshness bar |
| `radius.row`, `tile`, `sheet` | `AppRadius.row` (26: rows, fields, code cells, the snackbar), `tile` (32: tiles and cards), `sheet` (36: sheets and dialogs) |
| `radius.type-tile` | `AppRadius.typeTile` (28): the type tile of a tap-first picker (`AppTypeTile`), as on the Items · empty artboard, between the row and tile steps |
| `radius.selectable-tile` | `AppRadius.selectableTile` (24): the selectable tile of a multi-choice picker (`AppSelectableTile`), just under the row step |
| `radius.orb`, `radius.pebble` | `AppRadius.orb(size)` (a circle: glyph tiles, member orbs, the outline of `AppPebble`), `AppRadius.pebble(size)`. A focus ring around a text, which has no shape, is rounded by its own width (`size.border-emphasis`) |
| `elevation.sheet` | `AppShadows.sheet` (`sheetNight` at night) |
| `elevation.flat` | `AppSizes.hairline` (1px `colorScheme.outlineVariant` border): the hairline of Clay |
| `elevation.clay` | `AppShadows.clay` (`0 10 28`, iris-deep at 10%). `AppClay` and `ClayDecoration` paint Clay with it, the `flat` hairline and clay; sunken Clay is clay-sunken with neither, and with high contrast both take an ink-muted (`outline`) hairline. At night `clayNight` (night-black violet at 40%) |
| `elevation.glass`, `glass-border` | `AppShadows.glass` (`0 14 34`, iris-deep at 16%), `glassInset` (inner top highlight, white at 95%, and inner bottom edge, ink at 6%), `glassBorder` (1 px, white at 92%). At night `glassNight` (50%), `glassInsetNight` (white 14%, night-black 35%) and `glassBorderNight` (white 22%); read them through the `*For(brightness)` helpers |
| `material.glass-blur`, `glass-saturation` | `AppMaterials.glassBlur` (22, the blur sigma of the backdrop under Glass, never more), `glassSaturation` (1.7, applied after the blur, as CSS `blur(22px) saturate(1.7)`): `GlassSurface.filter` composes both. Glass paints `AppShadows.glass` outside its shape only, as a CSS `box-shadow` |
| `material.glass-lens-band`, `glass-lens-strength` | `AppMaterials.glassLensBand` (16, the width of the band along the edges of Glass where the tier 2 lens bends the backdrop; the middle of the pane is not touched), `glassLensStrength` (5, how far the lens takes the backdrop from on the edge itself, fading to nothing at the inner end of the band): `GlassLens` passes both to `glass_lens.frag` |
| `elevation.light` | `AppShadows.light(color)`: glow `0 10 30` of a member light at 55% under a 2 px white ring at 90% (at night `lightNight`: the same glow under a ring of white at 40%) |
| `elevation.light-fill` | `AppShadows.lightFill(color)`: radial gradient of the Light material, white (`lightHighlight`) at `lightHighlightAt` (32% / 26%) to the colour of the light from `lightCore` (52%) to the farthest corner. `AppLight` and `LightDecoration` paint it with `elevation.light` |
| `elevation.nav-active` | `AppShadows.navActive` (`0 8 20`, iris at 45%), `navActiveInset` (inner top highlight, white at 35%): the active nav pill and an iris action |
| `motion.*` | `AppMotion.<name>` (a `Duration`), `<name>Curve` and `<name>Reduced` (a `ReducedMotion`: a fade of its duration, or `none`, where a transition jumps to its end and a loop stays at rest), one per row of the motion spec. `AppMotion.values`, `curves` and `reduced` hold them by JSON name. Most reduce to `AppMotion.reducedFade` (150 ms) |
| `motion.presence`, `presence-orb`, `in-use` | `AppMotion.presence` (the light pool of the presence switch), `presenceOrb`, `inUse` (the breathing "in use" loop) |
| `motion.spin`, `snackbar` | `AppMotion.spin` (one turn of a loading spinner), `snackbar` (enter and exit of `AppSnackbar`) |
| `motion.nav-content-out`, `nav-content-in`, `room-outline` | Tab change content (90 ms out, 210 ms in, decelerate), the floor outline of a selected room (250 ms ease) |
| `motion.row-change`, `content-swap`, `reveal` | `AppMotion.rowChange` (220 ms ease-out, the rows of `AppListTransition`), `contentSwap` (200 ms ease-out, `AppContentSwap`), `reveal` (200 ms ease-out, `AppReveal`). Reduced, each is a fade and nothing moves or changes size over time |
| `motion.liquid-*` | `liquidRise` (700 ms ease-out cubic), `liquidWave` to `liquidWaveMax` (the idle wave loop, 6 to 7 s), `liquidDrain` (500 ms ease-in cubic), `liquidCool` (300 ms, iris to clay) |
| `motion.wiggle`, `bubble-pop` | `wiggle` (600 ms by `wiggleAngle` 2.5 degrees, every `wiggleEvery` 6 s, `wiggleTimes` 3), `bubblePop` (420 ms `Cubic(0.3, 0, 0.8, 0.15)`) |
| `motion.float`, `air-drift`, `sheen` | Idle life: `float` to `floatMax` (by `floatDistance` 3 px), `airDrift` to `airDriftMax` (the loops of the Air pools, their time advanced once per `airDriftFrame`, 66 ms), `sheen` (the band crosses the code card in the first `sheenSweep`, 55%, of each 5 s loop, then rests off it) |
| `motion.loading-dash`, `loading-scan`, `shimmer` | Loading: the marching dashes of `AppHouseLoader` (two dash periods per loop), its scan band (alternating), the shimmer of `AppSkeleton` |
| `spring.*` | `AppMotion.<name>Spring`, an `AppSpring`: a `SpringDescription` of mass 1 from a stiffness and damping ratio, with its `reduced` motion. `AppMotion.springs` holds them by JSON name. Named by role: `press` (380 / 0.6, scales to `pressScale` 0.94; reduced, opacity dips to `pressReducedOpacity` 0.7 for 100 ms), `pop` (380 / 0.6, from `popFromScale` 0.86), `appear` (380 / 0.7), `glide` (380 / 0.8, reduced to none), `toggle` (300 / 0.7), `reflow` (200 / 0.8, reduced to none) |
| `target.min` | `AppSizes.minTarget` (48 hit area), `AppSizes.minDrawn` (44 drawn) |
| `size.control-md`, `control-lg` | `AppSizes.controlMd` (44), `controlLg` (52): heights of buttons, chips and fields |
| `size.glyph-md`, `glyph-lg` | `AppSizes.glyphMd` (16), `glyphLg` (18): icon or spinner beside a label |
| `size.glyph-action`, `glyph-nav` | `AppSizes.glyphAction` (20), `glyphNav` (22): icon of a top bar action or a sheet close, and of a navigation destination or the back arrow |
| `size.nav-plate-padding` | `AppSizes.navPlatePadding` (14): horizontal padding of the plate behind a navigation icon |
| `size.sheet-handle-width`, `sheet-handle-height` | `AppSizes.sheetHandleWidth` (40), `sheetHandleHeight` (4): drag handle of a sheet |
| `size.illustration-width`, `illustration-height`, `illustration-stroke` | `AppSizes.illustrationWidth` (300) and `illustrationHeight` (150): the box of the illustration of `AppEmptyState`, which shrinks to fit a narrower panel; `illustrationStroke` (1.6): its dashed outline and the outline of its details, in screen pixels, with the dashes of `size.wire-dash` and `wire-dash-gap` |
| `size.spinner-md`, `spinner-lg` | `AppSizes.spinnerMd` (12), `spinnerLg` (13.5): the ring of a spinner, drawn in a glyph box |
| `size.dash`, `dash-gap` | `AppSizes.dash` (4), `dashGap` (3): dash pattern of a 1 px dashed border, scaled by the border width |
| `size.pebble-xs` to `pebble-xl` | `AppSizes.pebbleXs` to `pebbleXl` (28, 36, 44, 56, 72): sides of `AppPebble` |
| `font.pebble-xs` to `pebble-xl`, `pebble-xs-pair` | `AppTypography.pebbleXs` to `pebbleXl` (Figtree 700, 12, 14, 15, 20 and 28, since Unbounded is too wide for two initials; `pebbleXsPair` is 10 px, for two initials on the smallest pebble; line height equal to size, except 12 for the 15 px one so it clears the badges of a 44 px pebble): initials of `AppPebble` |
| `size.orb-sm`, `orb-md`, `orb-lg`, `font.orb-md`, `orb-lg` | `AppSizes.orbSm`, `orbMd`, `orbLg` (32, 48, 88): the orb sizes of the artboards, `AppPebbleSize.s32`, `s48`, `s88`. Their initials: `font.pebble-xs` (12) on 32, `AppTypography.orbMd` (Figtree 700, 18 on a 16 line, so the line box clears the badges of a 48 px orb) and `orbLg` (34/34) |
| `size.pebble-badge`, `pebble-badge-glyph`, `pebble-badge-offset` | `AppSizes.pebbleBadge*`: away and admin badges (20 circle, 11 glyph), drawn from s44 up, and how far they hang outside |
| `size.border-dashed` | `AppSizes.borderDashed` (1.5): dashed outline of an invited pebble |
| `size.dot`, `dot-unread` | `AppSizes.dot` (8), `dotUnread` (10): `AppStatusDot` |
| `size.badge-count`, `badge-count-padding` | `AppSizes.badgeCount` (18, smallest side), `badgeCountPadding` (5): `AppBadge` |
| `font.badge-count`, `badge-label` | `AppTypography.badgeCount` (12, 600, 18 line), `badgeLabel` (12, 600, 16 line): text of `AppBadge` |
| `font.nav-label` | `AppTypography.navLabel` (600, 12/16): label under a navigation icon (also the labels of `NavigationBarThemeData`), and `TextTheme.labelSmall` |
| `font.ring-label` | `AppTypography.ringLabel` (700, 15, line height equal to size): label in the middle of `AppProgressRing` |
| `size.ring`, `ring-stroke` | `AppSizes.ring` (56, grows with a large label), `ringStroke` (4): `AppProgressRing` |
| `progress.ring-sweep`, `ring-breathe` | `AppProgress.ringSweep` (0.3 of the circle, the arc of an in-use ring), `ringBreatheOpacity` (0.4, lowest opacity while it breathes) |
| `progress.freshness-*` | `AppProgress.freshnessFresh`, `Recent`, `Fading`, `Stale` (1, 0.85, 0.6, 0.25): how much of the freshness bar is filled. `maxAgeDays` (0, 2, 6) is the oldest age in calendar days of each tier |
| `size.freshness-bar` | `AppSizes.freshnessBar` (4): height of `AppFreshnessBar` |
| `size.row`, `row-tall` | `AppSizes.row` (64), `rowTall` (72), both grow with their text: least height of the content of a list row (`MemberRow`, `TaskRow`; a standalone Clay row adds 4 above and below), and of a row of room tiles in the room draw |
| `size.row-tile` | `AppSizes.rowTile` (48): the round glyph tile of a Clay row, the task tile of `TaskRow` with its freshness ring and the kind circle of the event tile of `EventRibbon` |
| `size.beacon` | `AppSizes.beacon` (34): glyph tile or breathing ring of `ItemBeacon` |
| `size.beacon-lg`, `beacon-lg-glyph`, `item-tile` | `AppSizes.beaconLg` (40), `beaconLgGlyph` (22): glyph tile or busy ring of the liquid timer tile (a large `ItemBeacon`), and the glyph inside it; `itemTile` (204): least height of that tile, so a grid row lines up |
| `size.liquid-wave-amplitude`, `liquid-wave-length` | `AppSizes.liquidWaveAmplitude` (4), `liquidWaveLength` (84): how far the surface of `AppLiquidFill` rises and falls around its level, and the length of one wave (half a dashboard tile, as on the artboards) |
| `size.border-room` | `AppSizes.borderRoom` (1.5): border of a `RoomTile`, solid or dashed |
| `size.wire-stroke`, `wire-dash`, `wire-dash-gap` | `AppSizes.wireStroke` (1.2), `wireDash` (5), `wireDashGap` (5): the dashed outline of `AppHouseLoader`, in screen pixels |
| `size.house-loader-width`, `house-shadow-blur` | `AppSizes.houseLoaderWidth` (344): widest the house of `AppHouseLoader` draws, shrinking to a narrower column; `houseShadowBlur` (14): the blur sigma of the glow under it |
| `size.border-control` | `AppSizes.borderControl` (1.5): ink border of an outlined control, the secondary `AppButton` |
| `size.ribbon` | `AppSizes.ribbon` (28, grows with its text): least height of an `EventRibbon` |
| `size.calendar-day`, `calendar-band`, `calendar-marker`, `calendar-ribbon` | `AppSizes.calendarDay` (38, grows with its number): the disc of a day of `CalendarMonth` (today, the lens); `calendarBand` (16): the band under the discs of a week, where its ribbons go; `calendarMarker` (6): the dot of a one-day event that is not an absence; `calendarRibbon` (7): the height of a ribbon, a lane being a ribbon and a hairline, so two lanes fit the band |
| `size.activity-tile` | `AppSizes.activityTile` (40): glyph tile of `ActivityRow` |
| `size.code-tile` | `AppSizes.codeTile` (40): the round glyph tile beside the title of `CodeCard` |
| `size.type-tile`, `type-tile-glyph` | `AppSizes.typeTile` (92, grows with its text): least height of `AppTypeTile`; `typeTileGlyph` (40): its round iris-soft glyph plate |
| `size.selectable-badge`, `step-segment` | `AppSizes.selectableBadge` (22): the round check badge in the corner of `AppSelectableTile`; `stepSegment` (6): the height of a segment of `AppStepProgress` and the gap between segments, its radius half of it |
| `size.feature-tile`, `plan-option` | `AppSizes.featureTile` (40): the round glyph tile of a `FeatureRow`; `planOption` (96, grows with its text): least height of an option card of `PlanSelector` |
| `size.presence-switch` | `AppSizes.presenceSwitch` (60): height of the Glass `PresenceSwitch` (it grows with its text) and side of the round `KnockButton` beside it |
| `size.nav-tab`, `nav-inset`, `float-button` | `AppSizes.navTab` (56): a tab of the floating nav bar and its active pill; `navInset` (6): the padding of the Glass of the nav bar around its tabs; `floatButton` (48): a floating round button (back, add) |
| `size.knock-ring` | `AppSizes.knockRing` (24): the ring `KnockButton` shows in place of its glyph while it waits |
| `size.dialog-max-width` | `AppSizes.dialogMaxWidth` (560): widest an `AppConfirmDialog` grows on a tablet or in landscape |
| `size.border-emphasis`, `focus-ring` | `AppSizes.borderEmphasis` (2, selected, focus and error borders), `focusRing` (4, iris-soft ring around a focused field) |
| `size.code-cell-width`, `code-cell-height` | `AppSizes.codeCellWidth` (56), `codeCellHeight` (60) |
| `state-layer.*` | `AppStateLayers`: ink opacity over a fill when pressed (primary 12%, surface 8%, danger 16%) and the spinner track (35%). The surface ink of `pressed-secondary` is reused for the hover and focus of a snackbar action over its own soft primary |
| `opacity.disabled-inverse-label` | `AppOpacity.disabledInverseLabel` (65%): a label on the inverse surface, such as a snackbar action, when its control is disabled. It keeps 4.5:1 in both themes |
| `decor.room-edge` | `AppDecor.roomEdge` (35%): glow ring of a home `RoomTile` and edge of an occupied one, a share of the mint or ember-ink color. Decoration only, it carries no meaning |
| `decor.liquid-back`, `liquid-tint` | `AppDecor.liquidBack` (45%): the back wave of `AppLiquidFill`, behind the front one, as a share of the liquid's colour; `liquidTint` (24%): the liquid of someone else's item on Clay, as a share of the holder's light (iris without a holder) over clay |
| `decor.ribbon-edge` | `AppDecor.ribbonEdge` (30%): the 1 px edge of a ribbon or a dot of `CalendarMonth`, on-light over its light at this share, so the palest light (amber) keeps 3:1 against clay |
| `decor.wire-face`, `wire-floor`, `scan-band`, `house-shadow` | `AppDecor.wireFace` (28%) and `wireFloor` (40%): the fill of a face and of a floor of `AppHouseLoader`, as a share of clay; `scanBand` (16%) its scan band, as a share of iris; `houseShadow` (10%) the glow under it, as a share of iris-deep |
| `decor.illustration-top`, `illustration-front`, `illustration-side`, `illustration-shadow` | The illustration of `AppEmptyState`: the top (85%) and front face (55%) of a missing box as shares of clay, its side face (70%) as a share of iris-soft, and the glow under the scene (14%) as a share of iris-deep, a radial gradient, never a blur |
| `decor.house-*`, `size.house-edge` | The static layer of `Glasshouse`, as shares of theme colours: `houseGlow` (22% iris-deep, the glow under it, a radial gradient), `houseSlab` (75% clay, the slab top), `houseFloor` (86% clay, floors), `houseWallTop` and `houseWallBottom` (95% clay to 55% air-lilac, the gradient of a glass wall), `houseFront` and `houseSide` (35% and 18% iris over the colour of a top: the front and side faces of a box), `houseWindow` (16% ink, an unlit bedroom pane), `houseSky` (45% air-sky, a sky pane) and `houseEdge` (95% white, the edge of every face and floor), `AppSizes.houseEdge` (0.7) wide at the artboard's scale |
| `decor.house-window-lit`, `house-pool`, `house-pool-breathe`, `house-orb-glow` | The animated layer of `Glasshouse`: `houseWindowLit` (70% of the white of glass, a lit pane of a room that glows), `housePool` (80% of a member light, the centre of their light pool, a radial gradient), `housePoolBreathe` (55%, the lowest opacity of a pool while it breathes; it rests at full under reduce motion) and `houseOrbGlow` (40% of a light, the glow around an orb or a late beacon, a radial gradient instead of the artboard's blur) |
| `decor.house-outline`, `size.house-outline` | The floor outline of the selected room of `Glasshouse`: `AppDecor.houseOutline` (10% iris, the fill inside it) and `AppSizes.houseOutline` (2.4, its iris stroke at the artboard's scale, scaling with the house) |
| `size.bubble-min`, `bubble-max` | `AppSizes.bubbleMin` (120) and `bubbleMax` (190): the diameter of a task bubble on its first day of waiting and from `TaskBubbles.fullSizeDays` (14) on, linear in between |
| `size.callout-width` | `AppSizes.calloutWidth` (188), the least width of the Glass callout of the selected room of `Glasshouse`, as on the Dashboard artboard |
| `decor.skeleton`, `skeleton-edge` | `AppDecor.skeleton` (50%): the fill of `AppSkeleton` and its fixed fill under reduce motion, `skeletonEdge` (85%) its 1 px edge, as shares of clay (white in the light theme, as on the artboard; night-raise at night) |

### Component themes

`CompappTheme` styles the Material widgets through component themes, so a raw Material widget the app uses without a wrapper looks Glasshouse, and atoms wrap those widgets with the Compapp API instead of redrawing them. Everything tappable is a pill or a circle; containers step 26, 32, 36.

| Theme | File | Look |
|-------|------|------|
| `FilledButtonThemeData`, `OutlinedButtonThemeData`, `TextButtonThemeData` | `control_themes.dart` | Pills: filled 52 tall in primary, outlined 52 tall in clay with an outline border, text 44 tall with primary text |
| `SegmentedButtonThemeData` | `control_themes.dart` | A pill of clay segments, 44 tall, outline border. Selected is primary-soft (Material's default is the secondary container, mint) |
| `FloatingActionButtonThemeData` | `control_themes.dart` | A primary circle (a pill when extended) |
| `ChipThemeData` | `control_themes.dart` | A pill: clay with an outline border, selected primary-soft with a primary border, disabled sunken |
| `SwitchThemeData` | `control_themes.dart` | A pill track: primary when on, sunken with an outline border when off |
| `InputDecorationThemeData` | `control_themes.dart` | Clay fill (sunken when disabled), outline border, `radius.row` (26), 52 tall. Focus and error use 2 px |
| `TextSelectionThemeData` | `control_themes.dart` | Primary caret and handles, primary-soft selection |
| `ProgressIndicatorThemeData` | `control_themes.dart` | Primary on a primary-soft linear track (Material's default track is the secondary container, mint) |
| `AppBarThemeData` | `surface_themes.dart` | On Air like the page, ink content, the title in `font.title` |
| `NavigationBarThemeData` | `surface_themes.dart` | Clay, with a primary-soft pill edged in primary under the selected icon, and `font.nav-label` labels. A theme cannot paint Glass, so a raw `NavigationBar` keeps this v1 bar; `AppNavBar` is the floating Glass one |
| `DialogThemeData`, `DatePickerThemeData`, `TimePickerThemeData` | `surface_themes.dart` | Clay with `radius.sheet` (36). The dialog title is `font.title` and the message `font.body`, as in `AppConfirmDialog` |
| `BottomSheetThemeData` | `surface_themes.dart` | Clay with `radius.sheet` (36) top corners and the handle of `SheetHeader` |
| `SnackBarThemeData` | `surface_themes.dart` | Floating on the inverse surface with `radius.row` (26): a pill on one line, a row when it wraps. A theme cannot paint Glass, so a raw `SnackBar` keeps this v1 bar; `AppSnackbar` is the Glass one |
| `TooltipThemeData` | `surface_themes.dart` | A pill (`radius.pill`) on the inverse surface with `labelSmall` text, at least 32 tall, its `verticalOffset` 32 so it clears a 48 button |
| `CardThemeData`, `PopupMenuThemeData`, `DividerThemeData` | `surface_themes.dart` | A clay card with the `elevation.flat` hairline and `radius.tile` (32), a clay menu with `radius.row`, `line` dividers |

Glass and the glow shadows are not part of these themes: components paint them through `AppClay`, `AppLight` and, with [#55](https://github.com/6Pi-Devs/Compapp-design/issues/55), Glass.

A component theme sets colors, shapes, sizes and text styles only. It must not remove feedback or change the layout of raw Material widgets (no transparent overlays, no `NoSplash`, no label padding or checkmark changes): atom-specific behavior goes in the atom's own widget-level style. A raw button gets Material's own pressed overlay on the token background. `AppButton` draws pressed as a fill (the ink layer blended over the base color) in its own style, so a `WidgetStatesController` holding `WidgetState.pressed` renders it without a gesture, which is how stories and goldens show it. Button heights are minimums, with vertical padding, so a button grows with a large label. Keyboard focus on buttons is a 2 px ink ring drawn outside the shape: Material buttons do not clip it, but a parent that clips (`ClipRect`, a scroll view without padding) will, so leave `AppSizes.borderEmphasis` of room around a button inside one.

`ColorScheme` slots with no token are filled explicitly. Only `shadow`, `scrim` and the `*Fixed` slots keep Flutter's defaults:

| Slot | Value | Why |
|------|-------|-----|
| `secondary`, `onSecondary`, `secondaryContainer`, `onSecondaryContainer` | mint-ink, on-iris, mint-soft, ink | Secondary is the free or done signal. The one accent stays primary: the themes above keep the Material widgets that default to the secondary container (segmented button, progress track, navigation indicator) on primary-soft |
| `tertiary`, `onTertiary`, `tertiaryContainer`, `onTertiaryContainer` | ember-ink, on-iris, ember-soft, ink | Tertiary is the in-use, late or waiting signal |
| `onPrimaryContainer`, `onErrorContainer` | ink | Text on soft fills uses ink |
| `onError` | on-iris | Danger is light at night, so it needs dark text, like iris |
| `surfaceContainerLow` | clay | Material cards and drawers use clay |
| `inverseSurface`, `onInverseSurface` | ink, air | Snackbars invert the page |
| `inversePrimary` | iris-soft | Passes 4.5:1 on the inverse surface in both themes |
| `surfaceTint` | transparent | No Material tint over surfaces |

The Glasshouse shadows are coloured glow: clay and glass drop violet shadows (iris-deep at 10% and 16%), the sheet ink at 18%. At night those would vanish or lighten the ground, so they become night-black violet (#05030F at 40%, 50% and 55%), the glass edge white at 22% instead of 92%, its top highlight white at 14% and its bottom edge night-black at 35% ([#79](https://github.com/6Pi-Devs/Compapp-design/issues/79)). The glow of `nav-active` and of `light` reads on both grounds and is the same. The white ring of `light` (the 2 px layer of `elevation.light`, the ring of an orb and of an ember count badge) dims to white at 40% at night (`lightRingNight`, chosen with `lightFor` and `lightRingFor`), so it does not glare on the night ground; the specular highlight of `light-fill` stays white in both themes. `BoxShadow` has no inset, so the inner highlights are separate `*Inset` lists that the material painting them draws inside its shape.

## Catalog publishing

`.github/workflows/widgetbook-pages.yml` publishes the catalog to `https://6pi-devs.github.io/Compapp-design/` with GitHub Pages. It runs on pushes to `main` that touch `lib/`, `widgetbook/`, `fonts/`, `shaders/`, the pubspec files or the workflow itself, and on demand (`gh workflow run widgetbook-pages.yml --ref main`).

- It fails closed: it only builds on `main`, and it waits for a successful `ci.yml` push run on the same commit before it deploys. A missing, cancelled or red run stops it.
- `widgetbook/web/index.html` must keep `<base href="$FLUTTER_BASE_HREF">`: the workflow sets the sub-path with `--base-href`.
- One-time repo setting: Settings, Pages, Build and deployment, Source: "GitHub Actions". Check it with `gh api repos/6Pi-Devs/Compapp-design/pages` (404 means Pages is not enabled yet).
- Deploys do not create tags or releases: the catalog always shows `main`.

## Releases

Releases are semver git tags `vX.Y.Z`, each with a GitHub Release. The tag is the only version: `pubspec.yaml` has no `version`, and there is no changelog. The app pins a tag in its `pubspec.yaml`:

```yaml
compapp_design:
  git:
    url: https://github.com/6Pi-Devs/Compapp-design.git
    ref: vX.Y.Z
```

The next version is computed from the non-merge commits (subjects and footers) since the highest `vX.Y.Z` tag merged into `main`, starting from `0.0.0` when there is no tag. Prerelease and malformed tags (`v0.2.0-rc1`, `v1.2`) are ignored. Only well-formed Conventional Commits count: `type(scope): description` with the colon directly after the type or scope and one space after it. `feat:x`, `feat : x` and `feat!(x):` count as plain patch commits.

| Commits since the last tag | Bump |
|----------------------------|------|
| Breaking change: a renamed or removed public token, widget or prop. Mark it with `!` in the subject (`feat(button)!: rename prop`). A `BREAKING CHANGE:` footer counts too, as long as only footer lines (`Key: value`, such as `Signed-off-by:`) follow it | major from `1.0.0`, minor while the version is `0.x` |
| Any `feat` | minor |
| Anything else (`fix`, `refactor`, `perf`, `docs`, `test`, `ci`, `chore`, `build`, `style`) | patch |

`tool/next_version.dart` implements the rule and `test/tool/next_version_test.dart` covers it. Preview the next version locally with `git fetch --tags && dart tool/next_version.dart`. It exits non-zero when there is nothing to release or when the computed tag already exists.

PRs are merged with merge commits, so two things use different sources:

- The version bump reads the commits inside the PR (merge commits are skipped).
- The GitHub release notes list the merged PR titles since the previous tag.

Give the PR a Conventional Commit title that carries the highest type among its commits (`feat` if any commit is a `feat`, and `!` if any is breaking), so the notes and the version agree.

To release, from `main`:

1. Wait for the CI run on the commit you are releasing to succeed. A later push cancels pending push runs, so if that run was cancelled, re-run it first. The workflow refuses to release a commit whose `ci.yml` push run is missing, running or not green, dry runs included.
2. Optionally preview the version: `gh workflow run release.yml --ref main -f dry_run=true`.
3. Run the Release workflow: `gh workflow run release.yml --ref main`, or the Actions tab, Release, Run workflow, branch `main`. It also fails when there are no commits since the last tag or when the computed tag already exists. The `main`-only check is advisory: a branch carries its own copy of `release.yml`, so it stops a mistaken dispatch, not a deliberate one.
4. The workflow tags the commit and creates the GitHub Release with generated notes.
5. In the app, bump the `ref` in its `pubspec.yaml`, run `flutter pub get`, and commit `pubspec.yaml` and `pubspec.lock`.

## Comments

Code explains itself through names. Keep comments rare.

- No commented-out code.
- No TODO without an issue reference (`// TODO(#123): ...`).
- Add a short `///` on a class only when its contract is not obvious from its name.

## Definition of Done

- [ ] Import rules respected, names follow [Naming](#naming)
- [ ] No `Color(0x...)` outside `lib/src/tokens/`, no magic numbers, no hardcoded strings
- [ ] `components.json` entry added or updated, manifest test green
- [ ] Use cases for every variant x state plus one `playground` with a knob for every prop, CI goldens committed, `widgetbook` analyze and test green
- [ ] Tokens changed in JSON and Dart together, parity test green
- [ ] Format check (as CI) clean and `flutter analyze --fatal-infos` reports 0 issues
- [ ] No generated files committed
- [ ] Conventional Commit messages and PR title (the release notes are built from PR titles)
