// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ReusableStickerSandbox",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "ReusableStickerSandbox",
            targets: ["ReusableStickerSandbox"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "ReusableStickerSandbox",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/ReusableStickerSandbox"
        ),
        .testTarget(
            name: "ReusableStickerSandboxTests",
            dependencies: [
                "ReusableStickerSandbox",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/ReusableStickerSandboxTests"
        )
    ]
)
