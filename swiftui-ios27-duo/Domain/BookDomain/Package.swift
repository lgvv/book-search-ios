// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "BookDomain",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "BookCore", targets: ["BookCore"]),
        .library(name: "BookData", targets: ["BookData"])
    ],
    dependencies: [
        .package(path: "../../Domain/DomainBase"),
        .package(path: "../../Shared/DependencyResolver"),
        .package(path: "../../Shared/Networks"),
        .package(path: "../../Shared/TestSupport")
    ],
    targets: [
        .target(
            name: "BookCore",
            dependencies: [
                .product(name: "DomainModels", package: "DomainBase"),
                .product(name: "DependencyResolver", package: "DependencyResolver")
            ],
            swiftSettings: swiftSettings
        ),
        .target(
            name: "BookData",
            dependencies: [
                "BookCore",
                .product(name: "DomainModels", package: "DomainBase"),
                .product(name: "NetworksInterface", package: "Networks")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "BookDomainTests",
            dependencies: [
                .product(name: "DomainModels", package: "DomainBase"),
                "BookCore",
                "BookData",
                .product(name: "NetworksInterface", package: "Networks"),
                .product(name: "TestSupport", package: "TestSupport")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "BookDomainPerformanceTests",
            dependencies: [
                .product(name: "DomainModels", package: "DomainBase"),
                "BookCore",
                "BookData",
                .product(name: "NetworksInterface", package: "Networks")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
