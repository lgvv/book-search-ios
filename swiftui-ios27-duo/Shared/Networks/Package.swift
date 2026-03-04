// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "Networks",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "NetworksInterface", targets: ["NetworksInterface"]),
        .library(name: "Networks", targets: ["Networks"])
    ],
    dependencies: [
        .package(path: "../Diagnostics"),
        .package(path: "../TestSupport"),
    ],
    targets: [
        .target(
            name: "NetworksInterface",
            swiftSettings: swiftSettings
        ),
        .target(
            name: "Networks",
            dependencies: [
                "NetworksInterface",
                .product(name: "DiagnosticsInterface", package: "Diagnostics")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "NetworksTests",
            dependencies: [
                "Networks",
                "NetworksInterface",
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        )
    ]
)
