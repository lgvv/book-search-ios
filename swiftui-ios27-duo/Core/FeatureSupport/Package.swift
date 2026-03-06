// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "FeatureSupport",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "FeatureSupport", targets: ["FeatureSupport"])
    ],
    dependencies: [
        .package(path: "../../Shared/TestSupport")
    ],
    targets: [
        .target(
            name: "FeatureSupport",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "FeatureSupportTests",
            dependencies: [
                "FeatureSupport",
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
