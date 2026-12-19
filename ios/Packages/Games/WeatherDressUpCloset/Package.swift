// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "WeatherDressUpCloset",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "WeatherDressUpCloset",
            targets: ["WeatherDressUpCloset"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "WeatherDressUpCloset",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/WeatherDressUpCloset"
        ),
        .testTarget(
            name: "WeatherDressUpClosetTests",
            dependencies: [
                "WeatherDressUpCloset",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/WeatherDressUpClosetTests"
        )
    ]
)
