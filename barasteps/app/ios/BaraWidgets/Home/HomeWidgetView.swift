import BaraWidgetCore
import SwiftUI
import WidgetKit

/// Picks the layout for the family and state, and draws the surface as the
/// removable container background.
struct HomeWidgetView: View {
  let entry: BaraEntry
  @Environment(\.widgetFamily) private var family
  @Environment(\.locale) private var locale

  var body: some View {
    let copy = WidgetCopy(numbers: NumberStyle(locale: locale))
    PaletteReader { palette in
      Group {
        if entry.model.state == .notConnected {
          NotConnectedView(model: entry.model, palette: palette, copy: copy, isSmall: family == .systemSmall)
        } else {
          switch family {
          case .systemSmall: SmallView(entry: entry, palette: palette, copy: copy)
          case .systemLarge: LargeView(entry: entry, palette: palette, copy: copy)
          default: MediumView(entry: entry, palette: palette, copy: copy)
          }
        }
      }
      .containerBackground(for: .widget) {
        BaraSurface(palette: palette, scene: family == .systemSmall ? .small : .wide, light: entry.model.light)
      }
      .widgetURL(entry.model.state == .notConnected ? BaraLinks.connectHealth : BaraLinks.today)
    }
  }
}
