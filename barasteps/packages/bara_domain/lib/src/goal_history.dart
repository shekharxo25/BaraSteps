import 'package:bara_domain/src/calendar_date.dart';
import 'package:meta/meta.dart';

/// Steps needed for a day to count toward the streak: `ceil(goal / 2)`.
int qualifyAt(int goal) => (goal + 1) ~/ 2;

/// One goal setting, in force from [from] (inclusive) onward.
@immutable
class GoalChange {
  /// Creates a goal change; [goal] must be at least 1.
  GoalChange(this.from, this.goal) {
    if (goal < 1) {
      throw ArgumentError.value(goal, 'goal', 'must be >= 1');
    }
  }

  /// First day the goal applies to.
  final CalendarDate from;

  /// Daily step goal.
  final int goal;
}

/// The user's daily goal over time (the `goal_history` table).
///
/// A change applies from the day it was set onward; earlier days keep the
/// goal they had. When several changes share a day, the last one in list
/// order wins. Days before the first change use the first change's goal.
class GoalHistory {
  /// Creates a history; [changes] must not be empty.
  GoalHistory(Iterable<GoalChange> changes)
    : _changes = _ordered(changes.toList());

  /// A history with a single goal for all days.
  GoalHistory.constant(int goal)
    : this([GoalChange(CalendarDate(1970, 1, 1), goal)]);

  static List<GoalChange> _ordered(List<GoalChange> changes) {
    if (changes.isEmpty) {
      throw ArgumentError('GoalHistory needs at least one change');
    }
    // Stable sort by date: same-day changes keep list order.
    final indexed = [for (var i = 0; i < changes.length; i++) (i, changes[i])]
      ..sort((a, b) {
        final byDate = a.$2.from.compareTo(b.$2.from);
        return byDate != 0 ? byDate : a.$1 - b.$1;
      });
    return List.unmodifiable(indexed.map((e) => e.$2));
  }

  final List<GoalChange> _changes;

  /// The goal in force on [day].
  int goalOn(CalendarDate day) {
    var goal = _changes.first.goal;
    for (final c in _changes) {
      if (c.from.isAfter(day)) break;
      goal = c.goal;
    }
    return goal;
  }

  /// `qualifyAt(goalOn(day))`.
  int qualifyAtOn(CalendarDate day) => qualifyAt(goalOn(day));
}
