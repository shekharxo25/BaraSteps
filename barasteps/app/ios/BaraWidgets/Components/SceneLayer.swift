import BaraWidgetCore
import SwiftUI

/// The scene art with its light overlay: a hot-spring strip along the bottom
/// of the small widget, a meadow panel on the right of the wide ones. The
/// light cross-fades between entries; dark mode dims the scene (tokens).
struct SceneLayer: View {
  enum Kind { case small, wide }

  let kind: Kind
  let palette: Palette
  let light: SceneLight

  var body: some View {
    Image(kind == .small ? .sceneSmall : .sceneWide)
      .resizable()
      .scaledToFill()
      .colorMultiply(Color(white: palette.sceneBrightness))
      .saturation(palette.sceneSaturation)
      .overlay {
        LinearGradient(colors: light.colors, startPoint: .top, endPoint: .bottom)
          .animation(.easeInOut(duration: BaraTokens.Motion.Duration.widgetLight), value: light)
      }
      .frame(
        width: kind == .wide ? Space.panelWidthIOS : nil,
        height: kind == .small ? Space.smallSceneHeight : Space.panelHeight
      )
      .clipped()
      .frame(
        maxWidth: .infinity, maxHeight: .infinity,
        alignment: kind == .small ? .bottom : .topTrailing
      )
      .accessibilityHidden(true)
  }
}
