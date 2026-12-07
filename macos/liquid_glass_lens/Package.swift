// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "liquid_glass_lens",
    platforms: [
        .macOS("12.0")
    ],
    products: [
        .library(name: "liquid-glass-lens", targets: ["liquid_glass_lens"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "liquid_glass_lens",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
