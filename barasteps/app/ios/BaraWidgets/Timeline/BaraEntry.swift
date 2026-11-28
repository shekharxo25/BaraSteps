import BaraWidgetCore
import Foundation
import WidgetKit

/// One timeline entry: the model for that moment plus the Large widget's week.
struct BaraEntry: TimelineEntry {
  let date: Date
  let model: WidgetModel
  let week: [WeekBar]
  let weekLine: String
  /// Where the next stop sits on the trail (0...1), or nil.
  let stopMark: Double?

  static func make(
    snapshot: WidgetSnapshot?, week: WidgetWeek?, at date: Date, calendar: Calendar
  ) -> BaraEntry {
    let model = WidgetModel.make(snapshot: snapshot, at: date, calendar: calendar)
    let goal = max(model.goal, 1)
    return BaraEntry(
      date: date,
      model: model,
      week: WeekStrip.bars(week: week, today: model.day, todaySteps: model.steps, goal: goal),
      weekLine: WeekStrip.goalDaysLine(week: week, today: model.day, todaySteps: model.steps, goal: goal),
      stopMark: stopMark(snapshot.map { Rules.rolledOver($0, to: model.day) }, model: model))
  }

  private static func stopMark(_ s: WidgetSnapshot?, model: WidgetModel) -> Double? {
    guard let s, s.journeyLength > 0, let stop = s.nextStopAt, !model.stopLine.isReached else {
      return nil
    }
    return min(max(Double(stop) / Double(s.journeyLength), 0), 1)
  }
}
