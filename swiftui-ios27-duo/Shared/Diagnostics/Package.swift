// swift-tools-version: 6.2
import PackageDescription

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
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .target(
            name: "Diagnostics",
            dependencies: [
                "DiagnosticsInterface",
                .product(name: "SharedFoundation", package: "SharedFoundation")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
