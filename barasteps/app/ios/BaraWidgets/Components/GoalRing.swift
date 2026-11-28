import SwiftUI
import WidgetKit

/// The goal ring: fills from the old value to the new one; the accented part
/// in the tinted mode.
struct GoalRing: View {
  let fraction: Double
  let lineWidth: Double
  let track: Color
  let ring: Color

  var body: some View {
    ZStack {
      Circle().stroke(track, lineWidth: lineWidth)
      Circle()
        .trim(from: 0, to: fraction)
        .stroke(ring, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        .rotationEffect(.degrees(-90))
        .animation(.smooth, value: fraction)
        .widgetAccentable()
    }
    .padding(lineWidth / 2)
    .accessibilityHidden(true)
  }
}
