// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "RecentlyViewedDomain",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "RecentlyViewedCore", targets: ["RecentlyViewedCore"]),
        .library(name: "RecentlyViewedData", targets: ["RecentlyViewedData"])
    ],
    dependencies: [
        .package(path: "../../Domain/DomainBase"),
        .package(path: "../../Shared/DependencyResolver"),
        .package(path: "../../Shared/SharedFoundation"),
        .package(path: "../../Shared/Persistence"),
        .package(path: "../../Shared/TestSupport"),
    ],
    targets: [
        .target(
            name: "RecentlyViewedCore",
            dependencies: [
                .product(name: "DomainModels", package: "DomainBase"),
                .product(name: "DependencyResolver", package: "DependencyResolver"),
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: swiftSettings
        ),
        .target(
            name: "RecentlyViewedData",
            dependencies: [
                .product(name: "PersistenceInterface", package: "Persistence"),
                "RecentlyViewedCore",
                .product(name: "DomainModels", package: "DomainBase"),
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "RecentlyViewedDomainTests",
            dependencies: [
                "RecentlyViewedCore",
                "RecentlyViewedData",
                .product(name: "DomainModels", package: "DomainBase"),
                .product(name: "Persistence", package: "Persistence"),
                .product(name: "PersistenceInterface", package: "Persistence"),
                .product(name: "SharedFoundation", package: "SharedFoundation"),
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
