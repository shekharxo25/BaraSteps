import BaraWidgetCore
import SwiftUI

/// Steps, caption, trail and stop line: the informational part of the wide
/// widgets, read by VoiceOver as one element so Start walk stays its own button.
struct TodaySummary: View {
  let entry: BaraEntry
  let palette: Palette
  let copy: WidgetCopy

  var body: some View {
    let m = entry.model
    VStack(alignment: .leading, spacing: 0) {
      StepsText(steps: m.steps, text: copy.stepsText(m), style: TypeScale.widgetNumberMedium, color: palette.text)
      Text(copy.wideCaption(m))
        .bara(TypeScale.widgetCaptionWide)
        .foregroundStyle(palette.text2)
        .lineLimit(1)
      Trail(fraction: m.journeyFraction, stopMark: entry.stopMark, palette: palette)
        .padding(.top, Space.trailTop - 6)
        .padding(.horizontal, 2)
      Text(copy.stopLine(m))
        .bara(TypeScale.widgetCaption)
        .foregroundStyle(palette.text2)
        .lineLimit(1)
        .contentTransition(.opacity)
        .padding(.top, Space.stopLineTop - 6)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(copy.homeLabel(m))
  }
}
