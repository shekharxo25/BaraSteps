import Foundation

/// Deep links, the same on Android: `barasteps://app/<route>` so Flutter's
/// router receives `/<route>`.
enum BaraLinks {
  static let today = link("today")
  static let walk = link("walk")
  static let journey = link("journey")
  static let connectHealth = link("connect-health")

  private static func link(_ route: String) -> URL {
    guard let url = URL(string: "barasteps://app/\(route)") else {
      preconditionFailure("Invalid deep link route: \(route)")
    }
    return url
  }
}
