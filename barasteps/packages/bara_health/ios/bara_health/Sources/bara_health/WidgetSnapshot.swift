import Foundation

/// Native writer's update of the widget snapshot JSON. The format is owned by
/// bara_domain (`WidgetSnapshot`, `v: 1`); this only patches the keys a
/// background writer knows and keeps every other key as the app wrote it.
/// Mirrors `SnapshotPatch` in lib/src/widget_snapshot.dart.
enum SnapshotPatch {
  static let schemaVersion = 1
  static let defaultStepDelta = 50
  static let poseResting = "resting"
  static let poseGoalReached = "goalReached"

  private static let requiredInts = [
    "steps", "goal", "qualifyAt", "streakBeforeToday", "journeyStepsBeforeToday", "journeyLength",
  ]

  /// Returns the patched snapshot, or nil when `json` isn't a v1 snapshot we can patch.
  static func applyTotals(
    _ json: [String: Any], day: String, zone: String, steps: Int, distance: Double, now: Date
  ) -> [String: Any]? {
    guard int(json["v"]) == schemaVersion, let oldDay = json["day"] as? String else { return nil }
    guard requiredInts.allSatisfy({ int(json[$0]) != nil }),
      let oldSteps = int(json["steps"]), let goal = int(json["goal"]),
      let qualifyAt = int(json["qualifyAt"]), let streak = int(json["streakBeforeToday"]),
      let journey = int(json["journeyStepsBeforeToday"]), let journeyLength = int(json["journeyLength"])
    else { return nil }

    var next = json
    next["zone"] = zone
    next["steps"] = steps
    next["distance"] = distance
    next["updatedAt"] = formatUpdatedAt(now)

    if day == oldDay {
      if steps >= goal { next["baraPose"] = poseGoalReached }
      return next
    }
    let fromYesterday = BaraDay.add(day, days: -1) == oldDay
    next["day"] = day
    if fromYesterday {
      // A non-qualifying day may be bridged by a cozy day; only the app knows,
      // so the streak is left alone until the app rewrites it.
      if oldSteps >= qualifyAt { next["streakBeforeToday"] = streak + 1 }
      if journeyLength > 0 { next["journeyStepsBeforeToday"] = journey + oldSteps }
    }
    next["baraPose"] = steps >= goal ? poseGoalReached : poseResting
    return next
  }

  static func shouldReload(previous: [String: Any]?, next: [String: Any], stepDelta: Int = defaultStepDelta) -> Bool {
    guard let previous else { return true }
    if previous["day"] as? String != next["day"] as? String { return true }
    let before = int(previous["steps"]) ?? 0
    let after = int(next["steps"]) ?? 0
    if abs(after - before) >= stepDelta { return true }
    func crossed(_ threshold: Int) -> Bool { (before < threshold) != (after < threshold) }
    if crossed(int(next["qualifyAt"]) ?? 0) || crossed(int(next["goal"]) ?? 0) { return true }
    if let stop = int(next["nextStopAt"]) {
      let was = (int(previous["journeyStepsBeforeToday"]) ?? 0) + before
      let now = (int(next["journeyStepsBeforeToday"]) ?? 0) + after
      if (was < stop) != (now < stop) { return true }
    }
    return previous["baraPose"] as? String != next["baraPose"] as? String
  }

  /// `yyyy-MM-ddTHH:mm:ssZ`, UTC, whole seconds.
  static func formatUpdatedAt(_ date: Date) -> String {
    let f = ISO8601DateFormatter()
    f.formatOptions = [.withInternetDateTime]
    f.timeZone = TimeZone(identifier: "UTC")
    return f.string(from: date)
  }

  /// Integer JSON values only (JSONSerialization gives NSNumber; reject
  /// booleans and fractional numbers).
  private static func int(_ value: Any?) -> Int? {
    guard let n = value as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID() else { return nil }
    // "2.0" in JSON decodes as a double; Dart rejects that as an int, so do we.
    let type = String(cString: n.objCType)
    return type == "d" || type == "f" ? nil : n.intValue
  }
}

/// Where the snapshot lives: the App Group named by Info.plist `BaraAppGroup`.
enum SnapshotStore {
  static let key = "bara.widgetSnapshot"
  static let appGroupInfoKey = "BaraAppGroup"

  static var appGroup: String? {
    Bundle.main.object(forInfoDictionaryKey: appGroupInfoKey) as? String
  }

  static var defaults: UserDefaults? {
    appGroup.flatMap { UserDefaults(suiteName: $0) }
  }

  static func read() -> [String: Any]? {
    guard let string = defaults?.string(forKey: key), let data = string.data(using: .utf8) else { return nil }
    return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
  }

  static func write(_ json: [String: Any]) {
    guard let data = try? JSONSerialization.data(withJSONObject: json, options: [.sortedKeys]) else { return }
    defaults?.set(String(decoding: data, as: UTF8.self), forKey: key)
  }
}
