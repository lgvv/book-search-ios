// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "RemoteConfig",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "RemoteConfigInterface", targets: ["RemoteConfigInterface"]),
        .library(name: "RemoteConfig", targets: ["RemoteConfig"]),
    ],
    dependencies: [
        .package(path: "../Persistence"),
    ],
    targets: [
        .target(
            name: "RemoteConfigInterface",
            swiftSettings: swiftSettings
        ),
        .target(
            name: "RemoteConfig",
            dependencies: [
                "RemoteConfigInterface",
                .product(name: "PersistenceInterface", package: "Persistence")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "RemoteConfigTests",
            dependencies: [
                "RemoteConfig",
                "RemoteConfigInterface"
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
