import BaraWidgetCore
import SwiftUI
import WidgetKit

/// Picks the Lock Screen layout for the family.
struct LockScreenView: View {
  let entry: BaraEntry
  @Environment(\.widgetFamily) private var family
  @Environment(\.locale) private var locale

  var body: some View {
    let copy = WidgetCopy(numbers: NumberStyle(locale: locale))
    switch family {
    case .accessoryCircular: CircularView(model: entry.model, copy: copy)
    case .accessoryInline: InlineView(model: entry.model, copy: copy)
    default: RectangularView(model: entry.model, copy: copy)
    }
  }
}
