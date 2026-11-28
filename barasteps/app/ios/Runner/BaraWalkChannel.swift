import ActivityKit
import BaraWidgetCore
import Flutter
import Foundation
import WidgetKit

/// `barasteps/walk` method channel: the Dart side of the walk Live Activity
/// and the widget/control/Live Activity walk commands.
///
/// Dart -> native
///   startActivity({walkId, startedAtMs, steps, distanceMetres, todaySteps, goal}) -> String? (activity id)
///   updateActivity({steps, distanceMetres, todaySteps, goal})
///   pauseActivity() / resumeActivity()
///   endActivity()
///   takePendingCommand() -> {"command": "start|pause|resume|end", "atMs": Int}?
///   reloadWidgets()
/// native -> Dart
///   onWalkCommand({"command": ..., "atMs": ...})  (Start walk button/control, Pause/End in the Live Activity)
@MainActor
final class BaraWalkChannel {
  static let name = "barasteps/walk"
  private static var shared: BaraWalkChannel?

  private let channel: FlutterMethodChannel

  private init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: Self.name, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
    observeCommands()
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    shared = BaraWalkChannel(messenger: registrar.messenger())
  }

  // MARK: Dart -> native

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "startActivity":
      result(startActivity(args))
    case "updateActivity":
      let update = ActivityUpdate(args)
      Task {
        await WalkActivityUpdater.update { update.apply(to: $0) }
        result(nil)
      }
    case "pauseActivity":
      Task {
        await WalkActivityUpdater.update { $0.paused(at: .now) }
        result(nil)
      }
    case "resumeActivity":
      Task {
        await WalkActivityUpdater.update { $0.resumed(at: .now) }
        result(nil)
      }
    case "endActivity":
      Task {
        await WalkActivityUpdater.endAll()
        result(nil)
      }
    case "takePendingCommand":
      result(WalkCommandBridge.takePending().map(Self.payload))
    case "reloadWidgets":
      WidgetCenter.shared.reloadAllTimelines()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func startActivity(_ args: [String: Any]) -> String? {
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { return nil }
    let startedMs = (args["startedAtMs"] as? NSNumber)?.doubleValue ?? Date.now.timeIntervalSince1970 * 1000
    let state = WalkState(
      timerStart: Date(timeIntervalSince1970: startedMs / 1000),
      steps: (args["steps"] as? NSNumber)?.intValue ?? 0,
      distanceMetres: (args["distanceMetres"] as? NSNumber)?.doubleValue ?? 0,
      todaySteps: (args["todaySteps"] as? NSNumber)?.intValue ?? 0,
      goal: (args["goal"] as? NSNumber)?.intValue ?? 8000)
    let attributes = WalkActivityAttributes(walkId: args["walkId"] as? String ?? UUID().uuidString)
    // One walk at a time: whatever was running before this request ends.
    let previous = Activity<WalkActivityAttributes>.activities
    Task {
      for old in previous { await old.end(nil, dismissalPolicy: .immediate) }
    }
    do {
      let activity = try Activity.request(
        attributes: attributes, content: ActivityContent(state: state, staleDate: nil), pushType: nil)
      return activity.id
    } catch {
      // Live Activities disabled or the system refused; the walk still works in the app.
      return nil
    }
  }

  // MARK: native -> Dart

  private func observeCommands() {
    let observer = Unmanaged.passUnretained(self).toOpaque()
    CFNotificationCenterAddObserver(
      CFNotificationCenterGetDarwinNotifyCenter(), observer,
      { _, observer, _, _, _ in
        guard let observer else { return }
        let channel = Unmanaged<BaraWalkChannel>.fromOpaque(observer).takeUnretainedValue()
        Task { @MainActor in channel.deliverPending() }
      },
      WalkCommand.darwinNotification as CFString, nil, .deliverImmediately)
  }

  private func deliverPending() {
    guard let record = WalkCommandBridge.takePending() else { return }
    channel.invokeMethod("onWalkCommand", arguments: Self.payload(record))
  }

  private static func payload(_ r: WalkCommand.Record) -> [String: Any] {
    ["command": r.command.rawValue, "atMs": Int(r.at.timeIntervalSince1970 * 1000)]
  }
}
