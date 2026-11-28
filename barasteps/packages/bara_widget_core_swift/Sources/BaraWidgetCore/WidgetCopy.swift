/// Widget copy and VoiceOver labels (W5 "VoiceOver and TalkBack"). Each widget
/// is one accessibility element with one label; Start walk is a separate
/// button. Never mentions body, weight or calories; never scolds.
///
/// With the streak off (the holdout's control arm, `WidgetModel.streakOn`)
/// no line or label mentions a streak.
///
/// English only for v1; every user-visible widget string is built here (and
/// in WidgetRules.kt on Android) so a String Catalog can replace it in one place.
public struct WidgetCopy: Sendable {
  public var numbers: NumberStyle
  /// "Apple Health" on iOS, "Health Connect" on Android.
  public var healthName: String

  public init(numbers: NumberStyle = .init(), healthName: String = "Apple Health") {
    self.numbers = numbers
    self.healthName = healthName
  }

  // MARK: Visible text

  public func stepsText(_ m: WidgetModel) -> String { numbers.steps(m.steps) }
  public func shortSteps(_ m: WidgetModel) -> String { numbers.shortSteps(m.steps) }

  /// Small: "of 8,000". Stale numbers replace it with "Updated 9:12".
  public func smallCaption(_ m: WidgetModel) -> String {
    m.staleLabel ?? "of \(numbers.steps(m.goal))"
  }

  /// Medium/Large: "of 8,000 steps today".
  public func wideCaption(_ m: WidgetModel) -> String {
    m.staleLabel ?? "of \(numbers.steps(m.goal)) steps today"
  }

  public func stopLine(_ m: WidgetModel) -> String { m.stopLine.text(numbers) }

  /// Lock Screen rectangular: "13-day streak" once today counts, else neutral
  /// progress, "620 to today's walk". The Lock Screen is always on, so it
  /// never carries streak-loss pressure ("…keeps 12 days"). Same wording as
  /// the app's widget preview. No streak yet: "620 more starts a streak".
  /// Streak off: "3,620 to today's goal" or "Today's goal reached".
  public func rectangularLine(_ m: WidgetModel) -> String {
    if let stale = m.staleLabel { return stale }
    if !m.streakOn { return goalLine(m) }
    if m.qualifies { return "\(m.streak)-day streak" }
    let more = numbers.steps(m.stepsToKeepStreak)
    return m.streak > 0 ? "\(more) to today\u{2019}s walk" : "\(more) more starts a streak"
  }

  /// Lock Screen inline: "6,420 steps, 12-day streak" ("6,420 steps" with
  /// the streak off).
  public func inlineLine(_ m: WidgetModel) -> String {
    let steps = stepsWithUnit(m.steps)
    return m.streakOn && m.streak > 0 ? "\(steps), \(m.streak)-day streak" : steps
  }

  /// "3,620 to today's goal" / "Today's goal reached": the rectangular line
  /// when the streak is off.
  public func goalLine(_ m: WidgetModel) -> String {
    let left = m.goal - m.steps
    return left > 0 ? "\(numbers.steps(left)) to today\u{2019}s goal" : "Today\u{2019}s goal reached"
  }

  /// "4,380 steps" / "1 step".
  public func stepsWithUnit(_ n: Int) -> String { "\(numbers.steps(n)) \(n == 1 ? "step" : "steps")" }

  public var notConnectedTitle: String { "Tap to connect \(healthName)" }
  public var notConnectedShort: String { "Connect" }

  // MARK: VoiceOver / TalkBack

  /// Small, Medium, Large: "BaraSteps. 4,380 of 8,000 steps today. 13-day
  /// streak. Lantern Bath in 3,520." Before today counts: "12-day streak,
  /// 2,760 steps to today's walk" (neutral, like the Lock Screen line). The
  /// streak sentence is left out when the streak is off.
  public func homeLabel(_ m: WidgetModel) -> String {
    guard m.state == .ready else { return "BaraSteps. \(notConnectedTitle)." }
    var parts = ["BaraSteps", "\(numbers.steps(m.steps)) of \(numbers.steps(m.goal)) steps today"]
    if m.streakOn {
      var streak = m.streak > 0 ? "\(m.streak)-day streak" : ""
      if !m.qualifies {
        let n = numbers.steps(m.stepsToKeepStreak)
        let keep = m.streak > 0 ? "\(n) steps to today\u{2019}s walk" : "\(n) more steps starts a streak"
        streak = streak.isEmpty ? keep : "\(streak), \(keep)"
      }
      parts.append(streak)
    }
    parts.append(m.stopLine.text(numbers))
    if let stale = m.staleLabel { parts.append(stale) }
    return parts.filter { !$0.isEmpty }.joined(separator: ". ") + "."
  }

  /// Circular: "4,380 steps, 55 percent of your goal."
  public func circularLabel(_ m: WidgetModel) -> String {
    guard m.state == .ready else { return "BaraSteps. \(notConnectedTitle)." }
    return "\(stepsWithUnit(m.steps)), \(m.goalPercent) percent of your goal."
  }

  /// Rectangular: "4,380 steps. 13-day streak."
  public func rectangularLabel(_ m: WidgetModel) -> String {
    guard m.state == .ready else { return "BaraSteps. \(notConnectedTitle)." }
    let steps = stepsWithUnit(m.steps)
    return m.streakOn && m.streak > 0 ? "\(steps). \(m.streak)-day streak." : "\(steps)."
  }

  /// Inline: "4,380 steps, 13-day streak."
  public func inlineLabel(_ m: WidgetModel) -> String {
    guard m.state == .ready else { return "BaraSteps. \(notConnectedTitle)." }
    return inlineLine(m) + "."
  }

  /// Live Activity: "Walking with Bara, 18 minutes 44 seconds, 2,014 steps,
  /// 1.49 kilometres." (`paused` says so instead of "Walking").
  public func liveActivityLabel(elapsedSeconds: Int, steps: Int, metres: Double, paused: Bool) -> String {
    let lead = paused ? "Walk with Bara paused" : "Walking with Bara"
    let km = numbers.kilometres(metres)
    let unit = km == "1\(numbers.decimalSeparator)00" ? "kilometre" : "kilometres"
    return "\(lead), \(SpokenText.duration(seconds: elapsedSeconds)), \(stepsWithUnit(steps)), \(km) \(unit)."
  }

  /// Live Activity line under the bar: "5,620 steps to today's goal" or, once
  /// it's reached, "Today's goal reached".
  public func liveActivityGoalLine(todaySteps: Int, goal: Int) -> String {
    let left = goal - todaySteps
    return left > 0 ? "\(numbers.steps(left)) steps to today\u{2019}s goal" : "Today\u{2019}s goal reached"
  }
}
