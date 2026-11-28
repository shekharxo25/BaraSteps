import BaraWidgetCore
import SwiftUI
import WidgetKit

/// accessoryCircular: goal ring gauge, paw, steps shortened ("4.4k").
struct CircularView: View {
  let model: WidgetModel
  let copy: WidgetCopy

  var body: some View {
    ZStack {
      AccessoryWidgetBackground()
      GoalRing(
        fraction: model.goalFraction, lineWidth: Space.lockGaugeStroke,
        track: BaraTokens.LockScreen.gaugeTrack, ring: .white)
      VStack(spacing: 1) {
        Paw(size: 14)
        if model.state == .ready {
          Text(copy.shortSteps(model))
            .bara(TypeScale.lockCircularNumber)
            .contentTransition(.numericText(value: Double(model.steps)))
            .minimumScaleFactor(0.7)
            .lineLimit(1)
        }
      }
      .foregroundStyle(.white)
      .padding(6)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(copy.circularLabel(model))
  }
}
