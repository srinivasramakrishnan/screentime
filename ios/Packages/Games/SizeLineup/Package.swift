// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "SizeLineup",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "SizeLineup",
            targets: ["SizeLineup"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "SizeLineup",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/SizeLineup"
        ),
        .testTarget(
            name: "SizeLineupTests",
            dependencies: [
                "SizeLineup",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/SizeLineupTests"
        )
    ]
)
