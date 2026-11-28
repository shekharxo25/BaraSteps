import BaraWidgetCore
import SwiftUI

/// Dynamic Island minimal (another app shares the island): goal ring and paw
/// in the island tint (#FFB98A, the only place Caramel lightens).
struct IslandMinimal: View {
  let state: WalkState

  var body: some View {
    ZStack {
      GoalRing(
        fraction: state.goalFraction, lineWidth: 3,
        track: BaraTokens.DynamicIsland.tintTrack, ring: BaraTokens.DynamicIsland.tint)
      Paw(size: 13)
        .foregroundStyle(BaraTokens.DynamicIsland.tint)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(state.isPaused ? "Walk paused" : "Walking with Bara")
  }
}
