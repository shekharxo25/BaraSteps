import Foundation
import XCTest

/// Loads the shared `test_vectors/*.json` (repo root). Override the folder
/// with `BARA_TEST_VECTORS` when the package is checked out elsewhere.
enum Vectors {
  /// Suites this port runs; the others are app/database rules the widgets
  /// don't compute (streak history, local days, rewards, records, streak
  /// check-ins, the notification budget and log, the holdout experiment, its metrics, retention).
  static let portedSuites: Set<String> = ["widget_snapshot", "journey"]
  static let notApplicableSuites: Set<String> = [
    "streak", "local_day", "provisional", "rewards", "records",
    "streak_risk", "streak_nudges", "notification_budget", "experiment", "retention",
    "experiment_metrics", "notification_log",
  ]

  static var directory: URL {
    if let env = ProcessInfo.processInfo.environment["BARA_TEST_VECTORS"], !env.isEmpty {
      return URL(fileURLWithPath: env, isDirectory: true)
    }
    // Tests/BaraWidgetCoreTests/Vectors.swift -> packages/bara_widget_core_swift -> repo root
    return URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .appendingPathComponent("test_vectors", isDirectory: true)
  }

  struct File {
    let name: String
    let suite: String
    let cases: [[String: Any]]
  }

  static func all() throws -> [File] {
    let urls = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
      .filter { $0.pathExtension == "json" }
      .sorted { $0.lastPathComponent < $1.lastPathComponent }
    return try urls.map { url in
      let json = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any]
      let suite = try XCTUnwrap(json?["suite"] as? String, "\(url.lastPathComponent) has no suite")
      let cases = try XCTUnwrap(json?["cases"] as? [[String: Any]], "\(url.lastPathComponent) has no cases")
      return File(name: url.lastPathComponent, suite: suite, cases: cases)
    }
  }

  static func files(suite: String) throws -> [File] {
    try all().filter { $0.suite == suite }
  }
}

/// JSON values compared by meaning (numbers by value, so 2900.0 == 2900).
func jsonEqual(_ a: Any?, _ b: Any?) -> Bool {
  switch (a, b) {
  case (nil, nil): return true
  case (is NSNull, is NSNull): return true
  case (let x as String, let y as String): return x == y
  case (let x as Bool, let y as Bool) where !(a is NSNumber) || !(b is NSNumber): return x == y
  case (let x as NSNumber, let y as NSNumber): return x.doubleValue == y.doubleValue
  case (let x as [String: Any], let y as [String: Any]):
    guard Set(x.keys) == Set(y.keys) else { return false }
    return x.keys.allSatisfy { jsonEqual(x[$0], y[$0]) }
  case (let x as [Any], let y as [Any]):
    return x.count == y.count && zip(x, y).allSatisfy { jsonEqual($0, $1) }
  default: return false
  }
}
