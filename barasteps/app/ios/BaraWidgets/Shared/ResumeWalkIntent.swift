// Compiled into BOTH targets (Runner and BaraWidgets).

import ActivityKit
import AppIntents
import BaraWidgetCore

/// Resume from the Live Activity.
struct ResumeWalkIntent: LiveActivityIntent {
  static let title: LocalizedStringResource = "Resume walk"
  static let isDiscoverable = false

  func perform() async throws -> some IntentResult {
    await WalkActivityUpdater.update { $0.resumed(at: .now) }
    WalkCommandBridge.send(.resume)
    return .result()
  }
}
