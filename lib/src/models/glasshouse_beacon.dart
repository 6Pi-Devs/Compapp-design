import 'package:compapp_design/src/models/item_view.dart';
import 'package:compapp_design/src/models/member_view.dart';
import 'package:flutter/foundation.dart';

/// A shared thing running in a room of the Glasshouse, as plain data: the
/// [item], who started it ([user], whose light colours its ring) and how far
/// it has run.
///
/// [progress] is the share of its usual duration already run, from 0 to 1, or
/// null when the item has no usual duration (the ring then shows no arc).
/// [overdue] is an item that should have finished: it is drawn in ember and
/// says so in [semanticLabel] ("Washer, Carlos, 10 minutes over"), which the
/// app words, as every other text. The app only passes running items.
@immutable
class GlasshouseBeacon {
  const new({
    required this.item,
    required this.user,
    required this.semanticLabel,
    this.progress,
    this.overdue = false,
  }) : assert(semanticLabel != '', 'A beacon needs a spoken label'),
       assert(
         progress == null || (progress >= 0 && progress <= 1),
         'progress is a share of the usual duration, from 0 to 1',
       );

  final ItemView item;
  final MemberView user;
  final String semanticLabel;
  final double? progress;
  final bool overdue;

  @override
  bool operator ==(Object other) =>
      other is GlasshouseBeacon &&
      other.item == item &&
      other.user == user &&
      other.semanticLabel == semanticLabel &&
      other.progress == progress &&
      other.overdue == overdue;

  @override
  int get hashCode => Object.hash(item, user, semanticLabel, progress, overdue);
}
