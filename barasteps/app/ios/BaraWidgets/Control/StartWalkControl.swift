import SwiftUI
import WidgetKit

/// "Start walk" control for Control Centre, the Lock Screen and the Action
/// button (iOS 18+, W3). One tap opens BaraSteps on the walk screen; the app
/// then starts the walk and its Live Activity.
@available(iOS 18.0, *)
struct StartWalkControl: ControlWidget {
  static let kind = "com.barasteps.control.startWalk"

  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(kind: Self.kind) {
      ControlWidgetButton(action: StartWalkIntent()) {
        // The paw image; swap to the custom SF Symbol once exported (README).
        Label("Start walk", image: .paw)
      }
      .tint(BaraTokens.Control.badge)
    }
    .displayName("Start walk")
    .description("Start a walk with Bara.")
  }
}
