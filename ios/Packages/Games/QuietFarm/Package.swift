// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "QuietFarm",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "QuietFarm",
            targets: ["QuietFarm"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "QuietFarm",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/QuietFarm"
        ),
        .testTarget(
            name: "QuietFarmTests",
            dependencies: [
                "QuietFarm",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/QuietFarmTests"
        )
    ]
)
