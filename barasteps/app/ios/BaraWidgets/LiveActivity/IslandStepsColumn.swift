import BaraWidgetCore
import SwiftUI

/// Dynamic Island expanded, trailing: steps and kilometres.
struct IslandStepsColumn: View {
  let state: WalkState
  @Environment(\.locale) private var locale

  var body: some View {
    VStack(alignment: .trailing, spacing: 0) {
      WalkSteps(steps: state.steps)
        .bara(TypeScale.islandSteps)
        .foregroundStyle(BaraTokens.DynamicIsland.text)
      Text("\(NumberStyle(locale: locale).kilometres(state.distanceMetres)) km")
        .bara(TypeScale.widgetCaption)
        .foregroundStyle(BaraTokens.DynamicIsland.text2)
    }
  }
}
