// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "StorageCatalog",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "StorageCatalog", targets: ["StorageCatalog"])
    ],
    dependencies: [
        .package(path: "../../Shared/Persistence"),
    ],
    targets: [
        .target(
            name: "StorageCatalog",
            dependencies: [
                .product(name: "PersistenceInterface", package: "Persistence")
            ],
            swiftSettings: swiftSettings
        )
    ]
)
