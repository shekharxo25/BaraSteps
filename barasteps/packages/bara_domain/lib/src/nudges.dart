import 'package:meta/meta.dart';

/// One streak check-in message. `{steps}` is the steps still needed today
/// to keep the streak; `{days}` is the current streak.
@immutable
class StreakNudge {
  /// Creates a message.
  const StreakNudge(this.id, this.template);

  /// Stable id, logged when shown (never the step numbers).
  final String id;

  /// Copy with `{steps}` and `{days}` placeholders.
  final String template;

  /// Fills the placeholders. [format] formats numbers (defaults to
  /// `toString`; the app passes its locale formatter).
  String render({
    required int stepsLeft,
    required int days,
    String Function(int) format = _plain,
  }) => template
      .replaceAll('{steps}', format(stepsLeft))
      .replaceAll('{days}', format(days));

  static String _plain(int n) => '$n';
}

/// The seven streak check-ins. Gentle, no guilt, no body talk; every one
/// says how small the action is. Order matters: it is the tie-break order
/// for [pickNudge].
const List<StreakNudge> streakNudges = [
  StreakNudge(
    'streak_1',
    'Bara’s saving your spot on the path. {steps} more steps keeps your '
        '{days}-day streak.',
  ),
  StreakNudge(
    'streak_2',
    'A short stroll before the evening settles in? {steps} steps keeps '
        '{days} days going.',
  ),
  StreakNudge(
    'streak_3',
    'Your {days}-day streak is waiting by the door. {steps} steps does it.',
  ),
  StreakNudge(
    'streak_4',
    'Bara packed a lantern for a little walk. {steps} steps and today '
        'counts.',
  ),
  StreakNudge(
    'streak_5',
    'One loop around the block should do it: {steps} steps keeps your '
        'streak at {days} days.',
  ),
  StreakNudge(
    'streak_6',
    'Evening walk? Bara’s in. {steps} steps keeps your {days}-day streak '
        'cozy.',
  ),
  StreakNudge(
    'streak_7',
    '{steps} steps and today joins your {days}-day streak. Bara will wait '
        'for you.',
  ),
];

/// Picks the next message id from [catalog] given the ids already shown,
/// oldest first ([history]).
///
/// The least recently shown message wins: any id never shown comes first
/// (in catalog order), otherwise the id whose last showing is oldest. With
/// two or more ids in the catalog, the pick never repeats the last one
/// shown. Ids in [history] that are not in the catalog are ignored.
String pickNudge(List<String> catalog, List<String> history) {
  if (catalog.isEmpty) throw ArgumentError('catalog is empty');
  final lastSeen = <String, int>{};
  for (var i = 0; i < history.length; i++) {
    lastSeen[history[i]] = i;
  }
  var best = catalog.first;
  var bestSeen = lastSeen[best] ?? -1;
  for (final id in catalog.skip(1)) {
    final seen = lastSeen[id] ?? -1;
    if (seen < bestSeen) {
      best = id;
      bestSeen = seen;
    }
  }
  return best;
}
