import SwiftUI

/// Typography scale strictly using native `SF Pro Rounded` (`Font.system(..., design: .rounded)`).
public enum CalmTypography {
    public struct Style: Sendable {
        public let sizePt: CGFloat
        public let weight: Font.Weight
        public let lineHeightPt: CGFloat
        public let trackingPt: CGFloat

        public var font: Font {
            .system(size: sizePt, weight: weight, design: .rounded)
        }

        public var lineSpacing: CGFloat {
            max(0, lineHeightPt - sizePt)
        }
    }

    /// Game name beneath tile artwork (17pt semibold, 22pt line height, +0.1pt tracking).
    public static let tileTitle = Style(sizePt: 17, weight: .semibold, lineHeightPt: 22, trackingPt: 0.1)

    /// Optional shell header or category divider (20pt semibold, 26pt line height).
    public static let sectionHeader = Style(sizePt: 20, weight: .semibold, lineHeightPt: 26, trackingPt: 0.0)

    /// Calm prompt / Blocker primary copy (24pt medium, 30pt line height, +0.2pt tracking).
    public static let inGamePrompt = Style(sizePt: 24, weight: .medium, lineHeightPt: 30, trackingPt: 0.2)

    /// Blocker secondary copy (17pt regular, 24pt line height).
    public static let blockerSecondary = Style(sizePt: 17, weight: .regular, lineHeightPt: 24, trackingPt: 0.0)

    /// Parent Gate / Panel sheet title (22pt semibold, 28pt line height).
    public static let parentTitle = Style(sizePt: 22, weight: .semibold, lineHeightPt: 28, trackingPt: 0.0)

    /// Parent Gate / Panel body text (16pt regular, 23pt line height).
    public static let parentBody = Style(sizePt: 16, weight: .regular, lineHeightPt: 23, trackingPt: 0.0)

    /// Parent Gate caption / offline badge (13pt medium, 18pt line height, +0.2pt tracking).
    public static let parentCaption = Style(sizePt: 13, weight: .medium, lineHeightPt: 18, trackingPt: 0.2)
}

public extension View {
    /// Applies a `CalmTypography.Style` with optional child-facing Dynamic Type clamping (`.large ... .xxLarge`).
    func calmTextStyle(_ style: CalmTypography.Style, childFacing: Bool = false) -> some View {
        modifier(CalmTextStyleModifier(style: style, childFacing: childFacing))
    }
}

private struct CalmTextStyleModifier: ViewModifier {
    let style: CalmTypography.Style
    let childFacing: Bool

    func body(content: Content) -> some View {
        if childFacing {
            content
                .font(style.font)
                .tracking(style.trackingPt)
                .lineSpacing(style.lineSpacing)
                .dynamicTypeSize(.large ... .xxLarge)
        } else {
            content
                .font(style.font)
                .tracking(style.trackingPt)
                .lineSpacing(style.lineSpacing)
        }
    }
}
