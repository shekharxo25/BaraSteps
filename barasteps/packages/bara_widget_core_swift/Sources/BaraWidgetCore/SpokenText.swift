import Foundation

/// Formatting helpers for spoken and status text.
public enum SpokenText {
  /// "18 minutes 44 seconds" (hours only when there are any).
  public static func duration(seconds total: Int) -> String {
    let t = max(total, 0)
    let h = t / 3600
    let m = t % 3600 / 60
    let s = t % 60
    func unit(_ n: Int, _ one: String) -> String { "\(n) \(one)\(n == 1 ? "" : "s")" }
    var parts: [String] = []
    if h > 0 { parts.append(unit(h, "hour")) }
    if h > 0 || m > 0 { parts.append(unit(m, "minute")) }
    parts.append(unit(s, "second"))
    return parts.joined(separator: " ")
  }

  /// "Updated 9:12" for stale numbers. Same local day as `now`: the time;
  /// otherwise the date ("Updated 25 Nov"). Locale-ordered templates.
  public static func updatedLabel(_ updatedAt: Date, now: Date, calendar: Calendar, locale: Locale) -> String {
    let f = DateFormatter()
    f.locale = locale
    f.timeZone = calendar.timeZone
    f.calendar = calendar
    let sameDay = CalendarDay(updatedAt, calendar: calendar) == CalendarDay(now, calendar: calendar)
    f.setLocalizedDateFormatFromTemplate(sameDay ? "jmm" : "dMMM")
    return "Updated \(f.string(from: updatedAt))"
  }
}
