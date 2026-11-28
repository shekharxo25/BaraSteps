// Compiled into BOTH targets (Runner and BaraWidgets).

import BaraWidgetCore
import Foundation

/// Hands walk commands from intents to the app: the latest command is kept in
/// the App Group (`bara.walkCommand`, e.g. `pause@2026-11-27T09:18:44Z`) and a
/// Darwin notification wakes the Runner's `barasteps/walk` channel if the
/// Flutter engine is running. Otherwise Dart picks it up on launch with
/// `takePendingCommand`.
enum WalkCommandBridge {
  private static var defaults: UserDefaults? {
    (Bundle.main.object(forInfoDictionaryKey: SnapshotStore.appGroupInfoKey) as? String)
      .flatMap { UserDefaults(suiteName: $0) }
  }

  static func send(_ command: WalkCommand, at date: Date = .now) {
    defaults?.set(WalkCommand.encode(.init(command: command, at: date)), forKey: WalkCommand.storeKey)
    CFNotificationCenterPostNotification(
      CFNotificationCenterGetDarwinNotifyCenter(),
      CFNotificationName(WalkCommand.darwinNotification as CFString), nil, nil, true)
  }

  /// The pending command, removed once read.
  static func takePending() -> WalkCommand.Record? {
    guard let defaults, let raw = defaults.string(forKey: WalkCommand.storeKey) else { return nil }
    defaults.removeObject(forKey: WalkCommand.storeKey)
    return WalkCommand.decode(raw)
  }
}
