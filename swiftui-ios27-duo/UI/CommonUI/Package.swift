// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "CommonUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "CommonUI", targets: ["CommonUI"])
    ],
    dependencies: [
        .package(path: "../DesignSystem")
    ],
    targets: [
        .target(
            name: "CommonUI",
            dependencies: [
                .product(name: "DesignSystem", package: "DesignSystem")
            ],
            swiftSettings: swiftSettings
        )
    ]
)
