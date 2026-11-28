import SwiftUI

/// The paw as a template image (switch to the custom SF Symbol once it's
/// exported; see README). Decorative.
struct Paw: View {
  let size: Double

  var body: some View {
    Image(.paw)
      .renderingMode(.template)
      .resizable()
      .scaledToFit()
      .frame(width: size, height: size)
      .accessibilityHidden(true)
  }
}
