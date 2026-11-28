import BaraWidgetCore
import SwiftUI

extension BaraPose {
  /// The pose's render in the asset catalog (generated asset symbols).
  var image: ImageResource {
    switch self {
    case .waking: .baraWaking
    case .walking: .baraWalking
    case .goal: .baraGoal
    case .sleeping: .baraSleeping
    case .resting: .baraResting
    case .encouraging: .baraEncouraging
    }
  }

  /// The one-colour Lock Screen glyph: eyes narrowed at night.
  var glyph: ImageResource { self == .sleeping ? .baraGlyphSleepy : .baraGlyph }
}
