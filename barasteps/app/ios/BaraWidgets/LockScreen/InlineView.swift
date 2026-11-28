import BaraWidgetCore
import SwiftUI

/// accessoryInline: paw + "6,420 steps, 12-day streak" (just the steps when
/// the streak is off). Inline widgets show one
/// text and one image; the shorter form fits narrow slots.
struct InlineView: View {
  let model: WidgetModel
  let copy: WidgetCopy

  var body: some View {
    ViewThatFits {
      Label {
        Text(model.state == .ready ? copy.inlineLine(model) : copy.notConnectedTitle)
      } icon: {
        Image(.paw)
          .renderingMode(.template)
      }
      Text(model.state == .ready ? copy.stepsWithUnit(model.steps) : copy.notConnectedShort)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(copy.inlineLabel(model))
  }
}
