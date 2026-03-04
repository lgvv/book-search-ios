// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "Persistence",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "PersistenceInterface", targets: ["PersistenceInterface"]),
        .library(name: "Persistence", targets: ["Persistence"])
    ],
    dependencies: [
        .package(path: "../Diagnostics"),
        .package(path: "../SharedFoundation"),
        .package(path: "../TestSupport"),
    ],
    targets: [
        .target(
            name: "PersistenceInterface",
            swiftSettings: swiftSettings
        ),
        .target(
            name: "Persistence",
            dependencies: [
                "PersistenceInterface",
                .product(name: "DiagnosticsInterface", package: "Diagnostics"),
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "PersistenceTests",
            dependencies: [
                "Persistence",
                "PersistenceInterface",
                .product(name: "DiagnosticsInterface", package: "Diagnostics"),
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
