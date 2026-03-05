// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "ImageLoader",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "ImageLoader", targets: ["ImageLoader"]),
        .library(name: "ImageUI", targets: ["ImageUI"]),
        .library(name: "ImageLoaderContainer", targets: ["ImageLoaderContainer"]),
    ],
    dependencies: [
        .package(path: "../Diagnostics"),
        .package(path: "../Persistence"),
        .package(path: "../SharedFoundation"),
        .package(path: "../TestSupport"),
    ],
    targets: [
        .target(
            name: "ImageLoader",
            dependencies: [
                .product(name: "DiagnosticsInterface", package: "Diagnostics"),
                .product(name: "PersistenceInterface", package: "Persistence"),
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: swiftSettings
        ),
        .target(
            name: "ImageUI",
            dependencies: ["ImageLoader"],
            swiftSettings: swiftSettings
        ),
        .target(
            name: "ImageLoaderContainer",
            dependencies: [
                "ImageLoader",
                .product(name: "PersistenceInterface", package: "Persistence")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "ImageLoaderTests",
            dependencies: [
                "ImageLoader",
                .product(name: "DiagnosticsInterface", package: "Diagnostics"),
                .product(name: "PersistenceInterface", package: "Persistence"),
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
