import BaraWidgetCore
import SwiftUI

/// Pause while walking, Resume while paused (LiveActivityIntents).
struct PauseResumeButton: View {
  let state: WalkState
  let background: Color
  let foreground: Color

  var body: some View {
    Group {
      if state.isPaused {
        Button(intent: ResumeWalkIntent()) {
          WalkPillLabel(title: "Resume", systemImage: "play.fill", foreground: foreground, background: background)
        }
      } else {
        Button(intent: PauseWalkIntent()) {
          WalkPillLabel(title: "Pause", systemImage: "pause.fill", foreground: foreground, background: background)
        }
      }
    }
    .buttonStyle(PressScaleStyle())
  }
}
