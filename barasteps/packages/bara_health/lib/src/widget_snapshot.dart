import 'day.dart';

/// Storage location of the widget snapshot, shared by every writer (the
/// Flutter app through `home_widget`, the iOS background-delivery handler, the
/// Android WorkManager job and the live-walk service) and by the widgets.
///
/// The JSON format itself is owned by `bara_domain` (`WidgetSnapshot`, schema
/// `v: 1`, vectors in `test_vectors/widget_snapshot.json`). This plugin never
/// creates a snapshot; its native writers only patch the keys in
/// [SnapshotPatch] and keep every other key exactly as the app wrote it.
abstract final class WidgetSnapshotStore {
  /// Key under which the JSON string is stored.
  ///
  /// iOS: `UserDefaults(suiteName: <Info.plist BaraAppGroup>)`.
  /// Android: SharedPreferences file [androidPreferencesName].
  static const String key = 'bara.widgetSnapshot';

  /// The SharedPreferences file `home_widget` writes to, so app writes and
  /// native writes land in the same place.
  static const String androidPreferencesName = 'HomeWidgetPreferences';

  /// Broadcast sent (package-scoped) after a native writer changes the
  /// snapshot. The app's Glance receiver handles it and calls `updateAll`.
  static const String androidUpdateAction =
      'com.barasteps.bara_health.ACTION_SNAPSHOT_UPDATED';

  /// Info.plist key holding the App Group suite name on iOS.
  static const String iosAppGroupInfoKey = 'BaraAppGroup';
}

/// What native background writers do to the snapshot JSON. This Dart version
/// is the reference for `SnapshotPatch` in Swift and Kotlin, and is what the
/// tests pin down.
abstract final class SnapshotPatch {
  /// The only schema version writers will touch (`bara_domain` `v`).
  static const int schemaVersion = 1;

  static const int defaultStepDelta = 50;

  static const String poseResting = 'resting';
  static const String poseGoalReached = 'goalReached';

  /// Keys a native writer may change. Everything else is preserved.
  static const Set<String> ownedKeys = {
    'day',
    'zone',
    'steps',
    'distance',
    'baraPose',
    'updatedAt',
    'streakBeforeToday',
    'journeyStepsBeforeToday',
  };

  /// Today's totals merged into [json]. Returns null (write nothing) when
  /// [json] isn't a v1 snapshot with the fields the merge needs.
  ///
  /// On rollover from the previous calendar day: the streak grows by one if
  /// that day qualified (`steps >= qualifyAt`) and is otherwise left alone,
  /// because a cozy day may bridge it and only the app knows; journey steps
  /// grow by that day's steps when a journey is active (`journeyLength > 0`).
  /// The app rewrites authoritative values on its next run.
  static Map<String, Object?>? applyTotals(
    Map<String, Object?> json, {
    required String day,
    required String zone,
    required int steps,
    required double distance,
    required DateTime now,
  }) {
    if (json['v'] != schemaVersion) return null;
    final oldDay = json['day'];
    final oldSteps = json['steps'];
    final goal = json['goal'];
    final qualifyAt = json['qualifyAt'];
    final streak = json['streakBeforeToday'];
    final journey = json['journeyStepsBeforeToday'];
    final journeyLength = json['journeyLength'];
    if (oldDay is! String ||
        oldSteps is! int ||
        goal is! int ||
        qualifyAt is! int ||
        streak is! int ||
        journey is! int ||
        journeyLength is! int) {
      return null;
    }

    final next = Map<String, Object?>.of(json)
      ..['zone'] = zone
      ..['steps'] = steps
      ..['distance'] = distance
      ..['updatedAt'] = formatUpdatedAt(now);

    if (day == oldDay) {
      if (steps >= goal) next['baraPose'] = poseGoalReached;
      return next;
    }

    final fromYesterday = oldDay == BaraDay.add(day, -1);
    next['day'] = day;
    if (fromYesterday) {
      if (oldSteps >= qualifyAt) next['streakBeforeToday'] = streak + 1;
      if (journeyLength > 0) {
        next['journeyStepsBeforeToday'] = journey + oldSteps;
      }
    }
    next['baraPose'] = steps >= goal ? poseGoalReached : poseResting;
    return next;
  }

  /// Whether a change is worth spending widget reload budget on: first
  /// write, a new day, at least [stepDelta] steps, crossing `qualifyAt`,
  /// `goal` or `nextStopAt`, or a pose change.
  static bool shouldReload(
    Map<String, Object?>? previous,
    Map<String, Object?> next, {
    int stepDelta = defaultStepDelta,
  }) {
    if (previous == null) return true;
    if (previous['day'] != next['day']) return true;
    int read(Map<String, Object?> m, String k) => (m[k] as num?)?.toInt() ?? 0;
    final before = read(previous, 'steps');
    final after = read(next, 'steps');
    if ((after - before).abs() >= stepDelta) return true;
    bool crossed(int threshold) => (before < threshold) != (after < threshold);
    if (crossed(read(next, 'qualifyAt')) || crossed(read(next, 'goal'))) {
      return true;
    }
    final stop = next['nextStopAt'];
    if (stop is int) {
      final was = read(previous, 'journeyStepsBeforeToday') + before;
      final now = read(next, 'journeyStepsBeforeToday') + after;
      if ((was < stop) != (now < stop)) return true;
    }
    return previous['baraPose'] != next['baraPose'];
  }

  /// `yyyy-MM-ddTHH:mm:ssZ`, UTC, whole seconds (the bara_domain format).
  static String formatUpdatedAt(DateTime time) {
    final iso = time.toUtc().toIso8601String();
    return '${iso.substring(0, 19)}Z';
  }
}
