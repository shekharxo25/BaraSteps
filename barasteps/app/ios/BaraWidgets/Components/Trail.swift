import SwiftUI
import WidgetKit

/// The trail toward the next journey stop, with the paw riding its tip. The
/// fill scales from the leading edge and the paw slides with `visualEffect`,
/// so nothing has to measure the layout (W5 motion: "Trail grows, the paw
/// slides to the new tip").
struct Trail: View {
  let fraction: Double
  /// Where the next stop sits on the trail (0...1), or nil.
  let stopMark: Double?
  let palette: Palette

  var body: some View {
    let tip = fraction
    let bubble = Space.pawBubble
    ZStack(alignment: .leading) {
      Capsule()
        .fill(palette.track)
        .frame(height: Space.trailHeight)
      Capsule()
        .fill(palette.ring)
        .frame(height: Space.trailHeight)
        .scaleEffect(x: max(tip, 0.001), anchor: .leading)
        .widgetAccentable()
      if let stopMark {
        Circle()
          .fill(palette.text2.opacity(0.7))
          .frame(width: 6, height: 6)
          .frame(maxWidth: .infinity, alignment: .leading)
          .visualEffect { content, proxy in
            content.offset(x: proxy.size.width * stopMark - 3)
          }
      }
      PawBubble(palette: palette)
        .frame(maxWidth: .infinity, alignment: .leading)
        .visualEffect { content, proxy in
          content.offset(x: proxy.size.width * tip - bubble / 2)
        }
    }
    .frame(height: bubble)
    .animation(.smooth, value: tip)
    .accessibilityHidden(true)
  }
}
