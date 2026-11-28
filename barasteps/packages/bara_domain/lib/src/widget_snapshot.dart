import 'package:bara_domain/src/calendar_date.dart';
import 'package:bara_domain/src/goal_history.dart' as rules;
import 'package:meta/meta.dart';

/// What the home and lock-screen widgets read (iOS App Group / Android
/// SharedPreferences). Written by the app, the iOS background-delivery
/// handler, the Android WorkManager job and the live-walk service.
///
/// The JSON is versioned by `v`; readers reject any other version.
@immutable
class WidgetSnapshot {
  /// Creates a snapshot; `qualifyAt` is derived from [goal].
  WidgetSnapshot({
    required this.day,
    required this.zone,
    required this.steps,
    required this.distance,
    required this.goal,
    required this.streakBeforeToday,
    required this.journeyStepsBeforeToday,
    required this.journeyLength,
    required this.nextStopAt,
    required this.nextStopName,
    required this.baraPose,
    required DateTime updatedAt,
    this.streakOn = true,
  }) : qualifyAt = rules.qualifyAt(goal),
       updatedAt = DateTime.fromMillisecondsSinceEpoch(
         updatedAt.toUtc().millisecondsSinceEpoch ~/ 1000 * 1000,
         isUtc: true,
       );

  /// Reads snapshot JSON. Throws [FormatException] whose message is
  /// `unsupported_version` or `invalid_field:<key>` (wrong type, a missing
  /// required key, `goal < 1`, `qualifyAt != ceil(goal / 2)`, a bad `day`, or
  /// an `updatedAt` that is not UTC, or a `streakOn` that is not a bool).
  /// A missing `streakOn` reads as `true` (snapshots written before the
  /// holdout existed).
  factory WidgetSnapshot.fromJson(Map<String, Object?> json) {
    if (json['v'] != schemaVersion) {
      throw const FormatException('unsupported_version');
    }
    T field<T>(String key) {
      final value = json[key];
      if (value is T) return value;
      throw FormatException('invalid_field:$key');
    }

    CalendarDate date(String key) {
      try {
        return CalendarDate.parse(field<String>(key));
      } on Object {
        throw FormatException('invalid_field:$key');
      }
    }

    DateTime instant(String key) {
      final parsed = DateTime.tryParse(field<String>(key));
      if (parsed == null || !parsed.isUtc) {
        throw FormatException('invalid_field:$key');
      }
      return parsed;
    }

    final goal = field<int>('goal');
    if (goal < 1) throw const FormatException('invalid_field:goal');
    if (field<int>('qualifyAt') != rules.qualifyAt(goal)) {
      throw const FormatException('invalid_field:qualifyAt');
    }

    return WidgetSnapshot(
      day: date('day'),
      zone: field<String>('zone'),
      steps: field<int>('steps'),
      distance: field<num>('distance').toDouble(),
      goal: goal,
      streakBeforeToday: field<int>('streakBeforeToday'),
      journeyStepsBeforeToday: field<int>('journeyStepsBeforeToday'),
      journeyLength: field<int>('journeyLength'),
      nextStopAt: field<int?>('nextStopAt'),
      nextStopName: field<String?>('nextStopName'),
      baraPose: field<String>('baraPose'),
      updatedAt: instant('updatedAt'),
      streakOn: !json.containsKey('streakOn') || field<bool>('streakOn'),
    );
  }

  /// Current schema version, stored as `v`.
  static const int schemaVersion = 1;

  /// Local day the numbers belong to.
  final CalendarDate day;

  /// IANA zone that produced [day].
  final String zone;

  /// Today's steps so far.
  final int steps;

  /// Today's distance in metres.
  final double distance;

  /// Today's goal.
  final int goal;

  /// `ceil(goal / 2)`: steps for today to count toward the streak.
  final int qualifyAt;

  /// Streak through yesterday, as the app computed it (yesterday counts as
  /// cozy when eligible, because today is still pending).
  final int streakBeforeToday;

  /// Journey steps walked before today (0 without an active journey).
  final int journeyStepsBeforeToday;

  /// Length of the active journey; 0 means no active journey.
  final int journeyLength;

  /// Journey steps at which the next stop is reached, or `null`.
  final int? nextStopAt;

  /// Name of the next stop, or `null`.
  final String? nextStopName;

  /// Bara pose key for the widget art (e.g. `resting`, `walking`).
  final String baraPose;

  /// When the snapshot was written (UTC, whole seconds).
  final DateTime updatedAt;

  /// `false` for users held back from the streak (the holdout's control
  /// arm): widgets then show no streak at all. Optional in JSON; absent
  /// means `true`.
  final bool streakOn;

  /// The JSON stored for the widgets.
  Map<String, Object?> toJson() => {
    'v': schemaVersion,
    'day': day.toIso(),
    'zone': zone,
    'steps': steps,
    'distance': distance,
    'goal': goal,
    'qualifyAt': qualifyAt,
    'streakBeforeToday': streakBeforeToday,
    'journeyStepsBeforeToday': journeyStepsBeforeToday,
    'journeyLength': journeyLength,
    'nextStopAt': nextStopAt,
    'nextStopName': nextStopName,
    'baraPose': baraPose,
    'updatedAt': '${updatedAt.toIso8601String().substring(0, 19)}Z',
    'streakOn': streakOn,
  };

  @override
  bool operator ==(Object other) =>
      other is WidgetSnapshot &&
      other.day == day &&
      other.zone == zone &&
      other.steps == steps &&
      other.distance == distance &&
      other.goal == goal &&
      other.streakBeforeToday == streakBeforeToday &&
      other.journeyStepsBeforeToday == journeyStepsBeforeToday &&
      other.journeyLength == journeyLength &&
      other.nextStopAt == nextStopAt &&
      other.nextStopName == nextStopName &&
      other.baraPose == baraPose &&
      other.updatedAt == updatedAt &&
      other.streakOn == streakOn;

  @override
  int get hashCode => Object.hash(
    day,
    zone,
    steps,
    distance,
    goal,
    streakBeforeToday,
    journeyStepsBeforeToday,
    journeyLength,
    nextStopAt,
    nextStopName,
    baraPose,
    updatedAt,
    streakOn,
  );
}

// The two functions below are ported line-for-line to Swift and Kotlin for
// the widgets. Keep them tiny and branch-light.

/// Streak shown by the widget: yesterday's streak plus one if today has
/// already qualified.
int streakIncludingToday(WidgetSnapshot s) =>
    s.streakBeforeToday + (s.steps >= s.qualifyAt ? 1 : 0);

/// Journey steps shown by the widget, capped at the journey length (0 when
/// there is no active journey, since `journeyLength` is then 0).
int journeyProgress(WidgetSnapshot s) {
  final total = s.journeyStepsBeforeToday + s.steps;
  return total < s.journeyLength ? total : s.journeyLength;
}
