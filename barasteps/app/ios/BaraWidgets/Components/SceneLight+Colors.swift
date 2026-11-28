import BaraWidgetCore
import SwiftUI

extension SceneLight {
  /// The overlay gradient (top, bottom) from the generated tokens.
  var colors: [Color] {
    switch self {
    case .morning: BaraTokens.SceneLight.morning
    case .midday: BaraTokens.SceneLight.midday
    case .golden: BaraTokens.SceneLight.golden
    case .night: BaraTokens.SceneLight.night
    }
  }
}
