import BaraWidgetCore
import SwiftUI

/// The 170-point top band shared by Medium and Large: today's summary, Start
/// walk and the streak on the left, Bara over the meadow on the right. With
/// the streak off (the holdout's control arm) Start walk stands alone.
struct WideTop: View {
  let entry: BaraEntry
  let palette: Palette
  let copy: WidgetCopy

  var body: some View {
    ZStack(alignment: .topTrailing) {
      BaraArt(pose: entry.model.pose, size: Space.baraMediumIOS)
        .padding(.top, Space.baraTopIOS)
        .padding(.trailing, Space.baraRightIOS)

      VStack(alignment: .leading, spacing: 0) {
        TodaySummary(entry: entry, palette: palette, copy: copy)
        HStack(spacing: Space.rowGap) {
          StartWalkButton(palette: palette)
          if entry.model.showsStreak {
            StreakChip(streak: entry.model.streak, palette: palette, showsDays: true, height: 30)
          }
        }
        .padding(.top, Space.actionsTop)
      }
      .frame(width: 190, alignment: .leading)
      .padding(.leading, Space.mediumInset)
      .padding(.top, 14)
      .frame(maxWidth: .infinity, alignment: .topLeading)
    }
    .frame(height: Space.panelHeight, alignment: .top)
  }
}
