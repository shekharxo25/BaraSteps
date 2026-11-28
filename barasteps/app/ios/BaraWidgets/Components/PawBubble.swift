import SwiftUI
import WidgetKit

/// The paw at the tip of the trail: a small disc with the paw in the ring colour.
struct PawBubble: View {
  let palette: Palette

  var body: some View {
    Paw(size: 12)
      .foregroundStyle(palette.ring)
      .frame(width: Space.pawBubble, height: Space.pawBubble)
      .background(palette.pawBackground, in: .circle)
      .shadow(color: BaraTokens.Semantic.text.opacity(0.18), radius: 1.5, y: 1)
      .widgetAccentable()
  }
}
