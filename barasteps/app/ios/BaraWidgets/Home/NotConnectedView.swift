import BaraWidgetCore
import SwiftUI
import WidgetKit

/// First install / no snapshot yet (W5 states): Bara waving and "Tap to
/// connect Apple Health". No numbers.
struct NotConnectedView: View {
  let model: WidgetModel
  let palette: Palette
  let copy: WidgetCopy
  let isSmall: Bool

  var body: some View {
    HStack(alignment: .bottom, spacing: 8) {
      VStack(alignment: .leading, spacing: 6) {
        Paw(size: 18)
          .foregroundStyle(palette.ring)
          .widgetAccentable()
        Spacer(minLength: 0)
        Text(copy.notConnectedTitle)
          .bara(isSmall ? TypeScale.widgetCardTitle : TypeScale.headline)
          .foregroundStyle(palette.text)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(Space.smallInset)
      Spacer(minLength: 0)
      BaraArt(pose: model.pose, size: isSmall ? 72 : Space.baraMediumIOS)
        .padding(.trailing, isSmall ? 0 : Space.baraRightIOS)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(copy.homeLabel(model))
  }
}
