// swift-tools-version: 6.2
import PackageDescription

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
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .target(
            name: "DomainSupport",
            dependencies: [
                "DomainModels"
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
