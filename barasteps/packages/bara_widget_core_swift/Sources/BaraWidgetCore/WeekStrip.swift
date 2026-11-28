/// Builds the Large widget's "This week" bars and goal-day line.
public enum WeekStrip {
  static let letters = ["M", "T", "W", "T", "F", "S", "S"]
  public static let minimumFraction = 0.06

  /// Seven bars for the week containing `today`. Heights scale to 1.25 × goal
  /// (10,000 for the default 8,000 goal, as in the design).
  public static func bars(week: WidgetWeek?, today: CalendarDay, todaySteps: Int, goal: Int) -> [WeekBar] {
    let monday = today.weekStart
    let scale = max(Double(goal) * 1.25, 1)
    let sameWeek = week?.weekStart == monday
    return (0..<7).map { i in
      let day = monday.adding(days: i)
      let isToday = day == today
      let future = day > today
      let value = isToday ? todaySteps : (sameWeek && !future ? week?.steps(on: day) ?? 0 : 0)
      let kind: WeekBar.Kind =
        isToday ? .today : future ? .future : (value >= goal ? .pastGoal : .past)
      let fraction = future ? minimumFraction : max(min(Double(value) / scale, 1), minimumFraction)
      return WeekBar(id: i, label: letters[i], fraction: fraction, kind: kind)
    }
  }

  /// "3 goal days" / "1 goal day" (today counts once reached).
  public static func goalDaysLine(week: WidgetWeek?, today: CalendarDay, todaySteps: Int, goal: Int) -> String {
    let monday = today.weekStart
    var count = todaySteps >= goal ? 1 : 0
    if let week, week.weekStart == monday {
      count += (0..<7).map { monday.adding(days: $0) }
        .count { $0 < today && (week.steps(on: $0) ?? 0) >= goal }
    }
    return "\(count) goal \(count == 1 ? "day" : "days")"
  }
}
