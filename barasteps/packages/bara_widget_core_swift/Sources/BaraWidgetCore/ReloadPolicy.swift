/// When a snapshot write is worth a widget reload (plan 5c / W5): first write,
/// a new day, at least 50 more steps, or crossing the half-goal, the goal or a
/// journey stop. A pose change also reloads (it changes the art), and so does
/// the streak being switched on or off (the holdout flag). Mirrors
/// bara_health's `SnapshotPatch.shouldReload`.
public enum ReloadPolicy {
  public static let defaultStepDelta = 50

  public static func shouldReload(
    previous: WidgetSnapshot?, next: WidgetSnapshot, stepDelta: Int = defaultStepDelta
  ) -> Bool {
    guard let previous else { return true }
    if previous.day != next.day || previous.streakOn != next.streakOn { return true }
    let before = previous.steps
    let after = next.steps
    if abs(after - before) >= stepDelta { return true }
    func crossed(_ threshold: Int) -> Bool { (before < threshold) != (after < threshold) }
    if crossed(next.qualifyAt) || crossed(next.goal) { return true }
    if let stop = next.nextStopAt {
      let was = previous.journeyStepsBeforeToday + before
      let now = next.journeyStepsBeforeToday + after
      if (was < stop) != (now < stop) { return true }
    }
    return previous.baraPose != next.baraPose
  }
}
