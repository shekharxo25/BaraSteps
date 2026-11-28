import BaraWidgetCore
import Foundation

/// The design's four entries (W1–W4 "Morning / Midday / Goal reached /
/// Night"), for the gallery placeholder, previews and snapshot tests.
extension BaraEntry {
  enum Sample: CaseIterable {
    case morning, midday, goal, night
  }

  static func sample(_ sample: Sample) -> BaraEntry {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/London") ?? .gmt
    // 27 Nov 2026 (London is on UTC then): 07:30, 12:40, 17:10, 21:30.
    let midnight = Date(timeIntervalSince1970: 1_795_737_600)
    let (minutes, steps, pose): (Double, Int, String) =
      switch sample {
      case .morning: (7 * 60 + 30, 1240, "resting")
      case .midday: (12 * 60 + 40, 4380, "walking")
      case .goal: (17 * 60 + 10, 8120, "goal_reached")
      case .night: (21 * 60 + 30, 8640, "goal_reached")
      }
    let date = midnight.addingTimeInterval(minutes * 60)
    // At night the app has already moved on to the following stop.
    let snapshot = WidgetSnapshot(
      day: CalendarDay(year: 2026, month: 11, day: 27), zone: "Europe/London", steps: steps,
      distance: Double(steps) * 0.74, goal: 8000, streakBeforeToday: 12,
      journeyStepsBeforeToday: 12100, journeyLength: 25000,
      nextStopAt: sample == .night ? 25000 : 20000,
      nextStopName: sample == .night ? "Steam Valley" : "Lantern Bath",
      baraPose: pose, updatedAt: date)
    let week = WidgetWeek(
      weekStart: CalendarDay(year: 2026, month: 11, day: 23), steps: [9120, 7400, 8650, 0, 0, 0, 0])
    return .make(snapshot: snapshot, week: week, at: date, calendar: calendar)
  }
}
