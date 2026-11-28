import Foundation

/// Time-of-day phases. Entries are pre-scheduled at each start so Bara's pose
/// and the scene light change through the day without new step data.
public enum DayPhase: String, CaseIterable, Sendable {
  case morning, midday, golden, night

  /// Local start time (hour, minute).
  public var start: (hour: Int, minute: Int) {
    switch self {
    case .morning: (7, 30)
    case .midday: (12, 0)
    case .golden: (17, 0)
    case .night: (21, 30)
    }
  }

  private var startMinutes: Int { start.hour * 60 + start.minute }

  /// The phase at `date` in `calendar`'s zone (night runs 21:30 to 07:30).
  public static func at(_ date: Date, calendar: Calendar) -> DayPhase {
    let c = calendar.dateComponents([.hour, .minute], from: date)
    let minutes = (c.hour ?? 0) * 60 + (c.minute ?? 0)
    if minutes >= night.startMinutes || minutes < morning.startMinutes { return .night }
    if minutes >= golden.startMinutes { return .golden }
    if minutes >= midday.startMinutes { return .midday }
    return .morning
  }
}
