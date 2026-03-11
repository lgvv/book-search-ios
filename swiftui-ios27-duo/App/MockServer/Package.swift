// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "MockServer",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "MockServer", targets: ["MockServer"])
    ],
    dependencies: [
        .package(path: "../../Shared/Diagnostics"),
        .package(path: "../../Shared/Persistence"),
        .package(path: "../../Shared/SharedFoundation"),
        .package(path: "../../Shared/TestSupport"),
    ],
    targets: [
        .target(
            name: "MockServer",
            dependencies: [
                .product(name: "DiagnosticsInterface", package: "Diagnostics"),
                .product(name: "PersistenceInterface", package: "Persistence"),
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "MockServerTests",
            dependencies: [
                "MockServer",
                .product(name: "DiagnosticsInterface", package: "Diagnostics"),
                .product(name: "Persistence", package: "Persistence"),
                .product(name: "PersistenceInterface", package: "Persistence"),
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
