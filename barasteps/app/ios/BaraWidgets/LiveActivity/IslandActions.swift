import BaraWidgetCore
import SwiftUI

/// Dynamic Island expanded, bottom: Pause/Resume and End walk.
struct IslandActions: View {
  let state: WalkState

  var body: some View {
    HStack(spacing: 8) {
      PauseResumeButton(state: state, background: BaraTokens.DynamicIsland.pauseBackground, foreground: .white)
      Button(intent: EndWalkIntent()) {
        WalkPillLabel(
          title: "End walk", foreground: BaraTokens.DynamicIsland.endText,
          background: BaraTokens.DynamicIsland.tint)
      }
      .buttonStyle(PressScaleStyle())
    }
    .padding(.top, 6)
  }
}
