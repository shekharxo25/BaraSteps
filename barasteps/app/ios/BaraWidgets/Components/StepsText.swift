import SwiftUI

/// Steps that roll to their new value like the app's odometer. The number
/// never truncates: it shrinks to fit before the caption gives way.
struct StepsText: View {
  let steps: Int
  let text: String
  let style: BaraTokens.TextStyle
  let color: Color

  var body: some View {
    Text(text)
      .bara(style)
      .foregroundStyle(color)
      .contentTransition(.numericText(value: Double(steps)))
      .animation(.smooth, value: steps)
      .lineLimit(1)
      .minimumScaleFactor(0.6)
  }
}
