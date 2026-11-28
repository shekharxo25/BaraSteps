import 'package:meta/meta.dart';

/// A proleptic-Gregorian calendar date with no time and no zone.
///
/// All arithmetic is on calendar fields (never on durations), so adding a day
/// across a DST change or a date-line jump is always exactly one date step.
@immutable
class CalendarDate implements Comparable<CalendarDate> {
  /// Creates a date; throws [ArgumentError] when the fields do not name a
  /// real date (for example 2026-02-30).
  factory CalendarDate(int year, int month, int day) {
    final d = DateTime.utc(year, month, day);
    if (d.year != year || d.month != month || d.day != day) {
      throw ArgumentError('Invalid calendar date $year-$month-$day');
    }
    return CalendarDate._(year, month, day);
  }

  const CalendarDate._(this.year, this.month, this.day);

  /// Parses an ISO `YYYY-MM-DD` string.
  factory CalendarDate.parse(String iso) {
    final m = _isoDate.firstMatch(iso);
    if (m == null) {
      throw FormatException('Expected YYYY-MM-DD', iso);
    }
    return CalendarDate(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }

  /// The date whose fields equal the UTC fields of [utc].
  factory CalendarDate.fromUtcFields(DateTime utc) {
    final u = utc.toUtc();
    return CalendarDate._(u.year, u.month, u.day);
  }

  static final RegExp _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Calendar year.
  final int year;

  /// Calendar month, 1–12.
  final int month;

  /// Day of month, 1–31.
  final int day;

  DateTime get _utcMidnight => DateTime.utc(year, month, day);

  /// The date [days] calendar days later (negative goes back).
  CalendarDate addDays(int days) =>
      CalendarDate.fromUtcFields(DateTime.utc(year, month, day + days));

  /// Whole calendar days from this date to [other] (positive when [other] is
  /// later).
  int daysUntil(CalendarDate other) =>
      other._utcMidnight.difference(_utcMidnight).inDays;

  /// ISO weekday: 1 = Monday … 7 = Sunday.
  int get isoWeekday => _utcMidnight.weekday;

  /// Monday of this date's local week (weeks run Monday–Sunday).
  CalendarDate get weekStart => addDays(1 - isoWeekday);

  /// `true` when this date is before [other].
  bool isBefore(CalendarDate other) => compareTo(other) < 0;

  /// `true` when this date is after [other].
  bool isAfter(CalendarDate other) => compareTo(other) > 0;

  /// ISO `YYYY-MM-DD`.
  String toIso() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(CalendarDate other) =>
      (year * 10000 + month * 100 + day) -
      (other.year * 10000 + other.month * 100 + other.day);

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
