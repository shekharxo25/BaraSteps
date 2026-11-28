import SwiftUI
import WidgetKit

/// Lock Screen widgets (W2): accessoryCircular, accessoryRectangular,
/// accessoryInline. One colour over the wallpaper (vibrant), so Bara is the
/// glyph and the paw is a template image / custom symbol.
struct BaraLockScreenWidget: Widget {
  let kind = "BaraLockScreen"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: BaraProvider()) { entry in
      LockScreenView(entry: entry)
        .containerBackground(for: .widget) { Color.clear }
        .widgetURL(entry.model.state == .notConnected ? BaraLinks.connectHealth : BaraLinks.today)
    }
    .configurationDisplayName("Bara on the Lock Screen")
    // No streak here: the gallery text is the same for both holdout arms.
    .description("Steps and your goal at a glance.")
    .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
  }
}

#Preview("Circular", as: .accessoryCircular) {
  BaraLockScreenWidget()
} timeline: {
  BaraEntry.sample(.morning)
  BaraEntry.sample(.midday)
  BaraEntry.sample(.goal)
}

#Preview("Rectangular", as: .accessoryRectangular) {
  BaraLockScreenWidget()
} timeline: {
  BaraEntry.sample(.morning)
  BaraEntry.sample(.midday)
  BaraEntry.sample(.night)
}

#Preview("Inline", as: .accessoryInline) {
  BaraLockScreenWidget()
} timeline: {
  BaraEntry.sample(.midday)
}
