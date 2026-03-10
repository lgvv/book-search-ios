// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "BookDetailFeature",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "BookDetailFeatureInterface", targets: ["BookDetailFeatureInterface"]),
        .library(name: "BookDetailFeature", targets: ["BookDetailFeature"])
    ],
    dependencies: [
        .package(path: "../../Domain/DomainBase"),
        .package(path: "../../Shared/DependencyResolver"),
        .package(path: "../../Shared/SharedFoundation"),
        .package(path: "../../Shared/ImageLoader"),
        .package(path: "../../Core/FeatureSupport"),
        .package(path: "../../UI/DesignSystem"),
        .package(path: "../../Domain/FavoriteDomain"),
        .package(path: "../../Domain/MemoDomain"),
        .package(path: "../../Domain/RecentlyViewedDomain"),
        .package(path: "../../Shared/TestSupport"),
    ],
    targets: [
        .target(
            name: "BookDetailFeatureInterface",
            dependencies: [
                .product(name: "DomainModels", package: "DomainBase")
            ],
            swiftSettings: swiftSettings
        ),
        .target(
            name: "BookDetailFeature",
            dependencies: [
                "BookDetailFeatureInterface",
                .product(name: "DomainModels", package: "DomainBase"),
                .product(name: "DependencyResolver", package: "DependencyResolver"),
                .product(name: "SharedFoundation", package: "SharedFoundation"),
                .product(name: "FeatureSupport", package: "FeatureSupport"),
                .product(name: "ImageUI", package: "ImageLoader"),
                .product(name: "DesignSystem", package: "DesignSystem"),
                .product(name: "FavoriteCore", package: "FavoriteDomain"),
                .product(name: "MemoCore", package: "MemoDomain"),
                .product(name: "RecentlyViewedCore", package: "RecentlyViewedDomain")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "BookDetailFeatureTests",
            dependencies: [
                "BookDetailFeature",
                "BookDetailFeatureInterface",
                .product(name: "DomainModels", package: "DomainBase"),
                .product(name: "FavoriteCore", package: "FavoriteDomain"),
                .product(name: "MemoCore", package: "MemoDomain"),
                .product(name: "RecentlyViewedCore", package: "RecentlyViewedDomain"),
                .product(name: "SharedFoundation", package: "SharedFoundation"),
                .product(name: "DependencyResolver", package: "DependencyResolver"),
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
