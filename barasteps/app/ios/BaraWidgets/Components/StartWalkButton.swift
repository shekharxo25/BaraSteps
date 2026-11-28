import SwiftUI

/// "Start walk": an AppIntent button that opens the app on the walk; press
/// scales to 0.97 (W5 motion).
struct StartWalkButton: View {
  let palette: Palette

  var body: some View {
    Button(intent: StartWalkIntent()) {
      Label("Start walk", systemImage: "play.fill")
        .labelStyle(CompactLabelStyle())
        .bara(TypeScale.widgetButton)
        .foregroundStyle(palette.buttonText)
        .padding(.leading, 10)
        .padding(.trailing, 12)
        .frame(minHeight: 30)
        .background(palette.button, in: .capsule)
    }
    .buttonStyle(PressScaleStyle())
  }
}
