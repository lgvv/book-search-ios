// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "DependencyResolver",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "DependencyResolver", targets: ["DependencyResolver"]),
    ],
    dependencies: [
        .package(path: "../SharedFoundation"),
    ],
    targets: [
        .target(
            name: "DependencyResolver",
            dependencies: [
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "DependencyResolverTests",
            dependencies: ["DependencyResolver"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
