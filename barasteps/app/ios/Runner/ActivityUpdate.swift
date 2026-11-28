import BaraWidgetCore
import Foundation

/// The fields Dart may send with `updateActivity`, parsed once on the main
/// actor so the change can cross into the activity update as a Sendable value.
struct ActivityUpdate: Sendable {
  var steps: Int?
  var distanceMetres: Double?
  var todaySteps: Int?
  var goal: Int?

  init(_ args: [String: Any]) {
    steps = (args["steps"] as? NSNumber)?.intValue
    distanceMetres = (args["distanceMetres"] as? NSNumber)?.doubleValue
    todaySteps = (args["todaySteps"] as? NSNumber)?.intValue
    goal = (args["goal"] as? NSNumber)?.intValue
  }

  func apply(to state: WalkState) -> WalkState {
    var s = state
    s.steps = steps ?? s.steps
    s.distanceMetres = distanceMetres ?? s.distanceMetres
    s.todaySteps = todaySteps ?? s.todaySteps
    s.goal = goal ?? s.goal
    return s
  }
}
