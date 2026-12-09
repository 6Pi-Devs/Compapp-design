import 'package:compapp_design/src/atoms/app_pebble.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/clay_group_scope.dart';
import 'package:compapp_design/src/models/member_status.dart';
import 'package:compapp_design/src/models/presence_entry.dart';
import 'package:compapp_design/src/models/presence_group.dart';
import 'package:compapp_design/src/models/presence_view.dart';
import 'package:compapp_design/src/molecules/knock_button.dart';
import 'package:compapp_design/src/molecules/member_row.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Who is home: the members at home, away and invited, each group under its
/// own heading in the Title style, and the button that asks the home who is
/// in.
///
/// The card of the members at home leads with how many they are as the big
/// numeral of the Dashboard artboard, in iris, and their orbs beside its
/// heading. The artboard draws it on Air; it sits on the Clay of the card,
/// because iris keeps 4.5:1 on Clay but not over every Air light or on a Glass
/// sheet at night. The numeral and the orbs are drawn only: the list under them
/// says the same to assistive technology.
///
/// It composes [MemberRow]s in a Clay card per group and a [KnockButton] with
/// the words around it, and takes plain data ([PresenceView]) and one callback,
/// [onKnock], which a tap on the button calls while the home can be asked. The
/// app owns the members, the words and the clock: while the home was asked a
/// short time ago it passes a cooldown in the view and the button waits.
///
/// A group with no members says its empty label ("Nobody is home right now")
/// in place of rows, and a group with neither is left out. Away and invited
/// are told by their words, their dot or ring and the pebble, never by color
/// alone, and the panel never says who is behind on anything or who did not
/// answer: it says where people are.
///
/// It has no group for [MemberStatus.unknown]: a member who has never said
/// whether they are home is not passed to it, and the debug assert that checks
/// each member is in the group of their status reports one that is.
///
/// For assistive technology every group is a container: a heading node, then a
/// list whose items hold one merged node per member (the member's spoken
/// label, then the subtitle and the trailing text). The asking part is a
/// container with the button's single node and, after it, one node for the
/// message and the hint. Nothing is said twice.
///
/// It is a column that takes its height from its content: put it in the
/// scrollable of the screen. It needs a bounded width and grows with large
/// text instead of clipping, the button wrapping under the words when they do
/// not fit beside it. It mirrors in right-to-left. It has no motion of its
/// own.
class PresencePanel extends StatelessWidget {
  const new({required this.view, required this.onKnock, super.key});

  final PresenceView view;
  final VoidCallback onKnock;

  static const double _gap = AppSpacing.sm + AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    assert(_uniqueIds(view), 'The ids of the members are the row keys');
    assert(_statusesMatch(view), 'A member is in the group of their status');
    final broadcast = view.broadcast;
    final message = broadcast.message;
    final hint = broadcast.hint;
    final hasMessage = message != null && message.isNotEmpty;
    final hasHint = hint != null && hint.isNotEmpty;
    final scheme = Theme.of(context).colorScheme;

    final sections = [
      ('home', view.home),
      ('away', view.away),
      if (view.invited != null) ('invited', view.invited!),
    ];

    return Semantics(
      key: const Key('presence.panel'),
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          for (final (id, group) in sections)
            if (group.isShown)
              _Section(key: ValueKey(id), sectionId: id, group: group),
          Semantics(
            key: const Key('presence.broadcast'),
            container: true,
            explicitChildNodes: true,
            child: _Card(
              child: Padding(
                padding: const EdgeInsets.all(_gap),
                // The words go beside the button when they fit and under it
                // when they do not, so a long word is never cut.
                child: Wrap(
                  spacing: _gap,
                  runSpacing: _gap,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    KnockButton(
                      label: broadcast.knockLabel,
                      onKnock: onKnock,
                      cooldown: broadcast.cooldown,
                      // In the card of a panel that scrolls: Clay, so the
                      // panel adds no glass to the screen.
                      floating: false,
                    ),
                    if (hasMessage || hasHint)
                      MergeSemantics(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (hasMessage)
                              Text(
                                message,
                                key: const Key('presence.message'),
                                style: AppTypography.label.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            if (hasHint)
                              Text(
                                hint,
                                key: const Key('presence.hint'),
                                style: AppTypography.caption.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static bool _statusesMatch(PresenceView view) {
    bool all(PresenceGroup? group, MemberStatus status) =>
        group == null ||
        group.entries.every((entry) => entry.member.status == status);
    return all(view.home, MemberStatus.home) &&
        all(view.away, MemberStatus.away) &&
        all(view.invited, MemberStatus.invited);
  }

  static bool _uniqueIds(PresenceView view) {
    final ids = [
      for (final group in [view.home, view.away, ?view.invited])
        for (final entry in group.entries) entry.member.id,
    ];
    return ids.length == ids.toSet().length;
  }
}

/// A heading, then the card of members under it.
class _Section extends StatelessWidget {
  const new({required this.sectionId, required this.group, super.key});

  final String sectionId;
  final PresenceGroup group;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final emptyLabel = group.emptyLabel;
    final entries = group.entries;
    final home = sectionId == 'home';

    return Semantics(
      key: Key('presence.section.$sectionId'),
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The count of the members at home leads their card, on Clay: iris
          // text on Glass or over the Air lights does not keep 4.5:1.
          if (!home) ...[
            _Heading(group.title),
            const SizedBox(height: AppSpacing.sm),
          ],
          _Card(
            key: Key('presence.card.$sectionId'),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PresencePanel._gap,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (home)
                    Padding(
                      padding: const EdgeInsets.only(top: PresencePanel._gap),
                      child: _HomeHeading(group: group),
                    ),
                  if (entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: PresencePanel._gap,
                      ),
                      child: Text(
                        emptyLabel!,
                        key: Key('presence.empty.$sectionId'),
                        style: AppTypography.body.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    Semantics(
                      container: true,
                      explicitChildNodes: true,
                      role: SemanticsRole.list,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < entries.length; i++) ...[
                            if (i > 0)
                              SizedBox(
                                height: AppSizes.hairline,
                                child: ColoredBox(color: scheme.outlineVariant),
                              ),
                            _Item(
                              key: Key('presence.item.${entries[i].member.id}'),
                              entry: entries[i],
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One member as a list item.
class _Item extends StatelessWidget {
  const new({required this.entry, super.key});

  final PresenceEntry entry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.listItem,
      child: MemberRow(
        member: entry.member,
        subtitle: entry.subtitle,
        trailing: entry.trailing,
      ),
    );
  }
}

/// The heading of a group, in the Title style.
class _Heading extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: AppTypography.title.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

/// The heading of the members at home: how many they are as the big numeral,
/// then the heading and their orbs beside it, or under it when they do not
/// fit, so a long heading is never cut.
class _HomeHeading extends StatelessWidget {
  const new({required this.group});

  final PresenceGroup group;

  @override
  Widget build(BuildContext context) {
    final entries = group.entries;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: PresencePanel._gap,
      runSpacing: AppSpacing.xs,
      children: [
        ExcludeSemantics(
          child: Text(
            '${entries.length}',
            key: const Key('presence.count'),
            // No negative tracking: on a count of one or two digits it
            // shows nothing, and it draws the last digit past the box of
            // the text, where the orbs and the heading sit.
            style: AppTypography.numeral.copyWith(
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 0,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            _Heading(group.title),
            if (entries.isNotEmpty)
              ExcludeSemantics(
                child: Wrap(
                  key: const Key('presence.orbs'),
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final entry in entries)
                      AppPebble(
                        initials: entry.member.initials,
                        joinOrder: entry.member.joinOrder,
                        semanticLabel: entry.member.semanticLabel,
                        size: AppPebbleSize.s28,
                        isYou: entry.member.isYou,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The surface of a group: Clay with `radius.tile`, whose rows are flat
/// inside it.
class _Card extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ClayDecoration.of(
      context,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.tile)),
    ),
    child: ClayGroupScope(child: child),
  );
}
