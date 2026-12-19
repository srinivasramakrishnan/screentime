import CoreDesignSystem
import MiniGameKit
import SwiftUI

/// Stage 4+ isolated mini-game module: Weather & Dress-Up Closet (`weather-dress-up-closet`).
public struct WeatherDressUpClosetModule: MiniGameModule {
    public let descriptor = MiniGameDescriptor(
        id: "weather-dress-up-closet",
        title: "Weather Closet",
        accessibilityLabel: "Weather and Dress-Up Closet",
        parentDescription: "A cozy dress-up room with a big weather window. Toddlers match rain, snow, beach, and windy-day clothes onto a friendly buddy, giggle at silly mismatches, and step outside to play in the weather.",
        developmentalDomains: [
            .causeAndEffect,
            .spatialAndFineMotor,
            .calmImagination
        ],
        tileTint: .dustySky,
        tileArtworkName: "weather-dress-up-closet-tile",
        isEnabled: true
    )

    public init() {}

    @MainActor
    public func tileArtwork() -> AnyView {
        AnyView(WeatherClosetTileArtwork())
    }

    @MainActor
    public func makeSession(context: MiniGameContext) -> MiniGameSession {
        let controller = WeatherDressUpClosetController(context: context)
        return MiniGameSession(
            rootView: AnyView(WeatherDressUpClosetView(controller: controller)),
            lifecycle: controller
        )
    }
}
