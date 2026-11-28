import BaraWidgetCore
import SwiftUI
import WidgetKit

/// The Large widget's postcard card: next stop, or the postcard waiting in the
/// app once a stop is reached. Opens the journey.
struct NextStopCard: View {
  let stopLine: StopLine
  let palette: Palette
  let numbers: NumberStyle

  var body: some View {
    let title = stopLine.cardTitle()
    let subtitle = stopLine.cardSubtitle(numbers)
    Link(destination: BaraLinks.journey) {
      HStack(spacing: 12) {
        Image(systemName: stopLine.isReached ? "gift" : "mappin")
          .font(.title3.weight(.semibold))
          .foregroundStyle(palette.ring)
          .widgetAccentable()
          .frame(width: 44, height: 44)
          .background(palette.postIconBackground, in: .rect(cornerRadius: Radius.cardIcon))
          .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 0) {
          Text(title)
            .bara(TypeScale.widgetCardTitle)
            .foregroundStyle(palette.text)
          Text(subtitle)
            .bara(TypeScale.widgetCaption)
            .foregroundStyle(palette.text2)
        }
        .lineLimit(1)
        .contentTransition(.opacity)
        Spacer(minLength: 0)
      }
      .padding(Space.cardPadding)
      .background(palette.surface2, in: .rect(cornerRadius: Radius.card))
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("\(title). \(subtitle).")
    .accessibilityAddTraits(.isLink)
  }
}
