// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "BookUI",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "BookUI", targets: ["BookUI"])
    ],
    dependencies: [
        .package(path: "../../Domain/DomainBase"),
        .package(path: "../../Shared/ImageLoader"),
        .package(path: "../DesignSystem")
    ],
    targets: [
        .target(
            name: "BookUI",
            dependencies: [
                .product(name: "DomainModels", package: "DomainBase"),
                .product(name: "ImageUI", package: "ImageLoader"),
                .product(name: "DesignSystem", package: "DesignSystem")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "BookUITests",
            dependencies: [
                "BookUI",
                .product(name: "DomainModels", package: "DomainBase")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
