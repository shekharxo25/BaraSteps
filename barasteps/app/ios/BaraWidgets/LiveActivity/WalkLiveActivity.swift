import ActivityKit
import BaraWidgetCore
import SwiftUI
import WidgetKit

/// The walk Live Activity (W2): Lock Screen banner and Dynamic Island compact,
/// minimal and expanded. The timer counts every second by itself
/// (`Text(timerInterval:)`); steps roll in whenever the app pushes an update.
/// Pause and End are LiveActivityIntents, so they work without unlocking.
struct WalkLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: WalkActivityAttributes.self) { context in
      WalkBannerView(state: context.state)
        .activityBackgroundTint(BaraTokens.LiveActivity.background)
        .activitySystemActionForegroundColor(BaraTokens.LiveActivity.text)
        .widgetURL(BaraLinks.walk)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          BaraTile(size: 52, radius: Radius.islandTile, background: BaraTokens.DynamicIsland.tile)
        }
        DynamicIslandExpandedRegion(.center) {
          IslandTimerColumn(state: context.state)
        }
        DynamicIslandExpandedRegion(.trailing) {
          IslandStepsColumn(state: context.state)
        }
        DynamicIslandExpandedRegion(.bottom) {
          IslandActions(state: context.state)
        }
      } compactLeading: {
        BaraTile(size: 26, radius: 13, background: BaraTokens.DynamicIsland.tile)
      } compactTrailing: {
        WalkTimer(state: context.state)
          .bara(TypeScale.islandCompactTimer)
          .foregroundStyle(BaraTokens.DynamicIsland.tint)
          .frame(maxWidth: 56)
      } minimal: {
        IslandMinimal(state: context.state)
      }
      .keylineTint(BaraTokens.DynamicIsland.tint)
      .widgetURL(BaraLinks.walk)
    }
  }
}

#Preview("Banner", as: .content, using: WalkActivityAttributes(walkId: "preview")) {
  WalkLiveActivity()
} contentStates: {
  WalkState(timerStart: .now.addingTimeInterval(-1122), steps: 2014, distanceMetres: 1490, todaySteps: 4380, goal: 8000)
  WalkState(
    timerStart: .now.addingTimeInterval(-1122), pausedElapsed: 1122, steps: 2014, distanceMetres: 1490,
    todaySteps: 4380, goal: 8000)
}
