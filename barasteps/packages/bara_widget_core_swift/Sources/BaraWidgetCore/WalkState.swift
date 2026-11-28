import Foundation

/// The live walk's state as the Live Activity shows it. Shared by the app
/// (which starts and updates the activity) and the widget extension (which
/// draws it), so it lives here. It is the activity's `ContentState`.
public struct WalkState: Codable, Hashable, Sendable {
  /// Effective start: `now - elapsed`, so `Text(timerInterval:)` counts from it
  /// and keeps counting while the app sleeps.
  public var timerStart: Date
  /// Elapsed seconds frozen at the pause; nil while walking.
  public var pausedElapsed: Int?
  /// Steps and metres in this walk.
  public var steps: Int
  public var distanceMetres: Double
  /// Today's total, for the bar toward today's goal.
  public var todaySteps: Int
  public var goal: Int

  public init(
    timerStart: Date, pausedElapsed: Int? = nil, steps: Int, distanceMetres: Double,
    todaySteps: Int, goal: Int
  ) {
    self.timerStart = timerStart
    self.pausedElapsed = pausedElapsed
    self.steps = steps
    self.distanceMetres = distanceMetres
    self.todaySteps = todaySteps
    self.goal = goal
  }

  public var isPaused: Bool { pausedElapsed != nil }

  public func elapsed(at now: Date) -> Int {
    pausedElapsed ?? max(Int(now.timeIntervalSince(timerStart)), 0)
  }

  public var goalFraction: Double {
    goal > 0 ? min(max(Double(todaySteps) / Double(goal), 0), 1) : 0
  }

  /// Paused at `now`.
  public func paused(at now: Date) -> WalkState {
    guard !isPaused else { return self }
    var s = self
    s.pausedElapsed = elapsed(at: now)
    return s
  }

  /// Resumed at `now`: the timer origin moves forward by the pause.
  public func resumed(at now: Date) -> WalkState {
    guard let frozen = pausedElapsed else { return self }
    var s = self
    s.timerStart = now.addingTimeInterval(-TimeInterval(frozen))
    s.pausedElapsed = nil
    return s
  }

  /// "18:44", or "1:02:05" past an hour.
  public static func clock(_ seconds: Int) -> String {
    let h = seconds / 3600
    let m = seconds % 3600 / 60
    let s = seconds % 60
    return h > 0 ? "\(h):\(zeroPadded(m, 2)):\(zeroPadded(s, 2))" : "\(m):\(zeroPadded(s, 2))"
  }
}
