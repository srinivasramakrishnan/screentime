// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "PathLetterTracer",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "PathLetterTracer",
            targets: ["PathLetterTracer"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "PathLetterTracer",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/PathLetterTracer"
        ),
        .testTarget(
            name: "PathLetterTracerTests",
            dependencies: [
                "PathLetterTracer",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/PathLetterTracerTests"
        )
    ]
)
