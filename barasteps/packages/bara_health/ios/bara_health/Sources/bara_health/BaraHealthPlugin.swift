import CoreMotion
import Flutter
import HealthKit
import UIKit

/// Pigeon host API for iOS. HealthKit is read-only (`stepCount`,
/// `distanceWalkingRunning`); CMPedometer powers live walks and the
/// zero-steps cross-check.
public class BaraHealthPlugin: NSObject, FlutterPlugin, BaraHealthHostApi {
  private let reader = HealthKitReader.shared
  private let events: BaraHealthEventsApi
  private var walkStart: Date?
  private var lastSample: LiveWalkSample?

  init(events: BaraHealthEventsApi) {
    self.events = events
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let messenger = registrar.messenger()
    let instance = BaraHealthPlugin(events: BaraHealthEventsApi(binaryMessenger: messenger))
    BaraHealthHostApi.setUp(binaryMessenger: messenger, api: instance)
    registrar.publish(instance)
    // Idempotent; the app should also call this from didFinishLaunching.
    BaraHealthBackground.register()
    BaraHealthBackground.listener = { [weak instance] event in
      instance?.events.onBackgroundRefresh(event: event) { _ in }
    }
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    BaraHealthHostApi.setUp(binaryMessenger: registrar.messenger(), api: nil)
    BaraHealthBackground.listener = nil
    reader.pedometer.stopUpdates()
  }

  // MARK: BaraHealthHostApi

  func availability() throws -> AvailabilityResult {
    AvailabilityResult(
      status: reader.isAvailable ? .available : .notSupported,
      backgroundReadSupported: reader.isAvailable,
      pedometerAvailable: CMPedometer.isStepCountingAvailable())
  }

  func requestAuthorization(completion: @escaping (Result<AuthorizationResult, Error>) -> Void) {
    guard reader.isAvailable else { return main(completion, .success(currentAuthorization())) }
    reader.requestAuthorization { error in
      if let error { return self.main(completion, .failure(HealthKitReader.mapped(error))) }
      self.reader.requestMotionAccess {
        // Plan: enable hourly background delivery right after authorization.
        BaraHealthBackground.enableDelivery { _ in
          self.main(completion, .success(self.currentAuthorization()))
        }
      }
    }
  }

  func authorizationStatus(completion: @escaping (Result<AuthorizationResult, Error>) -> Void) {
    main(completion, .success(currentAuthorization()))
  }

  func todayTotals(completion: @escaping (Result<DayTotals, Error>) -> Void) {
    reader.todayTotals { self.main(completion, $0) }
  }

  func dailyTotals(fromDay: String, toDay: String, completion: @escaping (Result<[DayTotals], Error>) -> Void) {
    reader.dailyTotals(from: fromDay, to: toDay) { self.main(completion, $0) }
  }

  func hourlySteps(day: String, completion: @escaping (Result<[HourBucket], Error>) -> Void) {
    reader.hourlySteps(day: day) { self.main(completion, $0) }
  }

  func startLiveWalk(options: LiveWalkOptions, completion: @escaping (Result<Void, Error>) -> Void) {
    guard CMPedometer.isStepCountingAvailable() else {
      return completion(
        .failure(BaraHealthPigeonError(code: BaraHealthErrorCode.unavailable, message: "No pedometer", details: nil)))
    }
    if walkStart != nil { return completion(.success(())) }
    let start = Date()
    walkStart = start
    lastSample = sample(start: start, steps: 0, meters: nil, stride: options.strideMeters)
    reader.pedometer.startUpdates(from: start) { [weak self] data, _ in
      guard let self, let data else { return }
      let s = self.sample(
        start: start, steps: data.numberOfSteps.intValue, meters: data.distance?.doubleValue,
        stride: options.strideMeters)
      DispatchQueue.main.async {
        guard self.walkStart == start else { return }
        self.lastSample = s
        self.events.onLiveWalkUpdate(sample: s) { _ in }
      }
    }
    completion(.success(()))
  }

  func stopLiveWalk(completion: @escaping (Result<LiveWalkSample?, Error>) -> Void) {
    reader.pedometer.stopUpdates()
    var last = lastSample
    if let start = walkStart, var s = last {
      s.elapsedMs = Int64(Date().timeIntervalSince(start) * 1000)
      last = s
    }
    walkStart = nil
    lastSample = nil
    completion(.success(last))
  }

  func enableBackgroundUpdates(config: BackgroundConfig, completion: @escaping (Result<Bool, Error>) -> Void) {
    BaraHealthBackground.enableDelivery(stepDelta: Int(config.reloadStepDelta)) { result in
      self.main(completion, result.mapError(HealthKitReader.mapped))
    }
  }

  func openInstallOrUpdate() throws -> Bool { false }

  func openHealthSettings() throws -> Bool {
    guard let url = URL(string: "x-apple-health://"), UIApplication.shared.canOpenURL(url) else { return false }
    UIApplication.shared.open(url)
    return true
  }

  // MARK: Helpers

  /// HealthKit never reveals whether read access was denied, so steps and
  /// distance are `unknown`; use `DayTotals.suspectedDenied` instead.
  private func currentAuthorization() -> AuthorizationResult {
    let motion: PermissionState
    switch CMPedometer.authorizationStatus() {
    case .authorized: motion = .granted
    case .denied, .restricted: motion = .denied
    default: motion = .unknown
    }
    return AuthorizationResult(
      steps: reader.isAvailable ? .unknown : .denied,
      distance: reader.isAvailable ? .unknown : .denied,
      backgroundRead: BaraHealthBackground.isDeliveryEnabled ? .granted : .denied,
      activityRecognition: motion)
  }

  private func sample(start: Date, steps: Int, meters: Double?, stride: Double) -> LiveWalkSample {
    LiveWalkSample(
      startedAtEpochMs: Int64(start.timeIntervalSince1970 * 1000),
      elapsedMs: Int64(Date().timeIntervalSince(start) * 1000),
      steps: Int64(steps),
      distanceMeters: meters ?? Double(steps) * stride,
      distanceEstimated: meters == nil)
  }

  /// Pigeon replies go back on the main thread.
  private func main<T>(_ completion: @escaping (Result<T, Error>) -> Void, _ result: Result<T, Error>) {
    if Thread.isMainThread { completion(result) } else { DispatchQueue.main.async { completion(result) } }
  }
}
