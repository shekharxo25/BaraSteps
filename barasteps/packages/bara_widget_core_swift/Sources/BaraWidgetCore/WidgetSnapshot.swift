import Foundation

/// The widget snapshot, schema `v: 1`, exactly as bara_domain's
/// `WidgetSnapshot` reads and writes it. Stored as a JSON string under
/// `bara.widgetSnapshot` in the App Group named by Info.plist `BaraAppGroup`.
///
/// Keys: `v, day, zone, steps, distance, goal, qualifyAt, streakBeforeToday,
/// journeyStepsBeforeToday, journeyLength, nextStopAt, nextStopName, baraPose,
/// updatedAt, streakOn`. `streakOn` is optional when reading (absent = `true`,
/// snapshots written before the holdout existed) and always written.
public struct WidgetSnapshot: Equatable, Sendable, Codable {
  public static let schemaVersion = 1

  public var day: CalendarDay
  /// IANA zone that produced `day`.
  public var zone: String
  public var steps: Int
  /// Metres.
  public var distance: Double
  public var goal: Int
  /// `ceil(goal / 2)`; always derived from `goal`.
  public var qualifyAt: Int { Rules.qualifyAt(goal: goal) }
  public var streakBeforeToday: Int
  public var journeyStepsBeforeToday: Int
  /// 0 = no active journey.
  public var journeyLength: Int
  public var nextStopAt: Int?
  public var nextStopName: String?
  /// Raw pose key as written (`resting`, `walking`, `goalReached`, ...).
  /// Use `BaraPose(snapshotKey:)` to normalise it.
  public var baraPose: String
  /// UTC, whole seconds.
  public var updatedAt: Date
  /// `false` for users held back from the streak (the holdout's control arm):
  /// the widgets then show no streak at all.
  public var streakOn: Bool

  public init(
    day: CalendarDay, zone: String, steps: Int, distance: Double, goal: Int,
    streakBeforeToday: Int, journeyStepsBeforeToday: Int, journeyLength: Int,
    nextStopAt: Int?, nextStopName: String?, baraPose: String, updatedAt: Date,
    streakOn: Bool = true
  ) {
    self.day = day
    self.zone = zone
    self.steps = steps
    self.distance = distance
    self.goal = goal
    self.streakBeforeToday = streakBeforeToday
    self.journeyStepsBeforeToday = journeyStepsBeforeToday
    self.journeyLength = journeyLength
    self.nextStopAt = nextStopAt
    self.nextStopName = nextStopName
    self.baraPose = baraPose
    self.updatedAt = Date(timeIntervalSince1970: updatedAt.timeIntervalSince1970.rounded(.down))
    self.streakOn = streakOn
  }

  /// Decodes snapshot JSON. Throws `SnapshotError` with the bara_domain codes.
  public static func decode(_ data: Data) throws(SnapshotError) -> WidgetSnapshot {
    do {
      return try JSONDecoder().decode(WidgetSnapshot.self, from: data)
    } catch let error as SnapshotError {
      throw error
    } catch {
      throw .invalidJSON
    }
  }

  /// Decodes from the stored JSON string.
  public static func decode(_ string: String) throws(SnapshotError) -> WidgetSnapshot {
    try decode(Data(string.utf8))
  }

  /// Canonical JSON (sorted keys), the same document bara_domain writes.
  public func encoded() throws -> Data {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    return try encoder.encode(self)
  }

  // MARK: Codable

  struct Key: CodingKey {
    var stringValue: String
    var intValue: Int? { nil }
    init(_ s: String) { stringValue = s }
    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { nil }
  }

  public init(from decoder: any Decoder) throws {
    let c: KeyedDecodingContainer<Key>
    do {
      c = try decoder.container(keyedBy: Key.self)
    } catch {
      throw SnapshotError.invalidJSON
    }
    // Same check order as bara_domain's fromJson: version, goal, qualifyAt,
    // then every field in constructor order.
    guard (try? c.decode(Int.self, forKey: Key("v"))) == WidgetSnapshot.schemaVersion else {
      throw SnapshotError.unsupportedVersion
    }
    func field<T: Decodable>(_ key: String, _: T.Type = T.self) throws -> T {
      do { return try c.decode(T.self, forKey: Key(key)) } catch { throw SnapshotError.invalidField(key) }
    }
    func optional<T: Decodable>(_ key: String, _: T.Type = T.self) throws -> T? {
      do { return try c.decodeIfPresent(T.self, forKey: Key(key)) } catch {
        throw SnapshotError.invalidField(key)
      }
    }

    let goal: Int = try field("goal")
    if goal < 1 { throw SnapshotError.invalidField("goal") }
    let qualifyAt: Int = try field("qualifyAt")
    if qualifyAt != Rules.qualifyAt(goal: goal) { throw SnapshotError.invalidField("qualifyAt") }

    guard let day = CalendarDay(iso: try field("day", String.self)) else {
      throw SnapshotError.invalidField("day")
    }
    let zone: String = try field("zone")
    let steps: Int = try field("steps")
    let distance: Double = try field("distance")
    let streak: Int = try field("streakBeforeToday")
    let journey: Int = try field("journeyStepsBeforeToday")
    let journeyLength: Int = try field("journeyLength")
    let nextStopAt: Int? = try optional("nextStopAt")
    let nextStopName: String? = try optional("nextStopName")
    let pose: String = try field("baraPose")
    guard let updatedAt = UTCTimestamp.parse(try field("updatedAt", String.self)) else {
      throw SnapshotError.invalidField("updatedAt")
    }
    // Absent reads as true; present must be a bool (null included).
    let streakOn: Bool = try c.contains(Key("streakOn")) ? field("streakOn") : true
    self.init(
      day: day, zone: zone, steps: steps, distance: distance, goal: goal,
      streakBeforeToday: streak, journeyStepsBeforeToday: journey, journeyLength: journeyLength,
      nextStopAt: nextStopAt, nextStopName: nextStopName, baraPose: pose, updatedAt: updatedAt,
      streakOn: streakOn)
  }

  public func encode(to encoder: any Encoder) throws {
    var c = encoder.container(keyedBy: Key.self)
    try c.encode(WidgetSnapshot.schemaVersion, forKey: Key("v"))
    try c.encode(day.iso, forKey: Key("day"))
    try c.encode(zone, forKey: Key("zone"))
    try c.encode(steps, forKey: Key("steps"))
    try c.encode(distance, forKey: Key("distance"))
    try c.encode(goal, forKey: Key("goal"))
    try c.encode(qualifyAt, forKey: Key("qualifyAt"))
    try c.encode(streakBeforeToday, forKey: Key("streakBeforeToday"))
    try c.encode(journeyStepsBeforeToday, forKey: Key("journeyStepsBeforeToday"))
    try c.encode(journeyLength, forKey: Key("journeyLength"))
    // Explicit nulls, as bara_domain writes them.
    if let nextStopAt { try c.encode(nextStopAt, forKey: Key("nextStopAt")) } else {
      try c.encodeNil(forKey: Key("nextStopAt"))
    }
    if let nextStopName { try c.encode(nextStopName, forKey: Key("nextStopName")) } else {
      try c.encodeNil(forKey: Key("nextStopName"))
    }
    try c.encode(baraPose, forKey: Key("baraPose"))
    try c.encode(UTCTimestamp.format(updatedAt), forKey: Key("updatedAt"))
    try c.encode(streakOn, forKey: Key("streakOn"))
  }
}
