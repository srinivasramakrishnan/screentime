import SwiftUI

/// Full-bleed matte canvas background synchronized 1:1 with `LaunchBackground` (`canvasPrimary`).
public struct CalmCanvasBackground: View {
    public init() {}

    public var body: some View {
        CalmColors.canvasPrimary.color
            .ignoresSafeArea()
    }
}

/// Tactile wooden-block tile card for the Home Grid.
public struct CalmTileCard<Artwork: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let title: String
    private let accentToken: CalmAccentToken
    private let isRegularWidth: Bool
    private let aspectRatio: CGFloat
    private let action: () -> Void
    private let artwork: Artwork

    @State private var isPressed = false

    public init(
        title: String,
        accentToken: CalmAccentToken,
        isRegularWidth: Bool,
        aspectRatio: CGFloat,
        action: @escaping () -> Void,
        @ViewBuilder artwork: () -> Artwork
    ) {
        self.title = title
        self.accentToken = accentToken
        self.isRegularWidth = isRegularWidth
        self.aspectRatio = aspectRatio
        self.action = action
        self.artwork = artwork()
    }

    private var cornerRadius: CGFloat {
        isRegularWidth ? CalmRadii.iPadTileCornerRadius : CalmRadii.tileCornerRadius
    }

    private var minDimension: CGFloat {
        isRegularWidth ? CalmTouchTargets.iPadTileMin : CalmTouchTargets.iPhoneTileMin
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: CalmSpacing.tileArtworkTitleClearance) {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius - 6, style: .continuous)
                        .fill(accentToken.tint.color)

                    artwork
                        .padding(CalmSpacing.tileArtworkSafeInset * 0.6)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, CalmSpacing.tileArtworkSafeInset * 0.6)
                .padding(.horizontal, CalmSpacing.tileArtworkSafeInset * 0.6)

                Text(title)
                    .calmTextStyle(CalmTypography.tileTitle, childFacing: true)
                    .foregroundStyle(CalmColors.inkPrimary.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .padding(.bottom, CalmSpacing.tileArtworkTitleClearance)
                    .padding(.horizontal, CalmSpacing.tileArtworkTitleClearance)
            }
            .frame(minWidth: minDimension, minHeight: minDimension)
            .aspectRatio(aspectRatio, contentMode: .fit)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(isPressed ? CalmColors.surfaceSubtle.color : CalmColors.surfaceTile.color)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
            )
            .shadow(
                color: colorScheme == .light
                    ? CalmElevation.lightShadowColor.opacity(CalmElevation.lightShadowOpacity)
                    : .clear,
                radius: CalmElevation.lightShadowRadius,
                x: 0,
                y: CalmElevation.lightShadowOffsetY
            )
            .scaleEffect(isPressed && !reduceMotion ? CalmMotion.tactilePressScale : 1.0)
            .animation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion), value: isPressed)
        }
        .buttonStyle(CalmPressTrackingButtonStyle(isPressed: $isPressed))
    }
}

private struct CalmPressTrackingButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
            }
    }
}

/// Reusable continuous press-and-hold control with a calm filling progress ring.
/// Used for both the 600ms Back-to-Tiles control and the 2.0s Parent Gate trigger.
public struct CalmHoldRing<Label: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let holdDuration: TimeInterval
    private let hitTargetSize: CGFloat
    private let ringDiameter: CGFloat
    private let ringColor: Color
    private let accessibilityLabelText: String
    private let accessibilityIdentifierText: String
    private let onComplete: () -> Void
    private let label: Label

    @State private var isHolding = false
    @State private var progress: CGFloat = 0
    @State private var holdTask: Task<Void, Never>?

    public init(
        holdDuration: TimeInterval,
        hitTargetSize: CGFloat,
        ringDiameter: CGFloat,
        ringColor: Color = CalmColors.inkSecondary.color,
        accessibilityLabel: String,
        accessibilityIdentifier: String,
        onComplete: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.holdDuration = holdDuration
        self.hitTargetSize = hitTargetSize
        self.ringDiameter = ringDiameter
        self.ringColor = ringColor
        self.accessibilityLabelText = accessibilityLabel
        self.accessibilityIdentifierText = accessibilityIdentifier
        self.onComplete = onComplete
        self.label = label()
    }

    public var body: some View {
        Button(action: {}) {
            ZStack {
                label

                if isHolding || progress > 0 {
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            ringColor,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: ringDiameter, height: ringDiameter)
                        .accessibilityHidden(true)
                }
            }
            .frame(width: hitTargetSize, height: hitTargetSize)
            .contentShape(Rectangle())
        }
        .buttonStyle(
            CalmHoldButtonStyle { pressed in
                if pressed {
                    if !isHolding {
                        beginHold()
                    }
                } else {
                    cancelHold()
                }
            }
        )
        .onDisappear {
            cancelHold()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabelText)
        .accessibilityHint("Press and hold to activate")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(accessibilityIdentifierText)
    }

    private func beginHold() {
        holdTask?.cancel()
        isHolding = true
        progress = 0

        withAnimation(.linear(duration: holdDuration)) {
            progress = 1.0
        }

        let durationNs = UInt64(holdDuration * 1_000_000_000)
        holdTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: durationNs)
            guard !Task.isCancelled, isHolding else { return }
            isHolding = false
            progress = 0
            onComplete()
        }
    }

    private func cancelHold() {
        holdTask?.cancel()
        holdTask = nil
        guard isHolding || progress > 0 else { return }
        isHolding = false
        withAnimation(CalmMotion.tactilePressAnimation(reduceMotion: reduceMotion)) {
            progress = 0
        }
    }
}

private struct CalmHoldButtonStyle: ButtonStyle {
    let onPressChanged: (Bool) -> Void

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, newValue in
                onPressChanged(newValue)
            }
    }
}
