import 'package:flutter/foundation.dart';

/// A task waiting to be done, as one bubble of `TaskBubbles`: its [name], how
/// long it has waited in words ([ageLabel], "5 days"), the spoken label of
/// its button ([semanticLabel], which holds the full name) and [daysWaiting],
/// which sets the size of the bubble. The app words every text.
@immutable
class TaskBubbleView {
  const new({
    required this.id,
    required this.name,
    required this.ageLabel,
    required this.semanticLabel,
    required this.daysWaiting,
  }) : assert(semanticLabel != '', 'A bubble needs a spoken label'),
       assert(daysWaiting >= 0, 'A task cannot wait a negative time');

  final String id;
  final String name;
  final String ageLabel;
  final String semanticLabel;
  final int daysWaiting;

  @override
  bool operator ==(Object other) =>
      other is TaskBubbleView &&
      other.id == id &&
      other.name == name &&
      other.ageLabel == ageLabel &&
      other.semanticLabel == semanticLabel &&
      other.daysWaiting == daysWaiting;

  @override
  int get hashCode =>
      Object.hash(id, name, ageLabel, semanticLabel, daysWaiting);
}
