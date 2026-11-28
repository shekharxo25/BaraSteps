import 'package:bara_domain/src/calendar_date.dart';
import 'package:meta/meta.dart';

/// A stop along a journey.
@immutable
class Waypoint {
  /// Creates a waypoint reached at [at] journey steps.
  const Waypoint({
    required this.id,
    required this.at,
    required this.rewardId,
    required this.name,
  });

  /// Stable id, unique within the journey.
  final String id;

  /// Journey steps needed to reach this stop (1…length).
  final int at;

  /// Reward granted on arrival.
  final String rewardId;

  /// Display name (e.g. "Lily Pond").
  final String name;
}

/// A journey from the catalog.
@immutable
class Journey {
  /// Creates a journey. Throws [ArgumentError] when [length] < 1, a waypoint
  /// lies outside `1…length`, or waypoint ids repeat.
  Journey({
    required this.id,
    required this.length,
    required List<Waypoint> waypoints,
    this.completionRewardId,
  }) : waypoints = _sorted(waypoints, length);

  static List<Waypoint> _sorted(List<Waypoint> waypoints, int length) {
    if (length < 1) {
      throw ArgumentError.value(length, 'length', 'must be >= 1');
    }
    final ids = <String>{};
    for (final w in waypoints) {
      if (w.at < 1 || w.at > length) {
        throw ArgumentError.value(
          w.at,
          'waypoint ${w.id}',
          'outside 1..length',
        );
      }
      if (!ids.add(w.id)) {
        throw ArgumentError.value(w.id, 'waypoint', 'duplicate id');
      }
    }
    final sorted = [...waypoints]
      ..sort((a, b) {
        final byAt = a.at.compareTo(b.at);
        return byAt != 0 ? byAt : a.id.compareTo(b.id);
      });
    return List.unmodifiable(sorted);
  }

  /// Catalog id.
  final String id;

  /// Total steps from start to finish.
  final int length;

  /// Stops, ordered by `at`, then `id`.
  final List<Waypoint> waypoints;

  /// Reward granted when the journey is finished, if any.
  final String? completionRewardId;
}

/// Where the user is on a journey.
@immutable
class JourneyProgress {
  /// Creates a progress value.
  const JourneyProgress({
    required this.journey,
    required this.rawSteps,
    required this.progress,
    required this.reached,
    required this.nextStop,
  });

  /// The journey.
  final Journey journey;

  /// All steps walked since the start day, uncapped.
  final int rawSteps;

  /// `min(rawSteps, journey.length)`.
  final int progress;

  /// Waypoints with `at <= progress`, in order.
  final List<Waypoint> reached;

  /// First waypoint with `at > progress`, or `null` when none is left.
  final Waypoint? nextStop;

  /// `true` once progress reaches the journey length.
  bool get completed => progress >= journey.length;

  /// Steps still needed to reach [nextStop] (0 when there is none).
  int get stepsToNextStop => nextStop == null ? 0 : nextStop!.at - progress;
}

/// Progress on [journey] started on [startDay], counting every step from
/// [startDay] through [today] inclusive (the whole start day counts), capped
/// at the journey length.
JourneyProgress computeJourneyProgress({
  required Journey journey,
  required CalendarDate startDay,
  required CalendarDate today,
  required Map<CalendarDate, int> steps,
}) {
  var raw = 0;
  steps.forEach((day, n) {
    if (!day.isBefore(startDay) && !day.isAfter(today)) raw += n;
  });
  final progress = raw < journey.length ? raw : journey.length;
  final reached = [
    for (final w in journey.waypoints)
      if (w.at <= progress) w,
  ];
  final remaining = journey.waypoints.skip(reached.length);
  return JourneyProgress(
    journey: journey,
    rawSteps: raw,
    progress: progress,
    reached: List.unmodifiable(reached),
    nextStop: remaining.isEmpty ? null : remaining.first,
  );
}
