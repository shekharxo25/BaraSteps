import BaraWidgetCore
import SwiftUI
import WidgetKit

/// accessoryRectangular: Bara glyph, steps, a small goal bar, the streak line
/// (the steps left to today's goal when the streak is off).
struct RectangularView: View {
  let model: WidgetModel
  let copy: WidgetCopy
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    HStack(spacing: 10) {
      Image(model.pose.glyph)
        .renderingMode(.template)
        .resizable()
        .scaledToFit()
        .frame(width: Space.glyphRect, height: Space.glyphRect)
        .id(model.pose == .sleeping)
        .transition(reduceMotion ? .opacity : .push(from: .bottom))
        .widgetAccentable()
        .accessibilityHidden(true)
      if model.state == .ready {
        VStack(alignment: .leading, spacing: 0) {
          HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(copy.stepsText(model))
              .bara(TypeScale.lockRectNumber)
              .contentTransition(.numericText(value: Double(model.steps)))
            Text(" steps")
              .bara(TypeScale.lockRectUnit)
              .opacity(0.8)
          }
          .lineLimit(1)
          .minimumScaleFactor(0.7)
          Capsule()
            .fill(BaraTokens.LockScreen.barTrack)
            .overlay(alignment: .leading) {
              Capsule()
                .fill(.white)
                .scaleEffect(x: max(model.goalFraction, 0.001), anchor: .leading)
                .animation(.smooth, value: model.goalFraction)
                .widgetAccentable()
            }
            .frame(height: 6)
            .padding(.top, 6)
            .padding(.bottom, 5)
          Text(copy.rectangularLine(model))
            .bara(TypeScale.lockRectLine)
            .opacity(0.78)
            .lineLimit(1)
            .contentTransition(.opacity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      } else {
        Text(copy.notConnectedTitle)
          .bara(TypeScale.lockRectLine)
          .lineLimit(2)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .foregroundStyle(.white)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(copy.rectangularLabel(model))
  }
}
