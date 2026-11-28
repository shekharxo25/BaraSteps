/// The six widget poses with pre-rendered art (W5 Assets). Image names are
/// `bara_<rawValue>` (colour) and `bara_glyph` / `bara_glyph_sleepy` (one-colour).
public enum BaraPose: String, CaseIterable, Sendable {
  case waking, walking, goal, sleeping, resting, encouraging

  /// Normalises whatever a writer stored: the app (`walking`, `goal_reached`,
  /// `morning`, ...) and bara_health's native writers (`resting`,
  /// `goalReached`). Unknown keys rest.
  public init(snapshotKey key: String) {
    self =
      switch key.lowercased().replacing("_", with: "") {
      case "waking", "morning", "stretching": .waking
      case "walking", "running", "exploring", "walk": .walking
      case "goal", "goalreached", "celebrating": .goal
      case "sleeping", "night", "sleepy": .sleeping
      case "encouraging", "thinking": .encouraging
      default: .resting
      }
  }

  public var imageName: String { "bara_\(rawValue)" }
}
