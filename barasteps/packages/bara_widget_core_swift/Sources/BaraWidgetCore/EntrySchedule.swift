import Foundation

/// Timeline entry dates: `now`, then every phase start and local midnight in
/// the next `horizon` seconds. After the last entry WidgetKit asks for a new
/// timeline (`.atEnd`).
public enum EntrySchedule {
  public static func dates(from now: Date, calendar: Calendar, horizon: TimeInterval = 24 * 3600) -> [Date] {
    let end = now.addingTimeInterval(horizon)
    var result: [Date] = [now]
    var dayStart = calendar.startOfDay(for: now)
    while dayStart <= end {
      var candidates: [Date] = [dayStart]
      for phase in DayPhase.allCases {
        if let d = calendar.date(
          bySettingHour: phase.start.hour, minute: phase.start.minute, second: 0, of: dayStart)
        {
          candidates.append(d)
        }
      }
      result += candidates.filter { $0 > now && $0 <= end }
      guard let next = calendar.date(byAdding: .day, value: 1, to: dayStart) else { break }
      dayStart = calendar.startOfDay(for: next)
    }
    var seen = Set<TimeInterval>()
    return result.sorted().filter { seen.insert($0.timeIntervalSince1970).inserted }
  }
}
