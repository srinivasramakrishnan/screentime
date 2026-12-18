// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "MeadowAnimalSorter",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "MeadowAnimalSorter",
            targets: ["MeadowAnimalSorter"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "MeadowAnimalSorter",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/MeadowAnimalSorter"
        ),
        .testTarget(
            name: "MeadowAnimalSorterTests",
            dependencies: [
                "MeadowAnimalSorter",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/MeadowAnimalSorterTests"
        )
    ]
)
