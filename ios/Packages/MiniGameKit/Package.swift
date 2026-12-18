// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "MiniGameKit",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "MiniGameKit",
            targets: ["MiniGameKit"]
        )
    ],
    dependencies: [
        .package(path: "../CoreDesignSystem")
    ],
    targets: [
        .target(
            name: "MiniGameKit",
            dependencies: ["CoreDesignSystem"],
            path: "Sources/MiniGameKit"
        ),
        .testTarget(
            name: "MiniGameKitTests",
            dependencies: ["MiniGameKit", "CoreDesignSystem"],
            path: "Tests/MiniGameKitTests"
        )
    ]
)
