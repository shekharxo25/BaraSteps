import SwiftUI
import WidgetKit

/// The BaraWidgets extension: Home Screen / StandBy, Lock Screen, the walk
/// Live Activity and (iOS 18+) the Start walk control.
@main
struct BaraWidgetsBundle: WidgetBundle {
  var body: some Widget {
    BaraHomeWidget()
    BaraLockScreenWidget()
    WalkLiveActivity()
    if #available(iOS 18.0, *) {
      StartWalkControl()
    }
  }
}
