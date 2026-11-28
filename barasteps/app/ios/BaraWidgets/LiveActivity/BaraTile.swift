import BaraWidgetCore
import SwiftUI

/// Walking Bara cropped into a rounded tile (banner, island).
struct BaraTile: View {
  let size: Double
  let radius: Double
  let background: Color

  var body: some View {
    Image(BaraPose.walking.image)
      .resizable()
      .scaledToFit()
      .frame(width: size * 1.05, height: size * 1.05)
      .offset(y: size * 0.08)
      .frame(width: size, height: size)
      .background(background)
      .clipShape(.rect(cornerRadius: radius))
      .accessibilityHidden(true)
  }
}
