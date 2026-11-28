import SwiftUI
import WidgetKit

/// Resolves the palette for the current rendering mode (W5 "Rendering modes"):
/// accented → tinted, vibrant → vibrant, background removed (StandBy) →
/// standby, otherwise full colour or dark.
struct PaletteReader<Content: View>: View {
  @Environment(\.widgetRenderingMode) private var renderingMode
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.showsWidgetContainerBackground) private var showsBackground
  @ViewBuilder var content: (Palette) -> Content

  var body: some View { content(palette) }

  private var palette: Palette {
    switch renderingMode {
    case .accented: BaraTokens.WidgetPalettes.tinted
    case .vibrant: BaraTokens.WidgetPalettes.vibrant
    default:
      if !showsBackground {
        BaraTokens.WidgetPalettes.standby
      } else if colorScheme == .dark {
        BaraTokens.WidgetPalettes.dark
      } else {
        BaraTokens.WidgetPalettes.color
      }
    }
  }
}
