// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "BalanceScaleBridge",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "BalanceScaleBridge",
            targets: ["BalanceScaleBridge"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "BalanceScaleBridge",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/BalanceScaleBridge"
        ),
        .testTarget(
            name: "BalanceScaleBridgeTests",
            dependencies: [
                "BalanceScaleBridge",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/BalanceScaleBridgeTests"
        )
    ]
)
