import 'package:bara_domain/src/calendar_date.dart';
import 'package:meta/meta.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

bool _tzReady = false;

tz.Location _location(String zoneId) {
  if (!_tzReady) {
    tzdata.initializeTimeZones();
    _tzReady = true;
  }
  try {
    return tz.getLocation(zoneId);
  } on tz.LocationNotFoundException {
    throw ArgumentError.value(zoneId, 'zoneId', 'Unknown IANA zone');
  }
}

const int _msPerMinute = 60000;
const int _probeMs = 36 * 60 * 60 * 1000;

/// UTC offset in milliseconds of [zoneId] at the UTC instant [epochMs].
int zoneOffsetMs(String zoneId, int epochMs) =>
    _location(zoneId).timeZone(epochMs).offset.inMilliseconds;

/// Resolves a local wall-clock time in [zoneId] to a UTC instant.
///
/// The rule is chosen so Swift (`TimeZone.secondsFromGMT(for:)`), Kotlin
/// (`ZoneRules.getOffset(Instant)`) and SQL ports can reproduce it exactly:
///
/// 1. Let `L` be the wall time read as if it were UTC.
/// 2. Candidate offsets are the zone's offsets at the instants `L − 36h`,
///    `L` and `L + 36h`.
/// 3. A candidate `o` is valid when the offset at instant `L − o` is `o`.
/// 4. If any candidate is valid, return the **earliest** valid instant
///    (an ambiguous fall-back time resolves to its first occurrence).
/// 5. Otherwise the wall time is inside a gap: return `L − min(candidates)`,
///    i.e. the time is shifted forward by the length of the gap.
DateTime resolveLocal(
  String zoneId,
  CalendarDate date, [
  int hour = 0,
  int minute = 0,
]) {
  final wall = DateTime.utc(
    date.year,
    date.month,
    date.day,
    hour,
    minute,
  ).millisecondsSinceEpoch;
  final candidates = <int>{
    zoneOffsetMs(zoneId, wall - _probeMs),
    zoneOffsetMs(zoneId, wall),
    zoneOffsetMs(zoneId, wall + _probeMs),
  };
  final valid = [
    for (final o in candidates)
      if (zoneOffsetMs(zoneId, wall - o) == o) wall - o,
  ]..sort();
  final smallest = candidates.reduce((a, b) => a < b ? a : b);
  final instant = valid.isEmpty ? wall - smallest : valid.first;
  return DateTime.fromMillisecondsSinceEpoch(instant, isUtc: true);
}

/// A calendar day as lived in one IANA zone.
///
/// The zone that produced a day is stored with it; the same date in another
/// zone is a different [LocalDay].
@immutable
class LocalDay implements Comparable<LocalDay> {
  /// Creates a local day; throws [ArgumentError] for an unknown zone.
  LocalDay(this.date, this.zoneId) {
    _location(zoneId);
  }

  /// Parses `YYYY-MM-DD` in [zoneId].
  factory LocalDay.parse(String isoDate, String zoneId) =>
      LocalDay(CalendarDate.parse(isoDate), zoneId);

  /// The local day in [zoneId] that contains the instant [instant].
  factory LocalDay.fromInstant(DateTime instant, String zoneId) {
    final ms = instant.toUtc().millisecondsSinceEpoch;
    final local = DateTime.fromMillisecondsSinceEpoch(
      ms + zoneOffsetMs(zoneId, ms),
      isUtc: true,
    );
    return LocalDay(CalendarDate.fromUtcFields(local), zoneId);
  }

  /// The calendar date.
  final CalendarDate date;

  /// The IANA zone id that produced this day, e.g. `Europe/London`.
  final String zoneId;

  /// The same zone, [days] calendar days later.
  LocalDay addDays(int days) => LocalDay(date.addDays(days), zoneId);

  /// First instant of this day (local 00:00, or the first instant after a
  /// midnight gap).
  DateTime get startInstant => resolveLocal(zoneId, date);

  /// First instant of the next day.
  DateTime get endInstant => resolveLocal(zoneId, date.addDays(1));

  /// Real length of the day in minutes (e.g. 1380, 1440, 1500; 1410 and
  /// 1470 on Lord Howe Island; 0 for a day skipped by a date-line change).
  int get lengthMinutes =>
      endInstant.difference(startInstant).inMilliseconds ~/ _msPerMinute;

  /// Number of hourly buckets the day is split into: `ceil(minutes / 60)`.
  ///
  /// 24 on a normal day, 23 on a spring-forward day, 25 on a fall-back day.
  int get hourBucketCount => (lengthMinutes + 59) ~/ 60;

  /// `true` when [instant] falls inside this day.
  bool containsInstant(DateTime instant) =>
      !instant.isBefore(startInstant) && instant.isBefore(endInstant);

  @override
  int compareTo(LocalDay other) {
    final byDate = date.compareTo(other.date);
    return byDate != 0 ? byDate : zoneId.compareTo(other.zoneId);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDay && other.date == date && other.zoneId == zoneId;

  @override
  int get hashCode => Object.hash(date, zoneId);

  @override
  String toString() => '${date.toIso()}@$zoneId';
}

/// Local hour at which a day stops being provisional, two days later.
const int finalizeHour = 6;

/// Calendar days after `D` on which day `D` becomes final.
const int finalizeAfterDays = 2;

/// The instant day [day] becomes final: 06:00 local on `D + 2`.
DateTime finalAt(LocalDay day) =>
    resolveLocal(day.zoneId, day.date.addDays(finalizeAfterDays), finalizeHour);

/// `true` once [day] can no longer be rewritten (late Watch syncs settle
/// before 06:00 on `D + 2`). Final days are never rewritten.
bool isFinal(LocalDay day, DateTime now) => !now.isBefore(finalAt(day));
