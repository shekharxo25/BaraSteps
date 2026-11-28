import BaraWidgetCore
import SwiftUI
import WidgetKit

/// This week's bars (Large widget). Bars grow from the bottom; today's bar is
/// the accented one in the tinted mode. Decorative: the line above reads the
/// goal-day count.
struct WeekBars: View {
  let bars: [WeekBar]
  let palette: Palette

  var body: some View {
    HStack(alignment: .bottom, spacing: 8) {
      ForEach(bars) { bar in
        WeekBarColumn(bar: bar, palette: palette)
      }
    }
    .accessibilityHidden(true)
  }
}
