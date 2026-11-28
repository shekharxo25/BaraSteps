import BaraWidgetCore
import SwiftUI
import WidgetKit

/// Bara in a pose. Pushes up into a new pose (cross-fades with Reduce
/// Motion); in the tinted mode it takes the accent desaturated (iOS 18+), as
/// W5 specifies. Decorative: the widget's label already says everything.
struct BaraArt: View {
  let pose: BaraPose
  let size: Double
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.colorScheme) private var colorScheme

  var body: some View {
    Image(pose.image)
      .accentedDesaturated()
      .resizable()
      .scaledToFit()
      .colorMultiply(colorScheme == .dark ? Color(white: 0.94) : .white)
      .frame(width: size, height: size)
      .id(pose)
      .transition(reduceMotion ? .opacity : .push(from: .bottom))
      .animation(reduceMotion ? .easeInOut(duration: BaraTokens.Motion.Duration.reduceMotionFade) : .smooth, value: pose)
      .invalidatableContent()
      .accessibilityHidden(true)
  }
}
