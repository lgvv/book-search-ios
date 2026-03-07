// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "MemoDomain",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "MemoCore", targets: ["MemoCore"]),
        .library(name: "MemoData", targets: ["MemoData"])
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
            name: "MemoCore",
            dependencies: [
                .product(name: "DomainModels", package: "DomainBase"),
                .product(name: "DependencyResolver", package: "DependencyResolver"),
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: swiftSettings
        ),
        .target(
            name: "MemoData",
            dependencies: [
                .product(name: "PersistenceInterface", package: "Persistence"),
                "MemoCore",
                .product(name: "DomainModels", package: "DomainBase"),
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "MemoDomainTests",
            dependencies: [
                "MemoCore",
                "MemoData",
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
