import Foundation
import HealthKit
import WidgetKit

/// HealthKit background delivery, entirely in Swift (no Flutter engine).
///
/// Call `BaraHealthBackground.register()` from
/// `application(_:didFinishLaunchingWithOptions:)` so the observer query is in
/// place when iOS relaunches the app in the background:
///
/// ```swift
/// import bara_health
/// BaraHealthBackground.register()
/// ```
///
/// Each wake-up reads today's total, merges it into the App Group snapshot,
/// reloads widget timelines only on meaningful change, then calls the
/// observer's completion handler.
public enum BaraHealthBackground {
  private static let enabledKey = "bara.health.backgroundEnabled"
  private static let stepDeltaKey = "bara.health.reloadStepDelta"
  private static let queue = DispatchQueue(label: "com.barasteps.bara_health.background")
  private static var observer: HKObserverQuery?

  /// Set by the plugin while a Flutter engine is alive.
  static var listener: ((BackgroundRefreshEvent) -> Void)?

  private static var settings: UserDefaults { SnapshotStore.defaults ?? .standard }

  /// Registers the step observer. Idempotent; safe to call on every launch.
  public static func register() {
    queue.sync {
      let reader = HealthKitReader.shared
      guard reader.isAvailable, observer == nil else { return }
      let query = HKObserverQuery(sampleType: reader.stepType, predicate: nil) { _, completionHandler, error in
        if error != nil {
          completionHandler()
          return
        }
        refresh { completionHandler() }
      }
      reader.store.execute(query)
      observer = query
    }
    // Background delivery persists, but re-enabling on launch is cheap and
    // repairs it after a restore or reinstall.
    if settings.bool(forKey: enabledKey) {
      enableDelivery { _ in }
    }
  }

  /// `enableBackgroundDelivery(for: stepCount, frequency: .hourly)`.
  static func enableDelivery(stepDelta: Int? = nil, completion: @escaping (Result<Bool, Error>) -> Void) {
    if let stepDelta { settings.set(stepDelta, forKey: stepDeltaKey) }
    let reader = HealthKitReader.shared
    guard reader.isAvailable else { return completion(.success(false)) }
    reader.store.enableBackgroundDelivery(for: reader.stepType, frequency: .hourly) { success, error in
      if success { settings.set(true, forKey: enabledKey) }
      if let error { completion(.failure(error)) } else { completion(.success(success)) }
    }
  }

  static var isDeliveryEnabled: Bool { settings.bool(forKey: enabledKey) }

  /// One background refresh. Always calls `completion`.
  static func refresh(completion: @escaping () -> Void) {
    HealthKitReader.shared.todayTotals { result in
      var event = BackgroundRefreshEvent(
        atEpochMs: Int64(Date().timeIntervalSince1970 * 1000), today: nil,
        snapshotWritten: false, widgetsReloaded: false, healthLocked: false)
      switch result {
      case .failure(let error):
        // Phone locked (data protection): keep the last snapshot untouched.
        event.healthLocked = HealthKitReader.isLocked(error)
      case .success(let today):
        event.today = today
        if let previous = SnapshotStore.read(),
          let next = SnapshotPatch.applyTotals(
            previous, day: today.day, zone: today.timeZone, steps: Int(today.steps),
            distance: today.distanceMeters, now: Date())
        {
          SnapshotStore.write(next)
          event.snapshotWritten = true
          let delta = settings.object(forKey: stepDeltaKey) as? Int ?? SnapshotPatch.defaultStepDelta
          if SnapshotPatch.shouldReload(previous: previous, next: next, stepDelta: delta) {
            WidgetCenter.shared.reloadAllTimelines()
            event.widgetsReloaded = true
          }
        }
      }
      if let listener {
        DispatchQueue.main.async { listener(event) }
      }
      completion()
    }
  }
}
