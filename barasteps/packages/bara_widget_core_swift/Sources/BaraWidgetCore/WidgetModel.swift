import Foundation

/// Everything a widget view draws for one timeline entry, computed from the
/// snapshot so the SwiftUI views (and their snapshot tests) stay dumb.
public struct WidgetModel: Equatable, Sendable {
  public enum State: Equatable, Sendable {
    /// No snapshot yet (first install, Health not connected): Bara waving and
    /// "Tap to connect Apple Health". No numbers.
    case notConnected
    case ready
  }

  public var state: State
  public var day: CalendarDay
  public var steps: Int
  public var goal: Int
  public var qualifyAt: Int
  public var qualifies: Bool
  public var streak: Int
  /// `false` in the holdout's control arm: no streak text, chip or label.
  public var streakOn: Bool
  public var goalFraction: Double
  public var journeyFraction: Double
  public var hasJourney: Bool
  public var stopLine: StopLine
  public var pose: BaraPose
  public var light: SceneLight
  public var phase: DayPhase
  /// "Updated 9:12" when the numbers are over two hours old; replaces the caption.
  public var staleLabel: String?
  public var distanceMetres: Double

  public static let staleAfter: TimeInterval = 2 * 3600

  /// The model for an entry at `date`. `calendar` carries the device zone
  /// (the same zone rule as the app: the device's current IANA zone).
  public static func make(
    snapshot: WidgetSnapshot?, at date: Date, calendar: Calendar, locale: Locale = .current
  ) -> WidgetModel {
    let phase = DayPhase.at(date, calendar: calendar)
    let today = CalendarDay(date, calendar: calendar)
    guard let original = snapshot else {
      return WidgetModel(
        state: .notConnected, day: today, steps: 0, goal: 0, qualifyAt: 0, qualifies: false,
        streak: 0, streakOn: false, goalFraction: 0, journeyFraction: 0, hasJourney: false,
        stopLine: .noJourney,
        pose: phase == .night ? .sleeping : .encouraging,
        light: phase == .night ? .night : (phase == .morning ? .morning : .midday),
        phase: phase, staleLabel: nil, distanceMetres: 0)
    }
    let s = Rules.rolledOver(original, to: today)
    let rolled = s.day != original.day
    let gapDays = original.day.days(until: today)
    // A fresh day after midnight is expected, not stale; a gap of two or more
    // days means no writer ran, so say when the numbers are from.
    let isStale = rolled
      ? gapDays >= 2
      : date.timeIntervalSince(original.updatedAt) > staleAfter
    return WidgetModel(
      state: .ready,
      day: s.day,
      steps: s.steps,
      goal: s.goal,
      qualifyAt: s.qualifyAt,
      qualifies: s.steps >= s.qualifyAt,
      streak: Rules.streakIncludingToday(s),
      streakOn: s.streakOn,
      goalFraction: Rules.goalFraction(s),
      journeyFraction: Rules.journeyFraction(s),
      hasJourney: s.journeyLength > 0,
      stopLine: StopLine(s),
      pose: Appearance.pose(for: s, phase: phase),
      light: Appearance.light(for: s, phase: phase),
      phase: phase,
      staleLabel: isStale
        ? SpokenText.updatedLabel(original.updatedAt, now: date, calendar: calendar, locale: locale) : nil,
      distanceMetres: s.distance)
  }

  public var goalReached: Bool { state == .ready && steps >= goal }

  /// Whether the streak is shown (ready, and not in the holdout's control arm).
  public var showsStreak: Bool { state == .ready && streakOn }

  /// Steps still needed today to keep the streak.
  public var stepsToKeepStreak: Int { max(qualifyAt - steps, 0) }

  /// Goal gauge percentage for VoiceOver: rounded, but never 100 before the
  /// goal is actually reached.
  public var goalPercent: Int {
    guard goal > 0 else { return 0 }
    let p = Int((Double(steps) * 100 / Double(goal)).rounded())
    return steps < goal ? min(p, 99) : p
  }
}
