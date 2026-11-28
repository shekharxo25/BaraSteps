import 'package:bara_domain/src/calendar_date.dart';
import 'package:bara_domain/src/local_day.dart';
import 'package:bara_domain/src/streak.dart';
import 'package:meta/meta.dart';

/// How long before the cutoff the streak check-in may be sent.
const Duration streakRiskWindow = Duration(hours: 3);

/// Most notifications of any kind in one local day.
const int dailyNotificationCap = 2;

/// Daily quiet hours, as minutes after local midnight.
///
/// Two shapes are allowed:
/// * **overnight**, `end < start`: quiet from this evening until the next
///   morning (e.g. 21:00 → 08:00, or 22:00 → 00:00);
/// * **same-day**, `start < end`: quiet within one calendar day, such as a
///   window that starts at or after midnight (00:00 → 07:00,
///   00:30 → 08:00) or a daytime block (13:00 → 15:00).
@immutable
class QuietHours {
  /// Creates quiet hours; throws [ArgumentError] unless both values are in
  /// `0…1439` and differ.
  QuietHours({required this.start, required this.end}) {
    if (start < 0 || start >= 1440 || end < 0 || end >= 1440) {
      throw ArgumentError('Quiet hours must be within 00:00–23:59');
    }
    if (start == end) {
      throw ArgumentError('Quiet hours must start and end at different times');
    }
  }

  /// Parses `HH:MM` strings (00:00–23:59).
  factory QuietHours.parse(String start, String end) =>
      QuietHours(start: _minutes(start), end: _minutes(end));

  static int _minutes(String hhmm) {
    final m = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(hhmm);
    if (m == null) throw FormatException('Expected HH:MM', hhmm);
    return int.parse(m.group(1)!) * 60 + int.parse(m.group(2)!);
  }

  /// Minutes after midnight when quiet starts.
  final int start;

  /// Minutes after midnight when quiet ends.
  final int end;

  /// `true` when quiet runs past midnight (`end < start`).
  bool get overnight => end < start;
}

/// Whether today's streak could end tonight, and when Bara may say so.
@immutable
class StreakRisk {
  /// Creates a risk value.
  const StreakRisk({
    required this.atRisk,
    required this.deadline,
    required this.windowStart,
    required this.windowEnd,
  });

  /// `true` when the streak ends at [deadline] unless today qualifies.
  final bool atRisk;

  /// End of today (next local midnight): when the streak would end.
  final DateTime deadline;

  /// Earliest moment the check-in may be sent, or `null` when no slot is
  /// left before quiet hours.
  final DateTime? windowStart;

  /// The check-in must be sent before this (quiet-hours start or
  /// [deadline]), or `null` with [windowStart].
  final DateTime? windowEnd;

  /// `true` when a check-in may go out at [now].
  bool shouldNotify(DateTime now) =>
      atRisk &&
      windowStart != null &&
      !now.isBefore(windowStart!) &&
      now.isBefore(windowEnd!);
}

/// Decides whether the streak is at risk today and when the check-in may be
/// sent. Follows "notify only when it's at risk":
///
/// * at risk only while today is pending, the current streak is at least 1,
///   and missing today would end it: yesterday was a (tentative) cozy day,
///   or today's week has already used its cozy day. Otherwise a miss today
///   is still covered, so nothing is sent;
/// * the streak ends at [StreakRisk.deadline], the next local midnight;
/// * quiet hours are a promise to the user and always win. The cutoff is
///   the deadline, or an earlier quiet start: tonight's start for overnight
///   quiet hours, or the start of a same-day block that begins inside the
///   last [window] before the deadline;
/// * the window is the [window] before the cutoff, never earlier than the
///   end of quiet hours earlier today (this morning's end for overnight
///   quiet hours, the end of an earlier same-day block).
StreakRisk computeStreakRisk({
  required StreakResult streak,
  required LocalDay today,
  QuietHours? quiet,
  Duration window = streakRiskWindow,
}) {
  final days = streak.days;
  final n = days.length;
  final pending = n > 0 && days[n - 1] == DayStatus.todayPending;
  final yesterdayCozy = n > 1 && days[n - 2] == DayStatus.cozy;
  final atRisk =
      pending && streak.current > 0 && (yesterdayCozy || !streak.cozyAvailable);

  final deadline = today.endInstant;
  var cutoff = deadline;
  var earliest = today.startInstant;
  if (quiet != null) {
    DateTime at(int minutes) =>
        resolveLocal(today.zoneId, today.date, minutes ~/ 60, minutes % 60);
    final quietStart = at(quiet.start);
    final quietEnd = at(quiet.end);
    if (quiet.overnight) {
      // Tonight's start can resolve past midnight when a DST gap swallows
      // it (e.g. America/Nuuk 2026-03-28, 23:00 → 00:00): never past the
      // deadline.
      cutoff = quietStart.isBefore(deadline) ? quietStart : deadline;
      earliest = quietEnd;
    } else if (!quietStart.isBefore(deadline.subtract(window))) {
      // A same-day block that starts inside the evening window (e.g.
      // 22:00 → 23:30): quiet wins, so the window is the hours before it.
      cutoff = quietStart;
    } else {
      // A block earlier in the day (00:00 → 07:00, 13:00 → 15:00).
      earliest = quietEnd;
    }
  }
  final opens = cutoff.subtract(window);
  final start = opens.isBefore(earliest) ? earliest : opens;
  final hasSlot = start.isBefore(cutoff);
  return StreakRisk(
    atRisk: atRisk,
    deadline: deadline,
    windowStart: hasSlot ? start : null,
    windowEnd: hasSlot ? cutoff : null,
  );
}

/// What a notification is for.
enum NotificationKind {
  /// The at-risk streak check-in.
  streakRisk,

  /// Any other notification (walk nudge, recap, friends, challenges).
  other,
}

/// Notifications sent on one local day: the inputs `sentToday` and
/// `checkInSentToday` of [notificationAllowed].
///
/// A log kept for any other day reads as empty ([on]), so the daily counts
/// reset at local midnight with no timer: whoever sends next (the app, the
/// iOS background-delivery handler, the Android job) starts from zero. Any
/// day other than the log's counts, including an earlier one after the
/// clock or zone moves back.
@immutable
class NotificationLog {
  /// Creates a log for [day].
  const NotificationLog({
    required this.day,
    this.sent = 0,
    this.checkInSent = false,
  });

  /// Local day the counts belong to.
  final CalendarDate day;

  /// Notifications of any kind sent on [day].
  final int sent;

  /// Whether the streak check-in went out on [day].
  final bool checkInSent;

  /// The log as seen on [today]: itself on the same day, otherwise empty.
  NotificationLog on(CalendarDate today) =>
      today == day ? this : NotificationLog(day: today);

  /// The log after sending one notification of [kind] on [today].
  NotificationLog record(CalendarDate today, NotificationKind kind) {
    final current = on(today);
    return NotificationLog(
      day: today,
      sent: current.sent + 1,
      checkInSent: current.checkInSent || kind == NotificationKind.streakRisk,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationLog &&
      other.day == day &&
      other.sent == sent &&
      other.checkInSent == checkInSent;

  @override
  int get hashCode => Object.hash(day, sent, checkInSent);
}

/// "Two a day at most", while protecting the channel for the one message
/// that matters:
///
/// * the streak check-in goes out at most once a day: never again once
///   [checkInSentToday] (background checks run every 15–60 minutes inside
///   the window, and each would otherwise send another);
/// * once [sentToday] reaches `cap − 1`, the last slot is kept for the
///   check-in whenever [riskPending] (the streak is at risk today, whether
///   or not its window has opened) and the check-in has not gone out yet.
///   After it has, the slot is free again.
bool notificationAllowed({
  required NotificationKind kind,
  required int sentToday,
  required bool riskPending,
  required bool checkInSentToday,
  int cap = dailyNotificationCap,
}) =>
    sentToday < cap &&
    (kind == NotificationKind.streakRisk
        ? !checkInSentToday
        : (!riskPending || checkInSentToday || sentToday < cap - 1));
