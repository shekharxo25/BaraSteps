import 'package:bara_domain/src/calendar_date.dart';
import 'package:meta/meta.dart';

/// A finished walk, as far as records care.
@immutable
class WalkSummary {
  /// Creates a walk summary.
  const WalkSummary({
    required this.id,
    required this.day,
    required this.durationSec,
    required this.steps,
  });

  /// Client UUID.
  final String id;

  /// Local day the walk started.
  final CalendarDate day;

  /// Active duration in seconds.
  final int durationSec;

  /// Steps during the walk.
  final int steps;
}

/// A dated step total (a best day, or a best week keyed by its Monday).
@immutable
class DatedTotal {
  /// Creates a dated total.
  const DatedTotal(this.date, this.steps);

  /// The day, or the Monday of the week.
  final CalendarDate date;

  /// Steps.
  final int steps;
}

/// Personal records.
@immutable
class Records {
  /// Creates records.
  const Records({this.bestDay, this.bestWeek, this.longestWalk});

  /// Most steps in one day; ties go to the earliest day.
  final DatedTotal? bestDay;

  /// Most steps in one Monday–Sunday week; ties go to the earliest week.
  final DatedTotal? bestWeek;

  /// Longest walk by duration; ties go to more steps, then the earlier day,
  /// then the smaller id.
  final WalkSummary? longestWalk;
}

bool _beats(DatedTotal candidate, DatedTotal? best) =>
    best == null ||
    candidate.steps > best.steps ||
    (candidate.steps == best.steps && candidate.date.isBefore(best.date));

int _compareWalks(WalkSummary a, WalkSummary b) {
  if (a.durationSec != b.durationSec) return b.durationSec - a.durationSec;
  if (a.steps != b.steps) return b.steps - a.steps;
  final byDay = a.day.compareTo(b.day);
  return byDay != 0 ? byDay : a.id.compareTo(b.id);
}

/// Computes records. Days and weeks with 0 steps and walks with 0 duration
/// never set a record.
Records computeRecords({
  required Map<CalendarDate, int> steps,
  required List<WalkSummary> walks,
}) {
  DatedTotal? bestDay;
  final weeks = <CalendarDate, int>{};
  steps.forEach((day, n) {
    if (n <= 0) return;
    final candidate = DatedTotal(day, n);
    if (_beats(candidate, bestDay)) bestDay = candidate;
    weeks[day.weekStart] = (weeks[day.weekStart] ?? 0) + n;
  });
  DatedTotal? bestWeek;
  weeks.forEach((monday, n) {
    final candidate = DatedTotal(monday, n);
    if (_beats(candidate, bestWeek)) bestWeek = candidate;
  });
  final ranked = walks.where((w) => w.durationSec > 0).toList()
    ..sort(_compareWalks);
  return Records(
    bestDay: bestDay,
    bestWeek: bestWeek,
    longestWalk: ranked.isEmpty ? null : ranked.first,
  );
}
