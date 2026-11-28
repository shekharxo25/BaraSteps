import BaraWidgetCore
import SwiftUI

/// Dynamic Island expanded, centre: "With Bara" and the timer in the island tint.
struct IslandTimerColumn: View {
  let state: WalkState

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(state.isPaused ? "Paused" : "With Bara")
        .bara(TypeScale.activityLabel)
        .foregroundStyle(BaraTokens.DynamicIsland.text2)
      WalkTimer(state: state)
        .bara(TypeScale.islandTimer)
        .foregroundStyle(BaraTokens.DynamicIsland.tint)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
