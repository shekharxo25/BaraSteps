/// Why a snapshot was rejected. `code` matches bara_domain's
/// `FormatException.message` (and `test_vectors/widget_snapshot.json`).
public enum SnapshotError: Error, Equatable, Sendable {
  case unsupportedVersion
  case invalidField(String)
  /// Not a JSON object at all.
  case invalidJSON

  public var code: String {
    switch self {
    case .unsupportedVersion: "unsupported_version"
    case .invalidField(let key): "invalid_field:\(key)"
    case .invalidJSON: "invalid_json"
    }
  }
}
