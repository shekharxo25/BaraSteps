import Foundation

/// `YYYY-MM-DDTHH:MM:SSZ` timestamps (whole seconds, UTC), parsed and written
/// with calendar arithmetic only, so every platform agrees with bara_domain.
public enum UTCTimestamp {
  /// Accepts `YYYY-MM-DDTHH:MM:SS[.fff](Z|±HH:MM|±HHMM)` (a `T` or a space
  /// between date and time). A time without a zone is rejected, like Dart's
  /// `isUtc` check. Fractions are dropped.
  public static func parse(_ s: String) -> Date? {
    let chars = Array(s)
    guard chars.count >= 20, chars[10] == "T" || chars[10] == " ",
      let day = CalendarDay(iso: String(chars[0..<10])),
      chars[13] == ":", chars[16] == ":",
      let hh = int(chars[11..<13]), let mm = int(chars[14..<16]), let ss = int(chars[17..<19]),
      hh < 24, mm < 60, ss < 60
    else { return nil }
    var i = 19
    if i < chars.count, chars[i] == "." {
      i += 1
      let start = i
      while i < chars.count, chars[i].isASCII, chars[i].isNumber { i += 1 }
      if i == start { return nil }
    }
    guard i < chars.count else { return nil }
    var offsetSeconds = 0
    if chars[i] == "Z" {
      i += 1
    } else if chars[i] == "+" || chars[i] == "-" {
      let sign = chars[i] == "-" ? -1 : 1
      let rest = String(chars[(i + 1)...]).replacing(":", with: "")
      guard rest.count == 4, let oh = Int(rest.prefix(2)), let om = Int(rest.suffix(2)), oh < 24, om < 60
      else { return nil }
      offsetSeconds = sign * (oh * 3600 + om * 60)
      i = chars.count
    } else {
      return nil
    }
    guard i == chars.count else { return nil }
    let seconds = day.epochDay * 86_400 + hh * 3600 + mm * 60 + ss - offsetSeconds
    return Date(timeIntervalSince1970: TimeInterval(seconds))
  }

  public static func format(_ date: Date) -> String {
    let total = Int(date.timeIntervalSince1970.rounded(.down))
    let days = Int((Double(total) / 86_400).rounded(.down))
    let secs = total - days * 86_400
    let d = CalendarDay(epochDay: days)
    return "\(d.iso)T\(zeroPadded(secs / 3600, 2)):\(zeroPadded(secs % 3600 / 60, 2)):\(zeroPadded(secs % 60, 2))Z"
  }

  private static func int(_ s: ArraySlice<Character>) -> Int? {
    guard s.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
    return Int(String(s))
  }
}
