import BaraWidgetCore
import Foundation
import WidgetKit

/// Reads the App Group snapshot (never HealthKit: health data is locked with
/// the phone) and pre-schedules the time-of-day entries: now, 07:30, 12:00,
/// 17:00, 21:30 and local midnight, for the next 24 hours. New data arrives
/// through reloads requested by the writers, only on meaningful change
/// (`ReloadPolicy`).
struct BaraProvider: TimelineProvider {
  func placeholder(in context: Context) -> BaraEntry {
    .sample(.midday)
  }

  func getSnapshot(in context: Context, completion: @escaping (BaraEntry) -> Void) {
    if context.isPreview {
      completion(.sample(.midday))
      return
    }
    let store = SnapshotStore.appGroup()
    completion(.make(snapshot: store.snapshot(), week: store.week(), at: .now, calendar: .autoupdatingCurrent))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<BaraEntry>) -> Void) {
    let store = SnapshotStore.appGroup()
    let snapshot = store.snapshot()
    let week = store.week()
    let calendar = Calendar.autoupdatingCurrent
    let entries = EntrySchedule.dates(from: .now, calendar: calendar).map {
      BaraEntry.make(snapshot: snapshot, week: week, at: $0, calendar: calendar)
    }
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}
