import Foundation

/// Commands from the Start walk control, the widget button and the Live
/// Activity's Pause/End buttons to the app. Intents run in the app process;
/// they record the command in the App Group and post a Darwin notification,
/// which the Runner forwards to Dart (`barasteps/walk` channel).
public enum WalkCommand: String, Codable, Sendable, CaseIterable {
  case start, pause, resume, end

  public static let storeKey = "bara.walkCommand"
  public static let darwinNotification = "com.barasteps.walk.command"

  public struct Record: Codable, Equatable, Sendable {
    public var command: WalkCommand
    public var at: Date
    public init(command: WalkCommand, at: Date) {
      self.command = command
      self.at = at
    }
  }

  /// `pause@2026-11-27T09:18:44Z`.
  public static func encode(_ record: Record) -> String {
    "\(record.command.rawValue)@\(UTCTimestamp.format(record.at))"
  }

  public static func decode(_ s: String) -> Record? {
    let parts = s.split(separator: "@", maxSplits: 1).map(String.init)
    guard parts.count == 2, let c = WalkCommand(rawValue: parts[0]), let at = UTCTimestamp.parse(parts[1])
    else { return nil }
    return Record(command: c, at: at)
  }
}
