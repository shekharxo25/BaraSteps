import BaraWidgetCore
import SwiftUI

/// Lock Screen banner (W2 phone B): Bara tile, timer, steps and distance, the
/// bar toward today's goal, Pause and End.
struct WalkBannerView: View {
  let state: WalkState
  @Environment(\.locale) private var locale

  private typealias Colors = BaraTokens.LiveActivity

  var body: some View {
    let copy = WidgetCopy(numbers: NumberStyle(locale: locale))
    VStack(spacing: 12) {
      HStack(spacing: 12) {
        BaraTile(size: 64, radius: Radius.activityTile, background: Colors.tile)
        VStack(alignment: .leading, spacing: 2) {
          HStack(spacing: 6) {
            Circle()
              .fill(Colors.liveDot)
              .frame(width: 7, height: 7)
            Text(state.isPaused ? "Paused" : "Walking with Bara")
              .bara(TypeScale.activityLabel)
              .foregroundStyle(Colors.label)
          }
          WalkTimer(state: state)
            .bara(TypeScale.activityTimer)
            .foregroundStyle(Colors.text)
        }
        Spacer(minLength: 0)
        VStack(alignment: .trailing, spacing: 0) {
          WalkSteps(steps: state.steps)
            .bara(TypeScale.activitySteps)
            .foregroundStyle(Colors.text)
          Text("steps, \(copy.numbers.kilometres(state.distanceMetres)) km")
            .bara(TypeScale.widgetCaption)
            .foregroundStyle(Colors.text2)
        }
      }
      Capsule()
        .fill(Colors.track)
        .overlay(alignment: .leading) {
          Capsule()
            .fill(Colors.fill)
            .scaleEffect(x: max(state.goalFraction, 0.001), anchor: .leading)
            .animation(.smooth, value: state.goalFraction)
        }
        .frame(height: 6)
      HStack(spacing: 8) {
        Text(copy.liveActivityGoalLine(todaySteps: state.todaySteps, goal: state.goal))
          .bara(TypeScale.widgetCaption)
          .foregroundStyle(Colors.text2)
          .lineLimit(1)
        Spacer(minLength: 0)
        PauseResumeButton(state: state, background: Colors.pauseBackground, foreground: Colors.pauseText)
          .fixedSize()
        Button(intent: EndWalkIntent()) {
          WalkPillLabel(title: "End", foreground: Colors.endText, background: Colors.endBackground)
        }
        .buttonStyle(PressScaleStyle())
        .fixedSize()
      }
    }
    .padding(EdgeInsets(top: 14, leading: 12, bottom: 14, trailing: 14))
    .accessibilityElement(children: .contain)
    .accessibilityLabel(
      copy.liveActivityLabel(
        elapsedSeconds: state.elapsed(at: .now), steps: state.steps, metres: state.distanceMetres,
        paused: state.isPaused))
  }
}
