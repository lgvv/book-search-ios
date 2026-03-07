// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "DomainBase",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "DomainModels", targets: ["DomainModels"]),
        .library(name: "DomainSupport", targets: ["DomainSupport"])
    ],
    targets: [
        .target(
            name: "DomainModels",
            swiftSettings: swiftSettings
        ),
        .target(
            name: "DomainSupport",
            dependencies: [
                "DomainModels"
            ],
            swiftSettings: swiftSettings
        )
    ]
)
