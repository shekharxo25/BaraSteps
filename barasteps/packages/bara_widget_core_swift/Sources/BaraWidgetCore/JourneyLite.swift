import Foundation

/// A port of bara_domain's `computeJourneyProgress`, checked against
/// `test_vectors/journey.json`. The widgets themselves only need
/// `Rules.journeyProgress` (the snapshot carries the next stop), but keeping
/// this port under the same vectors guarantees the stop maths can't drift.
public enum JourneyLite {
  public struct Waypoint: Equatable, Sendable {
    public var id: String
    public var at: Int
    public var name: String
    public init(id: String, at: Int, name: String) {
      self.id = id
      self.at = at
      self.name = name
    }
  }

  public struct Progress: Equatable, Sendable {
    public var rawSteps: Int
    public var progress: Int
    public var completed: Bool
    public var reached: [String]
    public var nextStop: Waypoint?
    public var stepsToNextStop: Int
  }

  /// Steps from `startDay` through `today` (inclusive), capped at `length`;
  /// waypoints ordered by (at, id), reached when `at <= progress`.
  public static func progress(
    length: Int, waypoints: [Waypoint], startDay: CalendarDay, today: CalendarDay,
    steps: [CalendarDay: Int]
  ) -> Progress {
    var raw = 0
    for (day, n) in steps where day >= startDay && day <= today { raw += n }
    let progress = raw < length ? raw : length
    let sorted = waypoints.sorted { $0.at != $1.at ? $0.at < $1.at : $0.id < $1.id }
    let reached = sorted.filter { $0.at <= progress }
    let next = sorted.dropFirst(reached.count).first
    return Progress(
      rawSteps: raw, progress: progress, completed: progress >= length,
      reached: reached.map(\.id), nextStop: next,
      stepsToNextStop: next.map { $0.at - progress } ?? 0)
  }
}
