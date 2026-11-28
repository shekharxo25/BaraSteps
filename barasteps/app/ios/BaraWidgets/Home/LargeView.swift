import BaraWidgetCore
import SwiftUI

/// Large (364 × 382): the medium content, this week's bars and the next-stop
/// postcard card.
struct LargeView: View {
  let entry: BaraEntry
  let palette: Palette
  let copy: WidgetCopy

  var body: some View {
    VStack(spacing: 0) {
      WideTop(entry: entry, palette: palette, copy: copy)
      VStack(alignment: .leading, spacing: 0) {
        HStack(alignment: .firstTextBaseline) {
          Text("This week")
            .bara(TypeScale.widgetSectionTitle)
            .foregroundStyle(palette.text)
          Spacer()
          Text(entry.weekLine)
            .bara(TypeScale.widgetCaption)
            .foregroundStyle(palette.text2)
        }
        WeekBars(bars: entry.week, palette: palette)
          .frame(height: Space.weekBarsHeight)
          .padding(.top, 8)
        NextStopCard(stopLine: entry.model.stopLine, palette: palette, numbers: copy.numbers)
          .padding(.top, Space.cardTop)
      }
      .padding(.horizontal, Space.mediumInset)
      .padding(.top, Space.weekTop - Space.panelHeight)
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
  }
}
