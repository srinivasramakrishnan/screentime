// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ColorMixingCauldron",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "ColorMixingCauldron",
            targets: ["ColorMixingCauldron"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "ColorMixingCauldron",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/ColorMixingCauldron"
        ),
        .testTarget(
            name: "ColorMixingCauldronTests",
            dependencies: [
                "ColorMixingCauldron",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/ColorMixingCauldronTests"
        )
    ]
)
