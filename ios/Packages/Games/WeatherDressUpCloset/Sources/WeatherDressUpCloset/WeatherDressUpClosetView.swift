import CoreDesignSystem
import MiniGameKit
import SwiftUI

public struct WeatherDressUpClosetView: View {
    @Bindable public var controller: WeatherDressUpClosetController

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var buddyFrameInStage: CGRect = .zero

    public init(controller: WeatherDressUpClosetController) {
        self.controller = controller
    }

    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let isIPad = horizontalSizeClass == .regular || w >= 740
            let isCompactLandscape = !isIPad && h < 420

            ZStack {
                CalmColors.canvasPrimary.color.ignoresSafeArea()

                if controller.sceneMode == .indoor {
                    indoorRoom(width: w, height: h, isIPad: isIPad, isCompactLandscape: isCompactLandscape)
                        .transition(.opacity)
                } else {
                    outdoorScene(isIPad: isIPad)
                        .transition(.opacity)
                }
            }
            .coordinateSpace(name: "weatherClosetStage")
            .animation(
                .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.42),
                value: controller.sceneMode
            )
        }
    }

    // MARK: - Indoor Dressing Room

    @ViewBuilder
    private func indoorRoom(width: CGFloat, height: CGFloat, isIPad: Bool, isCompactLandscape: Bool) -> some View {
        ZStack(alignment: .bottom) {
            // Subtle wooden floorband (22% bottom)
            CalmColors.surfaceSubtle.color
                .frame(height: height * 0.22)
                .frame(maxWidth: .infinity)
                .ignoresSafeArea(edges: .bottom)

            if isIPad {
                iPadIndoorStage(width: width, height: height)
            } else if isCompactLandscape {
                iPhoneLandscapeStage(width: width, height: height)
            } else {
                iPhonePortraitStage(width: width, height: height)
            }
        }
    }

    /// iPhone Portrait (375pt floor verified: 16 + 171 + 16 + 156 + 16 = 375pt)
    @ViewBuilder
    private func iPhonePortraitStage(width: CGFloat, height: CGFloat) -> some View {
        let horizontalMargin: CGFloat = 16
        let innerWidth = max(343, width - horizontalMargin * 2)
        let gap: CGFloat = 16
        let closetWidth: CGFloat = 156 // 2 × 64pt pegs + 16pt gutter + 2 × 6pt frame inset
        let buddyWidth = max(171, innerWidth - closetWidth - gap)

        VStack(spacing: 14) {
            // Top zone: Big Weather Window + 3-dot indicator & Step Outside Door
            HStack(alignment: .center, spacing: 14) {
                Button {
                    controller.tapWindow()
                } label: {
                    WeatherWindowSceneView(
                        weather: controller.currentRound,
                        isAnimating: controller.isWindowAnimating,
                        reduceMotion: reduceMotion
                    )
                    .frame(height: min(168, max(124, height * 0.22)))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(controller.currentRound.displayName) window. Tap to peek outside.")

                VStack(spacing: 10) {
                    threeDotIndicator
                    doorButton(size: 72)
                }
                .frame(width: 80)
            }
            .padding(.top, 52)

            // Bottom zone: Friendly Buddy + 16pt gap + Open Wooden Closet (2×3)
            HStack(alignment: .center, spacing: gap) {
                buddyStageView
                    .frame(width: buddyWidth)
                    .frame(maxHeight: .infinity)

                closetView(
                    itemSize: 64,
                    spacing: 16,
                    inset: 6,
                    threeColumnCompact: false
                )
                .frame(width: closetWidth)
            }
            .padding(.bottom, 18)
        }
        .padding(.horizontal, horizontalMargin)
    }

    /// iPhone Landscape (height < 420pt): 3-column stage (Window+Door | Buddy | 3×2 Closet)
    @ViewBuilder
    private func iPhoneLandscapeStage(width: CGFloat, height: CGFloat) -> some View {
        HStack(alignment: .center, spacing: 16) {
            // Left: Big Weather Window + 3-dot indicator & Door
            VStack(spacing: 10) {
                Button {
                    controller.tapWindow()
                } label: {
                    WeatherWindowSceneView(
                        weather: controller.currentRound,
                        isAnimating: controller.isWindowAnimating,
                        reduceMotion: reduceMotion
                    )
                    .frame(width: 156, height: min(156, max(112, height * 0.44)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(controller.currentRound.displayName) window. Tap to peek outside.")

                HStack(spacing: 10) {
                    threeDotIndicator
                    doorButton(size: 64)
                }
            }

            // Center: Friendly Buddy
            buddyStageView
                .frame(minWidth: 118, maxWidth: .infinity)
                .frame(maxHeight: height - 32)

            // Right: 3-col × 2-row compact Open Closet
            closetView(
                itemSize: 64,
                spacing: 16,
                inset: 6,
                threeColumnCompact: true
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    /// iPad Portrait & Landscape (centered <= 900pt tray-table stage, >= 80pt items, >= 20pt spacing)
    @ViewBuilder
    private func iPadIndoorStage(width: CGFloat, height: CGFloat) -> some View {
        let stageWidth = min(900, width - 64)
        HStack(alignment: .center, spacing: 28) {
            // Left: Big Weather Window + 3-dot indicator & Door
            VStack(spacing: 18) {
                Button {
                    controller.tapWindow()
                } label: {
                    WeatherWindowSceneView(
                        weather: controller.currentRound,
                        isAnimating: controller.isWindowAnimating,
                        reduceMotion: reduceMotion
                    )
                    .frame(width: min(260, stageWidth * 0.30), height: min(290, height * 0.42))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(controller.currentRound.displayName) window. Tap to peek outside.")

                HStack(spacing: 16) {
                    threeDotIndicator
                    doorButton(size: 88)
                }
            }

            // Center: Friendly Buddy
            buddyStageView
                .frame(maxWidth: .infinity)
                .frame(height: min(460, height * 0.68))

            // Right: Generous 2×3 Open Closet (>= 80pt pegs, >= 20pt spacing)
            closetView(
                itemSize: 84,
                spacing: 20,
                inset: 14,
                threeColumnCompact: false
            )
        }
        .frame(maxWidth: stageWidth)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 24)
        .padding(.vertical, 36)
    }

    // MARK: - Buddy Stage

    private var buddyStageView: some View {
        BuddyCharacterView(
            wornItems: controller.wornItems,
            draggingSlotHighlight: controller.draggingSlotHighlight,
            activeReaction: controller.activeReaction,
            reactionMotionPhase: controller.reactionMotionPhase,
            isUmbrellaFlippedInWind: controller.isUmbrellaFlippedInWind,
            isWaving: controller.isBuddyWaving,
            reduceMotion: reduceMotion,
            onTapWornSlot: { slot in
                controller.tapWornSlot(slot)
            }
        )
        .background(
            GeometryReader { proxy in
                Color.clear
                    .onAppear {
                        buddyFrameInStage = proxy.frame(in: .named("weatherClosetStage"))
                    }
                    .onChange(of: proxy.frame(in: .named("weatherClosetStage"))) { _, newFrame in
                        buddyFrameInStage = newFrame
                    }
            }
        )
    }

    // MARK: - Open Wooden Closet

    @ViewBuilder
    private func closetView(
        itemSize: CGFloat,
        spacing: CGFloat,
        inset: CGFloat,
        threeColumnCompact: Bool
    ) -> some View {
        let rows = controller.closetRows
        let allItems = controller.closetItems

        Group {
            if threeColumnCompact {
                // 3-column × 2-row compact layout for iPhone Landscape
                VStack(spacing: spacing) {
                    HStack(spacing: spacing) {
                        ForEach(0..<3, id: \.self) { idx in
                            closetPegButton(item: allItems[idx], size: itemSize)
                        }
                    }
                    HStack(spacing: spacing) {
                        ForEach(3..<6, id: \.self) { idx in
                            closetPegButton(item: allItems[idx], size: itemSize)
                        }
                    }
                }
            } else {
                // 3 slot-aligned rows (Top / Held, Body, Feet)
                VStack(spacing: spacing) {
                    ForEach(rows, id: \.slot) { row in
                        HStack(spacing: spacing) {
                            ForEach(row.items, id: \.self) { item in
                                closetPegButton(item: item, size: itemSize)
                            }
                        }
                    }
                }
            }
        }
        .padding(inset)
        .background(
            RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous)
                .fill(CalmColors.surfaceSubtle.color)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous)
                .stroke(CalmColors.inkPrimary.color, lineWidth: 2.5)
        )
    }

    @ViewBuilder
    private func closetPegButton(item: ClothingItem, size: CGFloat) -> some View {
        let isWorn = controller.isItemWorn(item)
        let isDraggingThis = controller.draggingItem == item
        let dragOffset = isDraggingThis ? controller.dragOffset : .zero

        // Drag shadow strictly suppressed in Dark Mode (elevation.tileShadowDark.none: true)
        let shadowOpacity = (isDraggingThis && colorScheme == .light) ? CalmElevation.lightShadowOpacity : 0

        ZStack {
            RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius * 2.2, style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius * 2.2, style: .continuous)
                        .stroke(CalmColors.borderHairline.color, lineWidth: 1.5)
                )

            ClothingItemIllustration(item: item)
                .padding(size * 0.08)
                .frame(width: size, height: size)
                .opacity(isWorn && !isDraggingThis ? 0.25 : 1.0)
                .scaleEffect(isDraggingThis ? 1.08 : 1.0)
                .shadow(
                    color: CalmElevation.lightShadowColor.opacity(shadowOpacity),
                    radius: CalmElevation.lightShadowRadius,
                    x: 0,
                    y: CalmElevation.lightShadowOffsetY
                )
                .offset(dragOffset)
                .zIndex(isDraggingThis ? 10 : 0)
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
        .onTapGesture {
            controller.tapClosetItem(item)
        }
        .gesture(
            DragGesture(minimumDistance: 6, coordinateSpace: .named("weatherClosetStage"))
                .onChanged { value in
                    controller.beginItemDrag(item)
                    controller.updateItemDrag(offset: value.translation)
                }
                .onEnded { value in
                    controller.endItemDrag(
                        item,
                        dropPoint: value.location,
                        buddyDropFrame: buddyFrameInStage,
                        snapMargin: WeatherDressUpClosetController.minimumSnapRadius
                    )
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isWorn ? "\(item.accessibilityName), wearing" : item.accessibilityName)
        .accessibilityHint(isWorn ? "Tap to return to closet" : "Tap or drag onto Buddy")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - 3-Dot Match Indicator & Child-Initiated Outdoor Door

    private var threeDotIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(index < controller.matchingCount
                          ? CalmColors.feedbackGentle.color
                          : CalmColors.surfaceSubtle.color)
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.5)
                    )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(controller.matchingCount) of 3 matching clothes")
    }

    @ViewBuilder
    private func doorButton(size: CGFloat) -> some View {
        let unlocked = controller.isDoorUnlocked
        let ajar = controller.isDoorAjar
        let stroke = CalmColors.inkPrimary.color

        Button {
            controller.tapDoor()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius * 2.5, style: .continuous)
                    .fill(unlocked ? CalmColors.feedbackGentle.color.opacity(0.28) : CalmColors.surfaceSubtle.color)
                    .frame(width: size, height: size)
                    .overlay(
                        RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius * 2.5, style: .continuous)
                            .stroke(unlocked ? CalmColors.feedbackGentle.color : stroke, lineWidth: unlocked ? 3.5 : 2.5)
                    )

                // Cozy wooden door silhouette (cracks ajar calmly at 3/3)
                RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: size * (ajar ? 0.42 : 0.50), height: size * 0.68)
                    .overlay(
                        RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                            .stroke(stroke, lineWidth: 2)
                    )
                    .overlay(alignment: .trailing) {
                        Circle()
                            .fill(CalmColors.surfaceTile.color)
                            .frame(width: size * 0.10, height: size * 0.10)
                            .overlay(Circle().stroke(stroke, lineWidth: 1.5))
                            .padding(.trailing, size * 0.08)
                    }
                    .offset(x: ajar ? -size * 0.06 : 0)
            }
            .opacity(unlocked ? 1.0 : 0.62)
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
        .accessibilityLabel(unlocked ? "Step outside door" : "Door locked until 2 matching clothes are on")
        .animation(
            .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.35),
            value: unlocked
        )
        .animation(
            .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.35),
            value: ajar
        )
    }

    // MARK: - Outdoor Weather Scene Wrapper

    @ViewBuilder
    private func outdoorScene(isIPad: Bool) -> some View {
        let backSize: CGFloat = isIPad ? 76 : 68
        let nextSize: CGFloat = isIPad ? 88 : 76

        ZStack {
            OutdoorWeatherSceneView(
                controller: controller,
                isIPad: isIPad,
                reduceMotion: reduceMotion
            )
            .ignoresSafeArea()

            // Calm bottom controls: Back to Closet | 4-dot Weather Indicator | Next Weather Arrow
            VStack {
                Spacer()
                HStack(alignment: .center, spacing: 20) {
                    Button {
                        controller.tapBackToCloset()
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundStyle(CalmColors.inkPrimary.color)
                            .frame(width: backSize, height: backSize)
                            .background(
                                Circle()
                                    .fill(CalmColors.surfaceTile.color)
                                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.5))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Back to closet")

                    Spacer()

                    // Quiet 4-dot weather indicator
                    HStack(spacing: 10) {
                        ForEach(WeatherRound.allCases, id: \.self) { round in
                            Circle()
                                .fill(round == controller.currentRound
                                      ? CalmColors.inkPrimary.color
                                      : CalmColors.surfaceSubtle.color)
                                .frame(width: 10, height: 10)
                                .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 1.5))
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Weather \(controller.currentRound.rawValue + 1) of 4: \(controller.currentRound.displayName)")

                    Spacer()

                    Button {
                        controller.tapNextWeather()
                    } label: {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 26, weight: .semibold, design: .rounded))
                            .foregroundStyle(CalmColors.inkPrimary.color)
                            .frame(width: nextSize, height: nextSize)
                            .background(
                                Circle()
                                    .fill(CalmColors.feedbackGentle.color.opacity(0.32))
                                    .overlay(Circle().stroke(CalmColors.inkPrimary.color, lineWidth: 2.5))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Next weather")
                }
                .padding(.horizontal, isIPad ? 32 : 16)
                .padding(.bottom, isIPad ? 24 : 16)
            }
        }
    }
}
