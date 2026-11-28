import BaraWidgetCore
import SwiftUI

/// Counts up every second while walking (the system updates it, no timeline
/// needed); frozen while paused.
struct WalkTimer: View {
  let state: WalkState

  var body: some View {
    Group {
      if let frozen = state.pausedElapsed {
        Text(WalkState.clock(frozen))
      } else {
        Text(timerInterval: state.timerStart...state.timerStart.addingTimeInterval(24 * 3600), countsDown: false)
      }
    }
    .monospacedDigit()
  }
}
