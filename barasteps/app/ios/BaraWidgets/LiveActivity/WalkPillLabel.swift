import SwiftUI

/// The pill used by the Live Activity's Pause/Resume/End buttons. Always has a
/// text title, so VoiceOver reads the action.
struct WalkPillLabel: View {
  let title: LocalizedStringResource
  var systemImage: String?
  let foreground: Color
  let background: Color

  var body: some View {
    Group {
      if let systemImage {
        Label(title, systemImage: systemImage)
          .labelStyle(CompactLabelStyle())
      } else {
        Text(title)
      }
    }
    .bara(TypeScale.activityButton)
    .foregroundStyle(foreground)
    .padding(.horizontal, 14)
    .frame(maxWidth: .infinity, minHeight: 34)
    .background(background, in: .capsule)
  }
}
