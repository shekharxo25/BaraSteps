import Foundation

/// Number formatting without NumberFormatter, so every platform (and the
/// Kotlin port) prints exactly the same text. Separators come from the locale.
public struct NumberStyle: Sendable, Equatable {
  public var groupingSeparator: String
  public var decimalSeparator: String

  /// Explicit separators. The default (`,` and `.`) matches the design copy.
  public init(groupingSeparator: String = ",", decimalSeparator: String = ".") {
    self.groupingSeparator = groupingSeparator
    self.decimalSeparator = decimalSeparator
  }

  /// The separators of `locale`.
  public init(locale: Locale) {
    self.init(
      groupingSeparator: locale.groupingSeparator ?? ",",
      decimalSeparator: locale.decimalSeparator ?? ".")
  }

  /// `4380` → `4,380`.
  public func steps(_ n: Int) -> String {
    let digits = String(n.magnitude)
    var out = ""
    for (i, ch) in digits.enumerated() {
      if i > 0, (digits.count - i) % 3 == 0 { out += groupingSeparator }
      out.append(ch)
    }
    return n < 0 ? "-" + out : out
  }

  /// Short steps for the circular gauge: below 1,000 the plain number;
  /// otherwise thousands rounded half-up to one decimal, `.0` dropped:
  /// `4380` → `4.4k`, `6420` → `6.4k`, `12000` → `12k`, `9950` → `10k`.
  public func shortSteps(_ n: Int) -> String {
    guard n >= 1000 else { return steps(max(n, 0)) }
    let tenths = (n + 50) / 100
    let whole = tenths / 10
    let frac = tenths % 10
    return frac == 0 ? "\(whole)k" : "\(whole)\(decimalSeparator)\(frac)k"
  }

  /// Metres → kilometres with two decimals, half-up: `1490` → `1.49`.
  public func kilometres(_ metres: Double) -> String {
    let hundredths = Int((max(metres, 0) / 10).rounded(.toNearestOrAwayFromZero))
    return "\(hundredths / 100)\(decimalSeparator)\(zeroPadded(hundredths % 100, 2))"
  }
}
