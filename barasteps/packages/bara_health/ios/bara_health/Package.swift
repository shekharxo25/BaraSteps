// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "bara_health",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .library(name: "bara-health", targets: ["bara_health"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "bara_health",
            dependencies: [],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ],
            linkerSettings: [
                .linkedFramework("HealthKit"),
                .linkedFramework("CoreMotion"),
                .linkedFramework("WidgetKit"),
            ]
        )
    ]
)
