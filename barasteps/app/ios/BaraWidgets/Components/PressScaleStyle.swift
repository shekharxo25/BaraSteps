import SwiftUI

/// Press feedback from the app's motion system: scale to 0.97 for 150 ms.
struct PressScaleStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? BaraTokens.Motion.pressScale : 1)
      .animation(.easeOut(duration: BaraTokens.Motion.Duration.press), value: configuration.isPressed)
  }
}
