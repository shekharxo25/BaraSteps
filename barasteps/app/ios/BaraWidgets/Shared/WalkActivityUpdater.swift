// Compiled into BOTH targets (Runner and BaraWidgets).

import ActivityKit
import BaraWidgetCore
import Foundation

/// Applies a change to every running walk activity (there is at most one).
/// Used by the Live Activity intents and by the Runner's `barasteps/walk` channel.
enum WalkActivityUpdater {
  static func update(_ change: @Sendable (WalkState) -> WalkState) async {
    for activity in Activity<WalkActivityAttributes>.activities {
      await activity.update(ActivityContent(state: change(activity.content.state), staleDate: nil))
    }
  }

  /// Ends every walk activity immediately, frozen at its final time.
  static func endAll() async {
    for activity in Activity<WalkActivityAttributes>.activities {
      let final = activity.content.state.paused(at: .now)
      await activity.end(ActivityContent(state: final, staleDate: nil), dismissalPolicy: .immediate)
    }
  }
}
