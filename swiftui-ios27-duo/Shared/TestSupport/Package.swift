// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "TestSupport",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "TestSupport", targets: ["TestSupport"])
    ],
    targets: [
        .target(
            name: "TestSupport",
            swiftSettings: swiftSettings
        )
    ]
)
