import 'package:compapp_design/src/atoms/app_badge.dart';
import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/atoms/app_glass_group.dart';
import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/atoms/app_pebble.dart';
import 'package:compapp_design/src/foundation/fit_word.dart';
import 'package:compapp_design/src/foundation/glass_group_registry.dart';
import 'package:compapp_design/src/foundation/text_scale.dart';
import 'package:compapp_design/src/foundation/title_action.dart';
import 'package:compapp_design/src/foundation/title_buttons.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/member_view.dart';
import 'package:compapp_design/src/models/top_bar_action.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Which bar it is: the greeting of the home tab, the bar of a pushed screen,
/// or the bar of another tab.
enum AppTopBarVariant { home, pushed, tab }

/// The bar on top of a screen, on the Air ground: a Display title and round
/// Glass buttons that float over the page.
///
/// The greeting of the home bar stays `font.title`: `AppHomeShell` keeps the
/// bar on screen at every text scale, and a Display greeting at 2.0 would push
/// its buttons off a small phone.
///
/// [AppTopBar.home] is the greeting of the home tab: an optional [caption]
/// (the home's name) over the title ("Evening, Ana"), an optional subtitle,
/// the activity bell, a Glass button with its unread count, and the account
/// pebble. The pebble is drawn from [me], the signed-in member (initials and
/// join order: the account is yours by definition, so the pebble has no "you"
/// ring), and the button that holds it is named by [accountLabel], the name of
/// the action ("Your account"), not by the member: `MemberView.semanticLabel`
/// describes a person and is not read here. [me] is required: the home bar
/// belongs to a signed-in member.
///
/// The [caption] of the home bar can be a button: with a [captionLabel] it is
/// a text button with a forward chevron that calls [onCaption] (the app opens
/// the home's options), 48 tall and first in the focus order. It is read as
/// the caption, a button, with [captionLabel] as the hint of what it does
/// ("Home options"). A null [onCaption] with a [captionLabel] shows it
/// disabled (while the home is being left).
///
/// [AppTopBar.tab] is the bar of the other tabs: the title, an optional
/// subtitle and up to three [actions], round buttons of `size.float-button`
/// (48), Glass unless an action is primary. The actions move under the title
/// when a word of the title or the subtitle does not fit beside them. A word
/// of the title wider than the whole bar shrinks it just enough to fit, so no
/// word breaks.
///
/// [AppTopBar.pushed] shows a round Glass back button beside the title and, at
/// the end, either an optional text action such as "Mark all as read" or up to
/// two round [actions], never both. The round actions also move under the
/// title when its longest word does not fit beside them. When that word does
/// not fit beside the back button (and the text action), the title takes the
/// full width on a row under it, and a word wider than that shrinks the title
/// just enough to fit, so no word breaks.
///
/// Each of the [actions] of the pushed and tab bars shows its spoken label as a
/// tooltip.
///
/// The Glass buttons of a bar share one backdrop: the bar puts them under an
/// `AppGlassGroup` of their own, so they count towards the bar's three
/// surfaces, not the screen's. With reduce transparency or high contrast they
/// are Clay.
///
/// Every string is a prop, and so is every spoken label: [activityLabel]
/// carries the unread count in words ("Activity, 3 unread"), because the badge
/// on the bell is only a visual copy of it and is merged into the button.
/// Spoken labels are never empty.
///
/// The bar is its own semantics group, so it keeps its parts apart under a
/// grouping parent such as a `Card` or a list item. The title is a heading
/// node of its own (and names the route that shows the bar when [namesRoute]
/// is set: a screen's bar does, a bar inside a card or a sheet does not),
/// and the parts are read in order: the caption, the title, the subtitle, then
/// the buttons (the title, the back button, the action, on the pushed bar).
/// The buttons are 48. The bar has no router and no timers: the app passes the
/// callbacks. A null [onAction] disables the action. It mirrors in
/// right-to-left text, back arrow included.
///
/// The bar takes the top inset of the screen (the status bar) into its own
/// padding, as Material's `AppBar` does, so it needs no `SafeArea` above it.
///
/// Text grows with the system text scale, so a long title wraps onto more lines
/// and the bar grows with it. The one limit is the title, which grows no
/// further than its longest word fits the width it has: that of the bar on the
/// pushed and tab bars, and on the home bar what its buttons leave, as they do
/// not move for a word of the greeting. From a scale of 1.3 the round buttons
/// of the bars, back aside, move to a row of their own under the title, so the
/// title keeps the width instead of breaking inside its words.
/// The count badge of the bell grows to the side of the glyph, never over it,
/// and the bell takes the room it needs.
class AppTopBar extends StatelessWidget {
  const new home({
    required this.title,
    required String this.activityLabel,
    required int this.unreadCount,
    required VoidCallback this.onActivity,
    required MemberView this.me,
    required String this.accountLabel,
    required VoidCallback this.onAccount,
    this.caption,
    this.captionLabel,
    this.onCaption,
    this.subtitle,
    this.namesRoute = false,
    super.key,
  }) : variant = AppTopBarVariant.home,
       actions = const [],
       backLabel = null,
       onBack = null,
       actionLabel = null,
       onAction = null,
       assert(unreadCount >= 0, 'An unread count cannot be negative'),
       assert(activityLabel != '', 'The bell needs a spoken label'),
       assert(accountLabel != '', 'The account button needs a spoken label'),
       assert(
         onCaption == null || captionLabel != null,
         'A caption button needs a captionLabel',
       ),
       assert(captionLabel != '', 'The caption button needs a spoken hint');

  const new tab({
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.namesRoute = false,
    super.key,
  }) : variant = AppTopBarVariant.tab,
       caption = null,
       captionLabel = null,
       onCaption = null,
       activityLabel = null,
       unreadCount = null,
       onActivity = null,
       me = null,
       accountLabel = null,
       onAccount = null,
       backLabel = null,
       onBack = null,
       actionLabel = null,
       onAction = null,
       assert(
         actions.length <= GlassGroupRegistry.maxSurfaces,
         'A tab bar has at most three round buttons',
       );

  const new pushed({
    required this.title,
    required String this.backLabel,
    required VoidCallback this.onBack,
    this.actionLabel,
    this.onAction,
    this.actions = const [],
    this.namesRoute = false,
    super.key,
  }) : variant = AppTopBarVariant.pushed,
       caption = null,
       captionLabel = null,
       onCaption = null,
       subtitle = null,
       activityLabel = null,
       unreadCount = null,
       onActivity = null,
       me = null,
       accountLabel = null,
       onAccount = null,
       assert(backLabel != '', 'The back button needs a spoken label');

  final AppTopBarVariant variant;
  final String title;

  /// Line over the title of the home bar: the home's name.
  final String? caption;

  /// Home only: what tapping the [caption] does, read as its hint ("Home
  /// options"). With it the caption is a button; null leaves it plain text.
  final String? captionLabel;

  /// Home only: called when the caption button is tapped. Null disables it.
  final VoidCallback? onCaption;

  /// Line under the title of the home and tab bars, such as who is home.
  final String? subtitle;

  /// The round buttons at the end of the bar: at most three on the tab bar, at
  /// most two on the pushed bar, where they exclude [actionLabel].
  final List<TopBarAction> actions;

  /// Spoken name of the bell, with the unread count in words.
  final String? activityLabel;

  /// Unread count on the bell. Zero draws no badge.
  final int? unreadCount;
  final VoidCallback? onActivity;

  /// The signed-in member the account pebble is drawn from.
  final MemberView? me;

  /// Spoken name of the account button, the action it does ("Your account").
  final String? accountLabel;
  final VoidCallback? onAccount;

  /// Spoken name of the back button of the pushed bar.
  final String? backLabel;
  final VoidCallback? onBack;

  /// Text of the optional action of the pushed bar.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Whether the title names the route that holds the bar, as the title of
  /// Material's `AppBar` does on Android: assistive technology then announces
  /// the title when the screen opens. The route itself must be a route scope,
  /// as any page route is.
  final bool namesRoute;

  static const double _gap = AppSpacing.sm + AppSpacing.xs;

  TextStyle get _titleStyle => variant == AppTopBarVariant.home
      ? AppTypography.title
      : AppTypography.display;

  /// Where the badge starts, measured from the start of the bell: the end
  /// edge of its glyph, so the badge sits beside the glyph and never covers
  /// it.
  static const double _badgeStart =
      (AppSizes.floatButton + AppSizes.glyphAction) / 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inset = MediaQuery.paddingOf(context).top;
    final text = Text(
      title,
      key: const Key('topBar.title'),
      style: _titleStyle.copyWith(color: scheme.onSurface),
    );
    final heading = Semantics(
      container: true,
      header: true,
      namesRoute: namesRoute,
      sortKey: const OrdinalSortKey(0),
      child: FitWord(child: text),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: switch (variant) {
        AppTopBarVariant.home ||
        AppTopBarVariant.tab => _withButtons(context, scheme, heading, inset),
        AppTopBarVariant.pushed => _pushed(context, heading, inset),
      },
    );
  }

  Widget _withButtons(
    BuildContext context,
    ColorScheme scheme,
    Widget heading,
    double inset,
  ) {
    final caption = this.caption;
    final subtitle = this.subtitle;
    final stacked = _largeText(context);
    final muted = TextStyle(color: scheme.onSurfaceVariant);

    final titles = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (caption != null && caption.isNotEmpty)
          if (captionLabel case final hint?)
            _captionButton(scheme, caption, hint)
          else
            Semantics(
              sortKey: const OrdinalSortKey(-1),
              child: Text(
                caption,
                key: const Key('topBar.caption'),
                style: AppTypography.caption
                    .copyWith(fontWeight: FontWeight.w600)
                    .merge(muted),
              ),
            ),
        heading,
        if (subtitle != null && subtitle.isNotEmpty)
          Semantics(
            sortKey: const OrdinalSortKey(1),
            child: Text(
              subtitle,
              key: const Key('topBar.subtitle'),
              style:
                  (variant == AppTopBarVariant.home
                          ? AppTypography.caption
                          : AppTypography.body)
                      .merge(muted),
            ),
          ),
      ],
    );
    final buttons = <Widget>[
      if (variant == AppTopBarVariant.home) ...[_bell(), _account()],
      ..._actionButtons(),
    ];
    final row = buttons.isEmpty
        ? null
        : AppGlassGroup(child: _buttonRow(buttons));

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        _gap + inset,
        AppSpacing.md,
        _gap,
      ),
      child: row == null
          ? Align(alignment: AlignmentDirectional.centerStart, child: titles)
          : variant == AppTopBarVariant.tab
          ? TitleButtons(
              title: titles,
              trailing: row,
              stacked: stacked,
              spacing: _gap,
              textDirection: Directionality.of(context),
            )
          : stacked
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titles,
                const SizedBox(height: _gap),
                Align(alignment: AlignmentDirectional.centerEnd, child: row),
              ],
            )
          : Row(
              children: [
                Expanded(child: titles),
                const SizedBox(width: _gap),
                row,
              ],
            ),
    );
  }

  bool _largeText(BuildContext context) =>
      TextScale.atLeast(context, TextScale.large, probe: _titleStyle.fontSize!);

  List<Widget> _actionButtons() => [
    for (final (index, action) in actions.indexed)
      MergeSemantics(
        key: Key('topBar.action.${action.id}'),
        child: Semantics(
          sortKey: OrdinalSortKey(2.0 + index),
          // The button is already named by the label: the tooltip is only
          // its visible copy.
          child: Tooltip(
            message: action.semanticLabel,
            excludeFromSemantics: true,
            child: AppButton.icon(
              icon: action.icon,
              semanticLabel: action.semanticLabel,
              onPressed: action.onPressed,
              variant: action.primary
                  ? AppButtonVariant.primary
                  : AppButtonVariant.glass,
            ),
          ),
        ),
      ),
  ];

  Widget _buttonRow(List<Widget> buttons) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: _gap,
    children: buttons,
  );

  Widget _captionButton(ColorScheme scheme, String caption, String hint) {
    // As the glass button: ink while it can be tapped, the muted ink of a
    // plain caption while disabled, which still reads at 4.5:1.
    Color ink(Set<WidgetState> states) => states.contains(WidgetState.disabled)
        ? scheme.onSurfaceVariant
        : scheme.onSurface;
    return MergeSemantics(
      child: Semantics(
        sortKey: const OrdinalSortKey(-1),
        hint: hint,
        child: TextButton(
          key: const Key('topBar.caption'),
          onPressed: onCaption,
          style: ButtonStyle(
            minimumSize: const WidgetStatePropertyAll(
              Size.square(AppSizes.minTarget),
            ),
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            alignment: AlignmentDirectional.centerStart,
            foregroundColor: WidgetStateProperty.resolveWith(ink),
            textStyle: WidgetStatePropertyAll(
              AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(caption)),
              const SizedBox(width: AppSpacing.xs),
              ExcludeSemantics(
                child: Builder(
                  builder: (context) => AppIcon(
                    AppIcons.forward,
                    size: AppSizes.glyphMd,
                    color: DefaultTextStyle.of(context).style.color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bell() {
    final unread = unreadCount!;
    return Stack(
      children: [
        MergeSemantics(
          key: const Key('topBar.activity'),
          child: Semantics(
            sortKey: const OrdinalSortKey(2),
            child: AppButton.icon(
              icon: AppIcons.bell,
              semanticLabel: activityLabel!,
              onPressed: onActivity,
              variant: AppButtonVariant.glass,
            ),
          ),
        ),
        // The badge is laid out beside the glyph, so the bell grows with it
        // instead of the badge covering the glyph at large text.
        if (unread > 0)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: _badgeStart),
            child: IgnorePointer(
              child: ExcludeSemantics(child: AppBadge.count(unread)),
            ),
          ),
      ],
    );
  }

  Widget _account() {
    final me = this.me!;
    final label = accountLabel!;
    return TextButton(
      key: const Key('topBar.account'),
      onPressed: onAccount,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.square(AppSizes.floatButton)),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(CircleBorder()),
      ),
      child: Semantics(
        label: label,
        sortKey: const OrdinalSortKey(3),
        excludeSemantics: true,
        child: AppPebble(
          initials: me.initials,
          joinOrder: me.joinOrder,
          semanticLabel: label,
          size: AppPebbleSize.s48,
        ),
      ),
    );
  }

  Widget _pushed(BuildContext context, Widget heading, double inset) {
    final actionLabel = this.actionLabel;
    final textAction = actionLabel != null && actionLabel.isNotEmpty;
    // Asserted here because a const constructor cannot read a list's length.
    assert(
      actions.length < GlassGroupRegistry.maxSurfaces,
      'A pushed bar has at most two round actions beside its back button',
    );
    assert(
      actions.isEmpty || !textAction,
      'A pushed bar has a text action or round actions, not both',
    );
    final back = MergeSemantics(
      key: const Key('topBar.back'),
      child: Semantics(
        sortKey: const OrdinalSortKey(1),
        child: AppButton.icon(
          icon: AppIcons.back,
          semanticLabel: backLabel!,
          onPressed: onBack,
          variant: AppButtonVariant.glass,
        ),
      ),
    );
    final padding = EdgeInsets.fromLTRB(
      AppSpacing.md,
      _gap + inset,
      // The round actions end where those of the tab bar do.
      actions.isEmpty ? AppSpacing.sm : AppSpacing.md,
      _gap,
    );

    if (actions.isNotEmpty) {
      return Padding(
        padding: padding,
        child: AppGlassGroup(
          child: TitleButtons(
            leading: back,
            title: heading,
            trailing: _buttonRow(_actionButtons()),
            stacked: _largeText(context),
            spacing: _gap,
            textDirection: Directionality.of(context),
          ),
        ),
      );
    }

    final leading = AppGlassGroup(child: back);
    return Padding(
      padding: padding,
      child: textAction
          ? TitleAction(
              leading: leading,
              leadingSpacing: _gap,
              spacing: AppSpacing.sm,
              textDirection: Directionality.of(context),
              title: heading,
              action: TextButton(
                key: const Key('topBar.action'),
                onPressed: onAction,
                style: ButtonStyle(
                  textStyle: const WidgetStatePropertyAll(
                    AppTypography.labelSm,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.disabled)
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : context.appColors.irisDeep,
                  ),
                ),
                child: Semantics(
                  sortKey: const OrdinalSortKey(2),
                  child: Text(actionLabel, textAlign: TextAlign.center),
                ),
              ),
            )
          : TitleButtons(
              leading: leading,
              title: heading,
              stacked: false,
              spacing: _gap,
              textDirection: Directionality.of(context),
            ),
    );
  }
}
