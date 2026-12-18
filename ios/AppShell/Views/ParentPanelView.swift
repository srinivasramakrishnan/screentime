import CoreDesignSystem
import MiniGameKit
import SwiftUI

/// Parent-only curation, audio, Global Session Timer, and offline Guided Access panel.
struct ParentPanelView: View {
    @Environment(\.dismiss) private var dismiss

    let settings: AppSettingsStore
    let audioCoordinator: AudioSessionCoordinator
    let timerCoordinator: SessionTimerCoordinator
    let registeredModules: [any MiniGameModule]

    @State private var remainingSnapshot: TimeInterval?

    private let timerPresets = [10, 15, 20, 30]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    sessionTimerSection
                    audioSection
                    gamesCurationSection
                    guidedAccessSection
                    offlineBadgeFooter
                }
                .padding(.horizontal, CalmSpacing.outerMarginPortrait)
                .padding(.vertical, 20)
            }
            .background(CalmColors.canvasPrimary.color.ignoresSafeArea())
            .navigationTitle("Parent Controls")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .calmTextStyle(CalmTypography.parentBody)
                    .foregroundStyle(CalmColors.inkPrimary.color)
                    .accessibilityIdentifier("parentPanel.doneButton")
                }
            }
        }
        .onAppear {
            refreshRemainingSnapshot()
        }
        .accessibilityIdentifier("parentPanel.root")
    }

    // MARK: - Global Session Timer Section

    private var sessionTimerSection: some View {
        panelCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Session Timer")
                        .calmTextStyle(CalmTypography.sectionHeader)
                        .foregroundStyle(CalmColors.inkPrimary.color)
                    Spacer()
                    Text(sessionStatusLabel)
                        .calmTextStyle(CalmTypography.parentCaption)
                        .foregroundStyle(CalmColors.inkSecondary.color)
                        .accessibilityIdentifier("parentPanel.timerStatusLabel")
                }

                Text("Gently pauses play when time ends with a resting animals screen. No ticking clock is ever shown to your child.")
                    .calmTextStyle(CalmTypography.parentBody)
                    .foregroundStyle(CalmColors.inkSecondary.color)

                // Preset buttons: Off, 10m, 15m, 20m, 30m
                HStack(spacing: 10) {
                    timerPillButton(title: "Off", isHighlighted: timerCoordinator.state == .off) {
                        timerCoordinator.resetAndTurnOff()
                        refreshRemainingSnapshot()
                    }
                    .accessibilityIdentifier("parentPanel.timerOffButton")

                    ForEach(timerPresets, id: \.self) { minutes in
                        timerPillButton(title: "\(minutes)m", isHighlighted: false) {
                            timerCoordinator.start(minutes: minutes)
                            refreshRemainingSnapshot()
                        }
                        .accessibilityIdentifier("parentPanel.timerPreset.\(minutes)")
                    }
                }

                // Active session controls (+5m, Reset)
                HStack(spacing: 12) {
                    Button {
                        timerCoordinator.extend(minutes: 5)
                        refreshRemainingSnapshot()
                    } label: {
                        Text("+5 min")
                            .calmTextStyle(CalmTypography.parentBody)
                            .foregroundStyle(CalmColors.inkPrimary.color)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(CalmColors.accentSageTint.color)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("parentPanel.timerExtend5Button")

                    Button {
                        timerCoordinator.resetAndTurnOff()
                        refreshRemainingSnapshot()
                    } label: {
                        Text("Reset")
                            .calmTextStyle(CalmTypography.parentBody)
                            .foregroundStyle(CalmColors.feedbackCaution.color)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(CalmColors.surfaceSubtle.color)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("parentPanel.timerResetButton")
                }

                Toggle(isOn: Binding(
                    get: { timerCoordinator.windDownEnabled },
                    set: {
                        timerCoordinator.setWindDownEnabled($0)
                        refreshRemainingSnapshot()
                    }
                )) {
                    Text("2-minute quiet moon wind-down cue")
                        .calmTextStyle(CalmTypography.parentBody)
                        .foregroundStyle(CalmColors.inkPrimary.color)
                }
                .tint(CalmColors.accentSage.color)
            }
        }
    }

    private var sessionStatusLabel: String {
        switch timerCoordinator.state {
        case .off:
            return "Off"
        case .sessionEnded:
            return "Resting (Locked)"
        case .active, .windingDown:
            guard let remaining = remainingSnapshot else { return "Active" }
            let minutes = max(1, Int(ceil(remaining / 60.0)))
            return "\(minutes) min left"
        }
    }

    private func refreshRemainingSnapshot() {
        remainingSnapshot = timerCoordinator.remainingTime()
    }

    private func timerPillButton(
        title: String,
        isHighlighted: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .calmTextStyle(CalmTypography.parentCaption)
                .foregroundStyle(CalmColors.inkPrimary.color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isHighlighted ? CalmColors.accentSageTint.color : CalmColors.surfaceSubtle.color)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Master Audio Mode Section

    private var audioSection: some View {
        panelCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Master Audio Mode")
                    .calmTextStyle(CalmTypography.sectionHeader)
                    .foregroundStyle(CalmColors.inkPrimary.color)

                Picker("Master Audio Mode", selection: Binding(
                    get: { settings.masterAudioMode },
                    set: { newMode in
                        settings.setMasterAudioMode(newMode)
                        audioCoordinator.updateMasterMode(newMode)
                    }
                )) {
                    ForEach(MasterAudioMode.allCases, id: \.self) { mode in
                        Text(mode.displayTitle).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("parentPanel.audioModePicker")

                Text(settings.masterAudioMode.subtitle)
                    .calmTextStyle(CalmTypography.parentCaption)
                    .foregroundStyle(CalmColors.inkSecondary.color)

                Divider()
                    .overlay(CalmColors.borderHairline.color)

                Toggle(isOn: Binding(
                    get: { settings.headphonePlaybackOverride },
                    set: { enabled in
                        settings.setHeadphonePlaybackOverride(enabled)
                        audioCoordinator.updateHeadphonePlaybackOverride(enabled)
                    }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Play through headphones when Silent")
                            .calmTextStyle(CalmTypography.parentBody)
                            .foregroundStyle(CalmColors.inkPrimary.color)
                        Text("Automatically stops immediately if headphones disconnect.")
                            .calmTextStyle(CalmTypography.parentCaption)
                            .foregroundStyle(CalmColors.inkSecondary.color)
                    }
                }
                .tint(CalmColors.accentSage.color)
            }
        }
    }

    // MARK: - Mini-Game Curation Section

    private var gamesCurationSection: some View {
        let ordered = settings.orderedModules(from: registeredModules)
        return panelCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Mini-Game Shelf")
                    .calmTextStyle(CalmTypography.sectionHeader)
                    .foregroundStyle(CalmColors.inkPrimary.color)

                Text("Show, hide, or reorder tiles. At least one tile always stays visible.")
                    .calmTextStyle(CalmTypography.parentBody)
                    .foregroundStyle(CalmColors.inkSecondary.color)

                ForEach(Array(ordered.enumerated()), id: \.element.descriptor.id) { index, module in
                    let descriptor = module.descriptor
                    let isVisible = settings.isGameVisible(descriptor.id)
                    let canHide = settings.canHideGame(descriptor.id, among: registeredModules)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .center, spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(descriptor.title)
                                    .calmTextStyle(CalmTypography.tileTitle)
                                    .foregroundStyle(CalmColors.inkPrimary.color)

                                Text(descriptor.parentDescription)
                                    .calmTextStyle(CalmTypography.parentCaption)
                                    .foregroundStyle(CalmColors.inkSecondary.color)
                            }

                            Spacer(minLength: 8)

                            HStack(spacing: 6) {
                                Button {
                                    settings.moveGame(id: descriptor.id, direction: -1, among: registeredModules)
                                } label: {
                                    Image(systemName: "chevron.up")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundStyle(index == 0 ? CalmColors.inkMuted.color : CalmColors.inkPrimary.color)
                                        .frame(width: 32, height: 32)
                                        .background(CalmColors.surfaceSubtle.color, in: Circle())
                                }
                                .buttonStyle(.plain)
                                .disabled(index == 0)
                                .accessibilityLabel("Move \(descriptor.title) up")

                                Button {
                                    settings.moveGame(id: descriptor.id, direction: 1, among: registeredModules)
                                } label: {
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundStyle(index == ordered.count - 1 ? CalmColors.inkMuted.color : CalmColors.inkPrimary.color)
                                        .frame(width: 32, height: 32)
                                        .background(CalmColors.surfaceSubtle.color, in: Circle())
                                }
                                .buttonStyle(.plain)
                                .disabled(index == ordered.count - 1)
                                .accessibilityLabel("Move \(descriptor.title) down")

                                Toggle("", isOn: Binding(
                                    get: { isVisible },
                                    set: { newValue in
                                        settings.setGameVisibility(
                                            descriptor.id,
                                            isVisible: newValue,
                                            among: registeredModules
                                        )
                                    }
                                ))
                                .labelsHidden()
                                .tint(CalmColors.accentSage.color)
                                .disabled(isVisible && !canHide)
                                .accessibilityLabel("Show \(descriptor.title)")
                            }
                        }

                        // Developmental domain tags (Parent Panel only)
                        HStack(spacing: 6) {
                            ForEach(descriptor.developmentalDomains, id: \.self) { domain in
                                Text(domain.displayTitle)
                                    .calmTextStyle(CalmTypography.parentCaption)
                                    .foregroundStyle(CalmColors.inkSecondary.color)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        Capsule()
                                            .fill(descriptor.tileTint.tint.color)
                                    )
                            }
                        }
                    }
                    .padding(.vertical, 6)

                    if index < ordered.count - 1 {
                        Divider()
                            .overlay(CalmColors.borderHairline.color)
                    }
                }
            }
        }
    }

    // MARK: - Offline Guided Access Quick-Reference Card (Zero External Links)

    private var guidedAccessSection: some View {
        panelCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Airplane & Guided Access")
                    .calmTextStyle(CalmTypography.sectionHeader)
                    .foregroundStyle(CalmColors.inkPrimary.color)

                Text("Lock your iPhone or iPad into CalmPlay before handing it to your child:")
                    .calmTextStyle(CalmTypography.parentBody)
                    .foregroundStyle(CalmColors.inkSecondary.color)

                VStack(alignment: .leading, spacing: 6) {
                    Text("1. Open Settings > Accessibility > Guided Access and turn it ON.")
                    Text("2. Return to CalmPlay and triple-click the Side (or Top) button to start.")
                    Text("3. Triple-click again and enter your passcode to end Guided Access.")
                }
                .calmTextStyle(CalmTypography.parentCaption)
                .foregroundStyle(CalmColors.inkPrimary.color)
            }
        }
    }

    private var offlineBadgeFooter: some View {
        HStack {
            Spacer()
            Text("100% Offline • Zero Permissions • CalmPlay v1.0")
                .calmTextStyle(CalmTypography.parentCaption)
                .foregroundStyle(CalmColors.inkMuted.color)
            Spacer()
        }
        .padding(.bottom, 12)
    }

    private func panelCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(CalmColors.borderHairline.color, lineWidth: CalmElevation.tileBorderWidth)
            )
    }
}
