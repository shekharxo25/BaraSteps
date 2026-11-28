import SwiftUI

/// Icon and title side by side with the design's tight 5-point gap and a
/// smaller icon (the pills in the widgets and the Live Activity).
struct CompactLabelStyle: LabelStyle {
  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: 5) {
      configuration.icon
        .imageScale(.small)
      configuration.title
    }
  }
}
