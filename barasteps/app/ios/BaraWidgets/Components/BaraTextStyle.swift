import SwiftUI

/// Applies a token text style and scales it with Dynamic Type (W5: "Text
/// scales with Dynamic Type up to the size WidgetKit allows").
struct BaraTextStyle: ViewModifier {
  let style: BaraTokens.TextStyle
  @ScaledMetric private var scale: Double

  init(_ style: BaraTokens.TextStyle) {
    self.style = style
    _scale = ScaledMetric(wrappedValue: 1, relativeTo: style.relativeTo)
  }

  func body(content: Content) -> some View {
    content
      .font(style.font(scale: scale))
      .tracking(style.tracking)
      .lineSpacing(max(style.lineHeight - style.size * 1.2, 0) * scale)
  }
}

extension View {
  /// A token text style (`BaraTokens.Typography`) with Dynamic Type scaling.
  func bara(_ style: BaraTokens.TextStyle) -> some View {
    modifier(BaraTextStyle(style))
  }
}
