import SwiftUI
import WidgetKit

/// Home Screen (and StandBy) widget: systemSmall, systemMedium, systemLarge
/// (W1, W3, W5). Layout follows Widget.dc.html.
struct BaraHomeWidget: Widget {
  let kind = "BaraHome"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: BaraProvider()) { entry in
      HomeWidgetView(entry: entry)
    }
    .configurationDisplayName("Today with Bara")
    // No streak here: the gallery text is the same for both holdout arms.
    .description("Today's steps and the trail to the next stop.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    .contentMarginsDisabled()
    .containerBackgroundRemovable(true)
  }
}

#Preview("Small", as: .systemSmall) {
  BaraHomeWidget()
} timeline: {
  BaraEntry.sample(.morning)
  BaraEntry.sample(.midday)
  BaraEntry.sample(.goal)
  BaraEntry.sample(.night)
}

#Preview("Medium", as: .systemMedium) {
  BaraHomeWidget()
} timeline: {
  BaraEntry.sample(.midday)
  BaraEntry.sample(.goal)
}

#Preview("Large", as: .systemLarge) {
  BaraHomeWidget()
} timeline: {
  BaraEntry.sample(.midday)
  BaraEntry.sample(.night)
}
