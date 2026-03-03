// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "Diagnostics",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "DiagnosticsInterface", targets: ["DiagnosticsInterface"]),
        .library(name: "Diagnostics", targets: ["Diagnostics"]),
    ],
    dependencies: [
        .package(path: "../SharedFoundation"),
    ],
    targets: [
        .target(
            name: "DiagnosticsInterface",
            dependencies: [
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: swiftSettings
        ),
        .target(
            name: "Diagnostics",
            dependencies: [
                "DiagnosticsInterface",
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: swiftSettings
        ),
    ]
)
