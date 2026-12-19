// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "VehicleJobMapper",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "VehicleJobMapper",
            targets: ["VehicleJobMapper"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "VehicleJobMapper",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/VehicleJobMapper"
        ),
        .testTarget(
            name: "VehicleJobMapperTests",
            dependencies: [
                "VehicleJobMapper",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/VehicleJobMapperTests"
        )
    ]
)
