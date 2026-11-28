import Foundation

/// The Large widget's week. The v1 snapshot has no history, so the app writes
/// a small side-car next to it (key `bara.widgetWeek`, same store):
///
///     {"v":1,"weekStart":"2026-11-23","steps":[9120,7400,8650,0,0,0,0]}
///
/// `weekStart` is the Monday; `steps` holds Monday..Sunday totals. Today's bar
/// always comes from the snapshot (it is fresher). Without a side-car only
/// today's bar is drawn.
public struct WidgetWeek: Equatable, Sendable {
  public static let storeKey = "bara.widgetWeek"

  public var weekStart: CalendarDay
  public var steps: [Int]

  public init(weekStart: CalendarDay, steps: [Int]) {
    self.weekStart = weekStart
    self.steps = steps
  }

  /// Steps on `day`, or nil when the day isn't in this side-car's week.
  public func steps(on day: CalendarDay) -> Int? {
    let i = weekStart.days(until: day)
    return steps.indices.contains(i) ? steps[i] : nil
  }

  private struct Raw: Decodable {
    let v: Int
    let weekStart: String
    let steps: [Int]
  }

  /// nil for anything but a v1 side-car with a Monday and seven integers.
  public static func decode(_ data: Data) -> WidgetWeek? {
    guard let raw = try? JSONDecoder().decode(Raw.self, from: data), raw.v == 1,
      let start = CalendarDay(iso: raw.weekStart), start.weekdayIndex == 0, raw.steps.count == 7
    else { return nil }
    return WidgetWeek(weekStart: start, steps: raw.steps)
  }
}
