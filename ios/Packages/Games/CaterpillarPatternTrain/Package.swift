// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "CaterpillarPatternTrain",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "CaterpillarPatternTrain",
            targets: ["CaterpillarPatternTrain"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "CaterpillarPatternTrain",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/CaterpillarPatternTrain"
        ),
        .testTarget(
            name: "CaterpillarPatternTrainTests",
            dependencies: [
                "CaterpillarPatternTrain",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/CaterpillarPatternTrainTests"
        )
    ]
)
