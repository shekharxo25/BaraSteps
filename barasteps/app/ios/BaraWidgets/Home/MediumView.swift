import BaraWidgetCore
import SwiftUI

/// Medium (364 × 170): steps, trail to the next stop, Start walk, streak, Bara.
struct MediumView: View {
  let entry: BaraEntry
  let palette: Palette
  let copy: WidgetCopy

  var body: some View {
    WideTop(entry: entry, palette: palette, copy: copy)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
  }
}
