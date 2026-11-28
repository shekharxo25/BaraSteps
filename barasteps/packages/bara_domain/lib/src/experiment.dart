import 'dart:convert';

import 'package:bara_domain/src/calendar_date.dart';
import 'package:meta/meta.dart';

/// 32-bit FNV-1a over the UTF-8 bytes of [text].
///
/// Used for experiment buckets because it is tiny and identical in Dart,
/// SQL, Swift and Kotlin (offset basis 2166136261, prime 16777619, mod 2^32).
int fnv1a32(String text) {
  // The prime is 2^24 + 403. Multiplying in two parts keeps every
  // intermediate below 2^53, so the result is exact on the web too.
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(text)) {
    final x = hash ^ byte;
    hash = ((x & 0xff) * 0x1000000 + x * 0x193) % 0x100000000;
  }
  return hash;
}

/// Where a remote-controlled experiment stands.
enum ExperimentState {
  /// Half of users enrolled since `startDay` are held back.
  running,

  /// The treatment shipped: everyone gets it.
  shipped,

  /// The treatment was killed: nobody gets it.
  killed,
}

/// Which side of the experiment a user is on.
enum ExperimentArm {
  /// Signed up before the experiment started; not part of the comparison.
  notEnrolled,

  /// Gets the feature.
  treatment,

  /// Held back: does not get the feature.
  control,
}

/// The streak holdout: "put it behind a flag for half of new users, and
/// track day 7 for both".
@immutable
class StreakExperiment {
  /// Creates an experiment definition (comes from remote config). Throws
  /// [ArgumentError] when [treatmentPercent] is outside `0…100`, so a bad
  /// remote value can't silently put everyone on one side.
  StreakExperiment({
    required this.key,
    required this.startDay,
    required this.state,
    this.treatmentPercent = 50,
  }) {
    if (treatmentPercent < 0 || treatmentPercent > 100) {
      throw ArgumentError.value(
        treatmentPercent,
        'treatmentPercent',
        'must be within 0..100',
      );
    }
  }

  /// Salt for the hash, e.g. `streak_v1`. A new key reshuffles everyone.
  final String key;

  /// Users who signed up on or after this day are enrolled.
  final CalendarDate startDay;

  /// Remote switch.
  final ExperimentState state;

  /// Share of enrolled users in treatment, 0–100.
  final int treatmentPercent;

  /// Bucket 0–99 for [userId]: `fnv1a32("<key>:<userId lowercased>") % 100`.
  int bucketOf(String userId) => fnv1a32('$key:${userId.toLowerCase()}') % 100;

  /// The user's arm. Stable for a given key and user id.
  ExperimentArm armFor({
    required String userId,
    required CalendarDate signupDay,
  }) => signupDay.isBefore(startDay)
      ? ExperimentArm.notEnrolled
      : (bucketOf(userId) < treatmentPercent
            ? ExperimentArm.treatment
            : ExperimentArm.control);

  /// Whether the user sees the streak (UI, widget, check-ins).
  bool enabledFor({
    required String userId,
    required CalendarDate signupDay,
  }) => switch (state) {
    ExperimentState.shipped => true,
    ExperimentState.killed => false,
    ExperimentState.running =>
      armFor(userId: userId, signupDay: signupDay) != ExperimentArm.control,
  };
}

/// "Day 7 retention": the user was active on the local day exactly [day]
/// days after signing up (signup day is day 0).
bool retainedOnDay({
  required CalendarDate signupDay,
  required Iterable<CalendarDate> activeDays,
  int day = 7,
}) => activeDays.contains(signupDay.addDays(day));

/// A user switched a notification on or off.
@immutable
class NotificationToggle {
  /// Creates a toggle event.
  const NotificationToggle({
    required this.day,
    required this.channel,
    required this.on,
  });

  /// Local day of the switch.
  final CalendarDate day;

  /// Which notification: an in-app channel (`streak`, `morning`, …) or
  /// `system` for the OS permission.
  final String channel;

  /// `true` when switched on, `false` when switched off.
  final bool on;
}

/// "Notifications turned off" (the guideline's channel-health number): the
/// user switched any notification off, one channel or the OS permission,
/// between the signup day and [day] days later, both inclusive. The window
/// matches day-7 retention. Switching it back on later still counts: the
/// switch-off is the signal that a message annoyed them.
bool turnedOffNotifications({
  required CalendarDate signupDay,
  required Iterable<NotificationToggle> toggles,
  int day = 7,
}) {
  final last = signupDay.addDays(day);
  return toggles.any(
    (t) => !t.on && !t.day.isBefore(signupDay) && !t.day.isAfter(last),
  );
}

/// One enrolled user's numbers at day 7.
@immutable
class UserOutcome {
  /// Creates an outcome.
  const UserOutcome({
    required this.arm,
    required this.retained,
    required this.streaksSaved,
    required this.streaksLost,
    required this.notificationsOff,
  });

  /// The user's arm.
  final ExperimentArm arm;

  /// [retainedOnDay] at day 7.
  final bool retained;

  /// `StreakResult.saved` over the signup day through day 7.
  final int streaksSaved;

  /// `StreakResult.lost` over the same days.
  final int streaksLost;

  /// [turnedOffNotifications] at day 7.
  final bool notificationsOff;
}

/// Totals for one arm.
@immutable
class ArmSummary {
  /// Creates a summary.
  const ArmSummary({
    this.users = 0,
    this.retained = 0,
    this.streaksSaved = 0,
    this.streaksLost = 0,
    this.notificationsOff = 0,
  });

  /// Enrolled users in the arm.
  final int users;

  /// Users retained on day 7.
  final int retained;

  /// Cozy days that saved a streak, summed over users.
  final int streaksSaved;

  /// Streaks lost, summed over users.
  final int streaksLost;

  /// Users who turned a notification off by day 7.
  final int notificationsOff;

  ArmSummary _add(UserOutcome o) => ArmSummary(
    users: users + 1,
    retained: retained + (o.retained ? 1 : 0),
    streaksSaved: streaksSaved + o.streaksSaved,
    streaksLost: streaksLost + o.streaksLost,
    notificationsOff: notificationsOff + (o.notificationsOff ? 1 : 0),
  );
}

/// "Check day 7. Then decide.": the guideline's three numbers per arm.
/// Users who aren't enrolled are left out. The result holds plain counts so
/// every port agrees exactly; rates and significance are for the dashboard.
({ArmSummary treatment, ArmSummary control}) summarizeExperiment(
  Iterable<UserOutcome> outcomes,
) {
  var treatment = const ArmSummary();
  var control = const ArmSummary();
  for (final o in outcomes) {
    switch (o.arm) {
      case ExperimentArm.treatment:
        treatment = treatment._add(o);
      case ExperimentArm.control:
        control = control._add(o);
      case ExperimentArm.notEnrolled:
        break;
    }
  }
  return (treatment: treatment, control: control);
}
