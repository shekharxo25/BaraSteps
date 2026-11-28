import CoreMotion
import Foundation
import HealthKit

/// Errors surfaced to Dart as PlatformException codes (see BaraHealthErrorCodes).
enum BaraHealthErrorCode {
  static let healthLocked = "healthLocked"
  static let unavailable = "unavailable"
  static let notAuthorized = "notAuthorized"
  static let badDay = "badDay"
}

/// Read-only HealthKit queries (steps and walking/running distance) with the
/// CMPedometer cross-check. Pure Swift; no Flutter types besides the Pigeon
/// data classes, so the background handler can use it without an engine.
final class HealthKitReader {
  static let shared = HealthKitReader()

  let store = HKHealthStore()
  let pedometer = CMPedometer()
  let stepType = HKQuantityType(.stepCount)
  let distanceType = HKQuantityType(.distanceWalkingRunning)

  var readTypes: Set<HKObjectType> { [stepType, distanceType] }

  var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

  /// Shows the HealthKit sheet (read only; nothing to share).
  func requestAuthorization(completion: @escaping (Error?) -> Void) {
    store.requestAuthorization(toShare: [], read: readTypes) { _, error in completion(error) }
  }

  /// Triggers the Motion & Fitness prompt once, so the pedometer fallback works.
  func requestMotionAccess(completion: @escaping () -> Void) {
    guard CMPedometer.isStepCountingAvailable(),
      CMPedometer.authorizationStatus() == .notDetermined
    else { return completion() }
    let now = Date()
    pedometer.queryPedometerData(from: now.addingTimeInterval(-60), to: now) { _, _ in completion() }
  }

  // MARK: Totals

  /// Today's totals. When HealthKit reports zero but CMPedometer has steps,
  /// read access was probably denied (iOS never says), so the pedometer values
  /// are returned with `suspectedDenied`.
  func todayTotals(completion: @escaping (Result<DayTotals, Error>) -> Void) {
    let start = BaraDay.calendar.startOfDay(for: Date())
    let day = BaraDay.format(start)
    sums(from: start, to: Date()) { result in
      switch result {
      case .failure(let error):
        completion(.failure(error))
      case .success(let (steps, meters)):
        if steps > 0 {
          completion(.success(self.totals(day: day, steps: steps, meters: meters, source: .healthStore)))
          return
        }
        self.pedometerToday(from: start) { pedo in
          if let pedo, pedo.steps > 0 {
            completion(
              .success(
                self.totals(
                  day: day, steps: pedo.steps, meters: pedo.meters, source: .pedometer,
                  suspectedDenied: true)))
          } else {
            completion(.success(self.totals(day: day, steps: 0, meters: 0, source: .healthStore)))
          }
        }
      }
    }
  }

  /// One entry per day in the inclusive range, oldest first.
  func dailyTotals(from fromDay: String, to toDay: String, completion: @escaping (Result<[DayTotals], Error>) -> Void) {
    guard let start = BaraDay.start(of: fromDay), let lastStart = BaraDay.start(of: toDay) else {
      return completion(.failure(BaraHealthPigeonError(code: BaraHealthErrorCode.badDay, message: "Bad day", details: nil)))
    }
    let end = BaraDay.end(of: lastStart)
    let group = DispatchGroup()
    var steps: [String: Int] = [:]
    var meters: [String: Double] = [:]
    var failure: Error?
    let lock = NSLock()

    for (type, unit) in [(stepType, HKUnit.count()), (distanceType, HKUnit.meter())] {
      group.enter()
      collection(type: type, from: start, to: end, interval: DateComponents(day: 1)) { result in
        lock.lock()
        defer { lock.unlock(); group.leave() }
        switch result {
        case .failure(let error): failure = error
        case .success(let stats):
          stats.enumerateStatistics(from: start, to: end) { s, _ in
            let value = s.sumQuantity()?.doubleValue(for: unit) ?? 0
            let key = BaraDay.format(s.startDate)
            if type == self.stepType { steps[key] = Int(value) } else { meters[key] = value }
          }
        }
      }
    }
    group.notify(queue: .global()) {
      if let failure { return completion(.failure(failure)) }
      var out: [DayTotals] = []
      var cursor: String? = fromDay
      while let day = cursor, day <= toDay {
        out.append(self.totals(day: day, steps: steps[day] ?? 0, meters: meters[day] ?? 0, source: .healthStore))
        cursor = BaraDay.add(day, days: 1)
      }
      completion(.success(out))
    }
  }

  /// Hourly steps for `day`; 23 or 25 buckets on DST days.
  func hourlySteps(day: String, completion: @escaping (Result<[HourBucket], Error>) -> Void) {
    guard let start = BaraDay.start(of: day) else {
      return completion(.failure(BaraHealthPigeonError(code: BaraHealthErrorCode.badDay, message: "Bad day", details: nil)))
    }
    let end = BaraDay.end(of: start)
    collection(type: stepType, from: start, to: end, interval: DateComponents(hour: 1)) { result in
      completion(
        result.map { stats in
          var buckets: [HourBucket] = []
          stats.enumerateStatistics(from: start, to: end) { s, _ in
            buckets.append(
              HourBucket(
                startEpochMs: Int64(s.startDate.timeIntervalSince1970 * 1000),
                steps: Int64(s.sumQuantity()?.doubleValue(for: .count()) ?? 0)))
          }
          return buckets
        })
    }
  }

  // MARK: Queries

  /// Steps and metres between two instants (`HKStatisticsQuery`, `.cumulativeSum`,
  /// which deduplicates iPhone and Watch).
  func sums(from start: Date, to end: Date, completion: @escaping (Result<(Int, Double), Error>) -> Void) {
    let group = DispatchGroup()
    var steps = 0.0
    var meters = 0.0
    var failure: Error?
    let lock = NSLock()
    for (type, unit) in [(stepType, HKUnit.count()), (distanceType, HKUnit.meter())] {
      group.enter()
      let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
      let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) {
        _, stats, error in
        lock.lock()
        defer { lock.unlock(); group.leave() }
        if let error, !Self.isNoData(error) {
          failure = Self.mapped(error)
          return
        }
        let value = stats?.sumQuantity()?.doubleValue(for: unit) ?? 0
        if type == self.stepType { steps = value } else { meters = value }
      }
      store.execute(query)
    }
    group.notify(queue: .global()) {
      if let failure { completion(.failure(failure)) } else { completion(.success((Int(steps), meters))) }
    }
  }

  private func collection(
    type: HKQuantityType, from start: Date, to end: Date, interval: DateComponents,
    completion: @escaping (Result<HKStatisticsCollection, Error>) -> Void
  ) {
    let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
    let query = HKStatisticsCollectionQuery(
      quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum,
      anchorDate: start, intervalComponents: interval)
    query.initialResultsHandler = { _, collection, error in
      if let collection { return completion(.success(collection)) }
      completion(.failure(error.map(Self.mapped) ?? BaraHealthPigeonError(code: BaraHealthErrorCode.unavailable, message: "No statistics", details: nil)))
    }
    store.execute(query)
  }

  private func pedometerToday(from start: Date, completion: @escaping ((steps: Int, meters: Double)?) -> Void) {
    guard CMPedometer.isStepCountingAvailable(), CMPedometer.authorizationStatus() == .authorized else {
      return completion(nil)
    }
    pedometer.queryPedometerData(from: start, to: Date()) { data, _ in
      guard let data else { return completion(nil) }
      completion((data.numberOfSteps.intValue, data.distance?.doubleValue ?? 0))
    }
  }

  func totals(day: String, steps: Int, meters: Double, source: TotalsSource, suspectedDenied: Bool = false)
    -> DayTotals
  {
    DayTotals(
      day: day, timeZone: TimeZone.current.identifier, steps: Int64(steps), distanceMeters: meters,
      distanceEstimated: false, source: source, suspectedDenied: suspectedDenied)
  }

  // MARK: Errors

  static func isNoData(_ error: Error) -> Bool {
    (error as? HKError)?.code == .errorNoData
  }

  static func isLocked(_ error: Error) -> Bool {
    if let pigeon = error as? BaraHealthPigeonError { return pigeon.code == BaraHealthErrorCode.healthLocked }
    return (error as? HKError)?.code == .errorDatabaseInaccessible
  }

  /// Maps HealthKit errors onto the shared PlatformException codes.
  static func mapped(_ error: Error) -> Error {
    guard let hk = error as? HKError else { return error }
    switch hk.code {
    case .errorDatabaseInaccessible:
      return BaraHealthPigeonError(code: BaraHealthErrorCode.healthLocked, message: "Health data is locked", details: nil)
    case .errorHealthDataUnavailable, .errorHealthDataRestricted:
      return BaraHealthPigeonError(code: BaraHealthErrorCode.unavailable, message: hk.localizedDescription, details: nil)
    case .errorAuthorizationDenied, .errorAuthorizationNotDetermined:
      return BaraHealthPigeonError(code: BaraHealthErrorCode.notAuthorized, message: hk.localizedDescription, details: nil)
    default:
      return error
    }
  }
}
