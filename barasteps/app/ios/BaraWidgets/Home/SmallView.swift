import BaraWidgetCore
import SwiftUI
import WidgetKit

/// Small (170 × 170): ring, steps, streak, Bara in the hot-spring scene. One
/// accessibility element with the W5 label. No streak chip when the streak is
/// off (the holdout's control arm). Also the StandBy layout.
struct SmallView: View {
  let entry: BaraEntry
  let palette: Palette
  let copy: WidgetCopy

  var body: some View {
    let m = entry.model
    ZStack(alignment: .bottomTrailing) {
      VStack(alignment: .leading, spacing: 0) {
        HStack(alignment: .top) {
          ZStack {
            GoalRing(
              fraction: m.goalFraction, lineWidth: Space.smallRingStroke,
              track: palette.track, ring: palette.ring)
            Paw(size: 16)
              .foregroundStyle(palette.ring)
              .widgetAccentable()
          }
          .frame(width: Space.smallRingSize, height: Space.smallRingSize)
          Spacer(minLength: 4)
          if m.showsStreak {
            StreakChip(streak: m.streak, palette: palette)
              .padding(.top, 2)
          }
        }
        StepsText(steps: m.steps, text: copy.stepsText(m), style: TypeScale.widgetNumberSmall, color: palette.text)
          .padding(.top, 4)
        Text(copy.smallCaption(m))
          .bara(TypeScale.widgetCaption)
          .foregroundStyle(palette.text2)
          .lineLimit(1)
        Spacer(minLength: 0)
      }
      .padding(.leading, Space.smallInset)
      .padding(.trailing, Space.chipInset)
      .padding(.top, Space.smallInset)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

      BaraArt(pose: m.pose, size: Space.baraSmall)
        .offset(x: 4)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(copy.homeLabel(m))
  }
}
