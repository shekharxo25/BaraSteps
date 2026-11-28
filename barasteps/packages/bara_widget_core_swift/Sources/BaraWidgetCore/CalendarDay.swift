import Foundation

/// A calendar date (`YYYY-MM-DD`) with pure integer arithmetic, mirroring
/// `CalendarDate` in bara_domain: date maths uses calendar fields only, never
/// durations, so DST and date-line jumps can't shift it. Weeks run Monday to
/// Sunday.
public struct CalendarDay: Hashable, Comparable, Sendable, CustomStringConvertible {
  public let year: Int
  public let month: Int
  public let day: Int

  /// Creates a day from fields that are already known to be valid.
  public init(year: Int, month: Int, day: Int) {
    self.year = year
    self.month = month
    self.day = day
  }

  /// Parses a strict `YYYY-MM-DD` string; nil for any other shape or an
  /// impossible date such as 2026-02-30.
  public init?(iso: String) {
    let parts = iso.split(separator: "-", omittingEmptySubsequences: false)
    guard parts.count == 3, parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
      parts.allSatisfy({ $0.allSatisfy { $0 >= "0" && $0 <= "9" } }),
      let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]),
      (1...12).contains(m), d >= 1, d <= CalendarDay.daysInMonth(year: y, month: m)
    else { return nil }
    self.init(year: y, month: m, day: d)
  }

  /// The local date of `date` in `calendar`'s time zone.
  public init(_ date: Date, calendar: Calendar) {
    let c = calendar.dateComponents([.year, .month, .day], from: date)
    self.init(year: c.year ?? 1970, month: c.month ?? 1, day: c.day ?? 1)
  }

  public var iso: String {
    "\(zeroPadded(year, 4))-\(zeroPadded(month, 2))-\(zeroPadded(day, 2))"
  }

  public var description: String { iso }

  /// Days since 1970-01-01 (proleptic Gregorian; Howard Hinnant's algorithm).
  public var epochDay: Int {
    let y = month <= 2 ? year - 1 : year
    let era = (y >= 0 ? y : y - 399) / 400
    let yoe = y - era * 400
    let mp = (month + 9) % 12
    let doy = (153 * mp + 2) / 5 + day - 1
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146_097 + doe - 719_468
  }

  public init(epochDay z0: Int) {
    let z = z0 + 719_468
    let era = (z >= 0 ? z : z - 146_096) / 146_097
    let doe = z - era * 146_097
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
    let mp = (5 * doy + 2) / 153
    let d = doy - (153 * mp + 2) / 5 + 1
    let m = mp < 10 ? mp + 3 : mp - 9
    self.init(year: yoe + era * 400 + (m <= 2 ? 1 : 0), month: m, day: d)
  }

  public func adding(days: Int) -> CalendarDay { CalendarDay(epochDay: epochDay + days) }

  /// `other - self` in days.
  public func days(until other: CalendarDay) -> Int { other.epochDay - epochDay }

  /// 0 = Monday ... 6 = Sunday.
  public var weekdayIndex: Int { ((epochDay % 7) + 7 + 3) % 7 }

  /// The Monday that starts this day's week.
  public var weekStart: CalendarDay { adding(days: -weekdayIndex) }

  public static func < (a: CalendarDay, b: CalendarDay) -> Bool { a.epochDay < b.epochDay }

  static func daysInMonth(year: Int, month: Int) -> Int {
    switch month {
    case 2: return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 ? 29 : 28
    case 4, 6, 9, 11: return 30
    default: return 31
    }
  }
}
