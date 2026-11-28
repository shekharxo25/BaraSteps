/// The line under the trail ("Lantern Bath in 3,520") and the Large widget's
/// next-stop card.
public enum StopLine: Equatable, Sendable {
  /// The next stop is ahead: `name in <steps>`.
  case ahead(name: String?, stepsLeft: Int)
  /// Progress has reached the next stop the app last wrote.
  case reached(name: String?)
  /// The active journey is finished.
  case journeyComplete
  /// No active journey (`journeyLength == 0`).
  case noJourney

  public init(_ s: WidgetSnapshot) {
    let progress = Rules.journeyProgress(s)
    if s.journeyLength <= 0 {
      self = .noJourney
    } else if let stop = s.nextStopAt, stop <= s.journeyLength, progress >= stop {
      self = .reached(name: s.nextStopName)
    } else if let stop = s.nextStopAt, stop <= s.journeyLength {
      self = .ahead(name: s.nextStopName, stepsLeft: stop - progress)
    } else if progress >= s.journeyLength {
      self = .journeyComplete
    } else {
      // A journey with no stop left but not yet finished: the end is the stop.
      self = .ahead(name: nil, stepsLeft: s.journeyLength - progress)
    }
  }

  public func text(_ f: NumberStyle = .init()) -> String {
    switch self {
    case .ahead(let name, let left): "\(name ?? "Next stop") in \(f.steps(left))"
    case .reached(let name): name.map { "You reached \($0)" } ?? "You reached a stop"
    case .journeyComplete: "Journey complete"
    case .noJourney: "Pick your next journey"
    }
  }

  /// Large widget card title.
  public func cardTitle() -> String {
    switch self {
    case .ahead(let name, _): name.map { "Next stop: \($0)" } ?? "Next stop"
    case .reached(let name): name.map { "Postcard from \($0)" } ?? "A postcard is waiting"
    case .journeyComplete: "Journey complete"
    case .noJourney: "Pick your next journey"
    }
  }

  /// Large widget card subtitle (100 steps is about a minute).
  public func cardSubtitle(_ f: NumberStyle = .init()) -> String {
    switch self {
    case .ahead(_, let left):
      let minutes = Int((Double(left) / 100).rounded())
      return "\(f.steps(left)) steps, about \(minutes) \(minutes == 1 ? "minute" : "minutes")"
    case .reached: return "Open BaraSteps to collect it"
    case .journeyComplete: return "Pick the next one in BaraSteps"
    case .noJourney: return "Open BaraSteps to choose one"
    }
  }

  public var isReached: Bool {
    if case .reached = self { true } else { false }
  }
}
