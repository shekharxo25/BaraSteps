// Compiled into BOTH targets (Runner and BaraWidgets).

import ActivityKit
import AppIntents
import BaraWidgetCore

/// Pause from the Live Activity; runs in the app's process without unlocking.
struct PauseWalkIntent: LiveActivityIntent {
  static let title: LocalizedStringResource = "Pause walk"
  static let isDiscoverable = false

  func perform() async throws -> some IntentResult {
    await WalkActivityUpdater.update { $0.paused(at: .now) }
    WalkCommandBridge.send(.pause)
    return .result()
  }
}
