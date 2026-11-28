// Compiled into BOTH targets (Runner and BaraWidgets): an intent that opens
// the app must exist in the app so iOS can run it there.
// tool/ios/add_widget_target.rb adds every file in Shared/ to both targets.

import AppIntents
import BaraWidgetCore

/// Start walk: the home widget button and the Control Centre control. Opens
/// BaraSteps; the app reads the command and starts the walk and its Live
/// Activity.
struct StartWalkIntent: AppIntent {
  static let title: LocalizedStringResource = "Start walk"
  static let description: IntentDescription? = IntentDescription("Opens BaraSteps and starts a walk with Bara.")
  static let openAppWhenRun = true

  func perform() async throws -> some IntentResult {
    WalkCommandBridge.send(.start)
    return .result()
  }
}
