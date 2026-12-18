// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "BerryBasketTenFrame",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "BerryBasketTenFrame",
            targets: ["BerryBasketTenFrame"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "BerryBasketTenFrame",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/BerryBasketTenFrame"
        ),
        .testTarget(
            name: "BerryBasketTenFrameTests",
            dependencies: [
                "BerryBasketTenFrame",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/BerryBasketTenFrameTests"
        )
    ]
)
