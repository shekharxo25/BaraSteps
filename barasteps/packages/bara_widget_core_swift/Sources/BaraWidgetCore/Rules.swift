/// The widget's copy of the bara_domain rules, line for line where bara_domain
/// has them (`streakIncludingToday`, `journeyProgress`, `qualifyAt`).
public enum Rules {
  /// `ceil(goal / 2)`; a day qualifies for the streak at this many steps.
  public static func qualifyAt(goal: Int) -> Int { (goal + 1) / 2 }

  /// `streakBeforeToday + (steps >= qualifyAt ? 1 : 0)`.
  public static func streakIncludingToday(_ s: WidgetSnapshot) -> Int {
    s.streakBeforeToday + (s.steps >= s.qualifyAt ? 1 : 0)
  }

  /// `min(journeyStepsBeforeToday + steps, journeyLength)`; 0 without a journey.
  public static func journeyProgress(_ s: WidgetSnapshot) -> Int {
    let total = s.journeyStepsBeforeToday + s.steps
    return total < s.journeyLength ? total : s.journeyLength
  }

  /// Fraction of today's goal, 0...1.
  public static func goalFraction(_ s: WidgetSnapshot) -> Double {
    guard s.goal > 0 else { return 0 }
    return min(max(Double(s.steps) / Double(s.goal), 0), 1)
  }

  /// Fraction of the active journey, 0...1 (0 without a journey).
  public static func journeyFraction(_ s: WidgetSnapshot) -> Double {
    guard s.journeyLength > 0 else { return 0 }
    return min(max(Double(journeyProgress(s)) / Double(s.journeyLength), 0), 1)
  }

  /// The snapshot as it stands on `today`. Same day: unchanged. The next day
  /// (or later): a fresh day with 0 steps, rolled over the way bara_health's
  /// native writers do it: the streak grows by one if the old day qualified
  /// (otherwise it's left for the app, since a cozy day may bridge it) and
  /// journey steps grow by the old day's steps when a journey is active.
  /// A `today` before the snapshot's day (clock or zone change) keeps it.
  /// Everything else, `streakOn` included, carries over unchanged.
  public static func rolledOver(_ s: WidgetSnapshot, to today: CalendarDay) -> WidgetSnapshot {
    guard today > s.day else { return s }
    var next = s
    next.day = today
    next.steps = 0
    next.distance = 0
    if s.steps >= s.qualifyAt { next.streakBeforeToday = s.streakBeforeToday + 1 }
    if s.journeyLength > 0 { next.journeyStepsBeforeToday = s.journeyStepsBeforeToday + s.steps }
    next.baraPose = BaraPose.resting.rawValue
    return next
  }
}
