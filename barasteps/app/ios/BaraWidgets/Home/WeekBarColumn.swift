import BaraWidgetCore
import SwiftUI
import WidgetKit

/// One day of the week: the bar and its weekday letter.
struct WeekBarColumn: View {
  let bar: WeekBar
  let palette: Palette

  private var isToday: Bool { bar.kind == .today }

  private var color: Color {
    switch bar.kind {
    case .today: palette.ring
    case .future: palette.track
    case .pastGoal: palette.goalBar
    case .past: palette.text2.opacity(0.35)
    }
  }

  var body: some View {
    VStack(spacing: 5) {
      RoundedRectangle(cornerRadius: Radius.weekBar)
        .fill(color)
        .scaleEffect(y: bar.fraction, anchor: .bottom)
        .animation(.smooth, value: bar.fraction)
        .widgetAccentable(isToday)
        .frame(maxWidth: 30, maxHeight: Space.weekBarHeight)
      Text(bar.label)
        .font(.caption2.weight(isToday ? .heavy : .medium))
        .foregroundStyle(isToday ? palette.text : palette.text2)
    }
    .frame(maxWidth: .infinity)
  }
}
