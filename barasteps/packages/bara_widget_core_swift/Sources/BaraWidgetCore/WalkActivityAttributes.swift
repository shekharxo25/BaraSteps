#if canImport(ActivityKit) && os(iOS)
  import ActivityKit

  /// The walk Live Activity (W2): lock screen banner and Dynamic Island.
  /// Shared by Runner (starts/updates it) and BaraWidgets (draws it).
  public struct WalkActivityAttributes: ActivityAttributes {
    public typealias ContentState = WalkState
    public var walkId: String

    public init(walkId: String) {
      self.walkId = walkId
    }
  }
#endif
