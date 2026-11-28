import 'package:bara_domain/src/calendar_date.dart';
import 'package:bara_domain/src/goal_history.dart';
import 'package:meta/meta.dart';

/// How one day counts for the streak.
enum DayStatus {
  /// Steps reached `ceil(goal / 2)`.
  qualified('Q'),

  /// A single missed day covered by the week's automatic cozy day.
  cozy('C'),

  /// A past day that did not qualify and was not covered.
  missed('M'),

  /// Today, not qualified yet. Never breaks the streak.
  todayPending('P')
  ;

  const DayStatus(this.code);

  /// One-letter code used in the shared test vectors.
  final String code;
}

/// The streak for a range of days.
@immutable
class StreakResult {
  /// Creates a result.
  const StreakResult({
    required this.current,
    required this.best,
    required this.days,
    required this.cozyAvailable,
    required this.saved,
    required this.lost,
  });

  /// Qualified days in the unbroken run that ends today.
  final int current;

  /// Longest run of qualified days in the range (cozy days bridge a run but
  /// do not add to it).
  final int best;

  /// Status of every day from the range start to today, oldest first.
  final List<DayStatus> days;

  /// `true` when today's week (Monday–Sunday) has not used its cozy day yet
  /// (a tentative cozy yesterday in the same week counts as used).
  ///
  /// This alone does not say whether a miss today would be covered: a cozy
  /// day needs a qualified day before it, so after a cozy yesterday (e.g. a
  /// Monday after a cozy Sunday) today cannot be cozy even when this is
  /// `true`. Use `computeStreakRisk(...).atRisk` for that question.
  final bool cozyAvailable;

  /// Streaks saved: cozy days whose next day qualified (a tentative cozy day
  /// before a pending today is not counted yet).
  final int saved;

  /// Streaks lost: missed days that ended a run of at least one qualified
  /// day.
  final int lost;

  /// The [days] as a compact code string, e.g. `QQCQP`.
  String get codes => days.map((d) => d.code).join();
}

/// Computes the streak from [from] through [today] (inclusive).
///
/// Rules:
/// * a day qualifies when `steps >= ceil(goal / 2)`, with the goal in force
///   on that day ([GoalHistory]); a day with no data has 0 steps;
/// * today, if not yet qualified, is pending and never breaks the streak;
/// * each local week (Monday–Sunday) has one automatic cozy day. It covers a
///   missed day only when that day sits alone between a qualified day before
///   it and a qualified day (or today, still pending) after it. Weeks are
///   processed oldest first, so the first eligible miss in a week takes the
///   cozy day;
/// * a cozy day keeps the run going but adds nothing to the count;
/// * [StreakResult.saved] and [StreakResult.lost] count the cozy days that
///   held and the runs that broke, for the streaks saved / lost metric.
///
/// Steps for days outside the range are ignored.
StreakResult computeStreak({
  required CalendarDate from,
  required CalendarDate today,
  required GoalHistory goals,
  required Map<CalendarDate, int> steps,
}) {
  final count = from.daysUntil(today) + 1;
  final status = <DayStatus>[];
  for (var i = 0; i < count; i++) {
    final day = from.addDays(i);
    final qualified = (steps[day] ?? 0) >= goals.qualifyAtOn(day);
    status.add(
      qualified
          ? DayStatus.qualified
          : (day == today ? DayStatus.todayPending : DayStatus.missed),
    );
  }

  final usedWeeks = <CalendarDate>{};
  for (var i = 1; i < count - 1; i++) {
    final week = from.addDays(i).weekStart;
    if (status[i] == DayStatus.missed &&
        status[i - 1] == DayStatus.qualified &&
        status[i + 1] != DayStatus.missed &&
        usedWeeks.add(week)) {
      status[i] = DayStatus.cozy;
    }
  }

  var run = 0;
  var best = 0;
  var saved = 0;
  var lost = 0;
  for (var i = 0; i < count; i++) {
    final s = status[i];
    if (s == DayStatus.qualified) {
      run++;
      best = run > best ? run : best;
    } else if (s == DayStatus.missed) {
      lost += run > 0 ? 1 : 0;
      run = 0;
    } else if (s == DayStatus.cozy && status[i + 1] == DayStatus.qualified) {
      saved++;
    }
  }
  return StreakResult(
    current: run,
    best: best,
    days: List.unmodifiable(status),
    cozyAvailable: !usedWeeks.contains(today.weekStart),
    saved: saved,
    lost: lost,
  );
}
