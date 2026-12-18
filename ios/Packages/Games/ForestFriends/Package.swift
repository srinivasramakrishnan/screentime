// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ForestFriends",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "ForestFriends",
            targets: ["ForestFriends"]
        )
    ],
    dependencies: [
        .package(path: "../../CoreDesignSystem"),
        .package(path: "../../MiniGameKit")
    ],
    targets: [
        .target(
            name: "ForestFriends",
            dependencies: [
                "CoreDesignSystem",
                "MiniGameKit"
            ],
            path: "Sources/ForestFriends"
        ),
        .testTarget(
            name: "ForestFriendsTests",
            dependencies: [
                "ForestFriends",
                "MiniGameKit",
                "CoreDesignSystem"
            ],
            path: "Tests/ForestFriendsTests"
        )
    ]
)
