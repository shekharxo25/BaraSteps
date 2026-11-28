import Foundation

/// Calendar days as `yyyy-MM-dd` in the device's current zone (same as Dart's BaraDay).
enum BaraDay {
  static var calendar: Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = .current
    return c
  }

  static func format(_ date: Date) -> String {
    let c = calendar.dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
  }

  /// Local midnight of `day`, or nil if it isn't a valid `yyyy-MM-dd`.
  static func start(of day: String) -> Date? {
    let parts = day.split(separator: "-").compactMap { Int($0) }
    guard parts.count == 3, day.count == 10 else { return nil }
    let comps = DateComponents(year: parts[0], month: parts[1], day: parts[2])
    guard let date = calendar.date(from: comps) else { return nil }
    // Reject dates like 2026-02-30 that Calendar silently normalises.
    return format(date) == day ? date : nil
  }

  static func add(_ day: String, days: Int) -> String? {
    guard let start = start(of: day),
      let next = calendar.date(byAdding: .day, value: days, to: start)
    else { return nil }
    return format(next)
  }

  /// End of `start`'s day (start of the next calendar day; handles DST).
  static func end(of start: Date) -> Date {
    calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
  }
}
