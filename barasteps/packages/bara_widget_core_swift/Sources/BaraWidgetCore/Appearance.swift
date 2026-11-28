/// Bara's pose and the scene light for a snapshot at a time of day.
public enum Appearance {
  /// Pose rules, in order:
  /// 1. a walk in progress (`walking` written by the app or live-walk
  ///    service) shows walking, even at night;
  /// 2. night: sleeping (matches StandBy's red night mode);
  /// 3. goal reached today: goal (Bara with the medal) until night;
  /// 4. morning: waking;
  /// 5. otherwise the written pose, except time-bound poses (waking,
  ///    sleeping) and a stale goal, which rest.
  public static func pose(for s: WidgetSnapshot, phase: DayPhase) -> BaraPose {
    let written = BaraPose(snapshotKey: s.baraPose)
    if written == .walking { return .walking }
    if phase == .night { return .sleeping }
    if s.steps >= s.goal { return .goal }
    if phase == .morning { return .waking }
    return switch written {
    case .waking, .sleeping, .goal: .resting
    default: written
    }
  }

  /// Night is always dusk; otherwise a reached goal turns the light gold.
  public static func light(for s: WidgetSnapshot, phase: DayPhase) -> SceneLight {
    if phase == .night { return .night }
    if s.steps >= s.goal { return .golden }
    return switch phase {
    case .morning: .morning
    case .midday: .midday
    case .golden, .night: .golden
    }
  }
}
