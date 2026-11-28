/// One bar of the Large widget's week.
public struct WeekBar: Equatable, Sendable, Identifiable {
  public enum Kind: Equatable, Sendable { case past, pastGoal, today, future }

  /// 0 = Monday ... 6 = Sunday.
  public var id: Int
  /// M T W T F S S.
  public var label: String
  /// Bar height fraction, at least 0.06 so empty days still show a stub.
  public var fraction: Double
  public var kind: Kind
}
