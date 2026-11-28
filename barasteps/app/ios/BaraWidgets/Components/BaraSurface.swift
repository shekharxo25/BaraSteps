import BaraWidgetCore
import SwiftUI

/// The widget surface: gradient, scene and time-of-day light. Drawn as the
/// container background, so StandBy and the tinted/clear modes remove it
/// (W5: "scene drawn inside the container background").
struct BaraSurface: View {
  let palette: Palette
  let scene: SceneLayer.Kind
  let light: SceneLight

  var body: some View {
    ZStack {
      LinearGradient(colors: palette.background, startPoint: .top, endPoint: .bottom)
      if palette.showScene {
        SceneLayer(kind: scene, palette: palette, light: light)
      }
    }
  }
}
