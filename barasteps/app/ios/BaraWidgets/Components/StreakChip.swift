import SwiftUI

/// Streak chip: leaf + number (+ "days" in the wide layout). Decorative; the
/// widget's label reads the streak.
struct StreakChip: View {
  let streak: Int
  let palette: Palette
  var showsDays = false
  var height = 24.0

  var body: some View {
    HStack(spacing: 4) {
      Image(systemName: "leaf.fill")
        .font(.caption2.bold())
      Text(streak, format: .number)
        .bara(TypeScale.widgetChip)
        .contentTransition(.numericText(value: Double(streak)))
      if showsDays {
        Text("days")
          .bara(TypeScale.widgetChipUnit)
      }
    }
    .foregroundStyle(palette.chipText)
    .padding(.horizontal, showsDays ? 9 : 8)
    .frame(minHeight: height)
    .background(palette.chip, in: .capsule)
    .fixedSize()
    .accessibilityHidden(true)
  }
}
