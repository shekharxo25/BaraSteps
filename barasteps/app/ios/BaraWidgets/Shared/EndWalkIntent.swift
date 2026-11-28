// Compiled into BOTH targets (Runner and BaraWidgets).

import ActivityKit
import AppIntents
import BaraWidgetCore

/// End from the Live Activity. Asks nothing more: the walk is saved either
/// way and the summary waits in the app (W2).
struct EndWalkIntent: LiveActivityIntent {
  static let title: LocalizedStringResource = "End walk"
  static let isDiscoverable = false

  func perform() async throws -> some IntentResult {
    await WalkActivityUpdater.endAll()
    WalkCommandBridge.send(.end)
    return .result()
  }
}
