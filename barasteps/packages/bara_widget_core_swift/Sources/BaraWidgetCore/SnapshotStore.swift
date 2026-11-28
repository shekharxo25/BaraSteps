import Foundation

/// Where the widgets read the snapshot: `UserDefaults(suiteName:)` of the App
/// Group named by Info.plist `BaraAppGroup` (set per flavor through the
/// `BARA_APP_GROUP` build setting), key `bara.widgetSnapshot`, a JSON string.
/// Written by the app (`home_widget`) and bara_health's background handler.
/// The widget never queries HealthKit: health data is locked with the phone.
public struct SnapshotStore {
  public static let snapshotKey = "bara.widgetSnapshot"
  public static let appGroupInfoKey = "BaraAppGroup"

  let defaults: UserDefaults?

  public init(defaults: UserDefaults?) {
    self.defaults = defaults
  }

  /// The App Group store named by the running bundle's Info.plist.
  public static func appGroup(bundle: Bundle = .main) -> SnapshotStore {
    let group = bundle.object(forInfoDictionaryKey: appGroupInfoKey) as? String
    return SnapshotStore(defaults: group.flatMap { UserDefaults(suiteName: $0) })
  }

  /// The snapshot, or nil when none was written or it can't be read (another
  /// schema version, bad JSON). A nil means "not connected" in the widgets.
  public func snapshot() -> WidgetSnapshot? {
    guard let data = data(forKey: Self.snapshotKey) else { return nil }
    return try? WidgetSnapshot.decode(data)
  }

  public func week() -> WidgetWeek? {
    data(forKey: WidgetWeek.storeKey).flatMap(WidgetWeek.decode)
  }

  private func data(forKey key: String) -> Data? {
    guard let defaults else { return nil }
    if let s = defaults.string(forKey: key) { return Data(s.utf8) }
    return defaults.data(forKey: key)
  }
}
