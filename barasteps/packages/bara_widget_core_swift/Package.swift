// swift-tools-version:6.0
// BaraWidgetCore: the widgets' tiny copy of the BaraSteps rules (Foundation
// only). Linked by the iOS BaraWidgets extension and the Runner app; tested on
// any platform with `swift test` against the shared ../../test_vectors.
import PackageDescription

let package = Package(
  name: "BaraWidgetCore",
  platforms: [.iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "BaraWidgetCore", targets: ["BaraWidgetCore"])
  ],
  targets: [
    .target(name: "BaraWidgetCore"),
    .testTarget(name: "BaraWidgetCoreTests", dependencies: ["BaraWidgetCore"]),
  ]
)
