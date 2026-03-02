// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "SharedFoundation",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "SharedFoundation", targets: ["SharedFoundation"])
    ],
    dependencies: [
        .package(path: "../TestSupport")
    ],
    targets: [
        .target(
            name: "SharedFoundation",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "SharedFoundationTests",
            dependencies: [
                "SharedFoundation",
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
