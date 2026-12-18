// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "CoreDesignSystem",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "CoreDesignSystem",
            targets: ["CoreDesignSystem"]
        )
    ],
    targets: [
        .target(
            name: "CoreDesignSystem",
            path: "Sources/CoreDesignSystem"
        ),
        .testTarget(
            name: "CoreDesignSystemTests",
            dependencies: ["CoreDesignSystem"],
            path: "Tests/CoreDesignSystemTests"
        )
    ]
)
