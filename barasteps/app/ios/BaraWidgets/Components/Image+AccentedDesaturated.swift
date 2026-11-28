import SwiftUI
import WidgetKit

extension Image {
  /// Bara keeps its shading but takes the tint in the accented rendering mode.
  /// `widgetAccentedRenderingMode` is iOS 18+; on iOS 17 the image is unchanged.
  /// It returns a view, not an `Image`, so apply `resizable()` before this.
  @ViewBuilder
  func accentedDesaturated() -> some View {
    if #available(iOS 18.0, *) {
      widgetAccentedRenderingMode(.accentedDesaturated)
    } else {
      self
    }
  }
}
