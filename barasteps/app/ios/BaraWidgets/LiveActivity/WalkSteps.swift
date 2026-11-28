import BaraWidgetCore
import SwiftUI

/// The walk's steps, rolling in on each update.
struct WalkSteps: View {
  let steps: Int
  @Environment(\.locale) private var locale

  var body: some View {
    Text(NumberStyle(locale: locale).steps(steps))
      .contentTransition(.numericText(value: Double(steps)))
      .animation(.smooth, value: steps)
  }
}
