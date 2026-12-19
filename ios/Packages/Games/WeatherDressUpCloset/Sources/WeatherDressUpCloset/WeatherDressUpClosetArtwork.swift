import CoreDesignSystem
import SwiftUI

// MARK: - Home Grid Tile Artwork (Pure SwiftUI Path, Zero Idle Motion)

public struct WeatherClosetTileArtwork: View {
    public init() {}

    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let stroke = CalmColors.inkPrimary.color
            let lineW = max(2.0, min(w, h) * 0.024)

            ZStack {
                // Soft wooden shelf grounding both window and folded clothes
                RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                    .fill(CalmColors.surfaceSubtle.color)
                    .frame(width: w * 0.78, height: h * 0.09)
                    .overlay(
                        RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius, style: .continuous)
                            .stroke(stroke, lineWidth: lineW)
                    )
                    .position(x: w * 0.5, y: h * 0.79)

                // Arched storybook window on the left
                ZStack {
                    ArchedWindowShape()
                        .fill(CalmColors.accentDustySkyTint.color)
                        .frame(width: w * 0.36, height: h * 0.48)
                    ArchedWindowShape()
                        .stroke(CalmColors.surfaceTile.color, lineWidth: lineW * 2.1)
                        .frame(width: w * 0.36, height: h * 0.48)
                    ArchedWindowShape()
                        .stroke(stroke, lineWidth: lineW)
                        .frame(width: w * 0.36, height: h * 0.48)

                    // Soft cloud
                    SoftCloudShape()
                        .fill(CalmColors.surfaceTile.color)
                        .frame(width: w * 0.23, height: h * 0.13)
                        .overlay(SoftCloudShape().stroke(stroke, lineWidth: lineW * 0.8))
                        .offset(y: -h * 0.07)

                    // 3 still angled raindrops
                    HStack(spacing: w * 0.045) {
                        RaindropShape().fill(CalmColors.accentDustySky.color)
                            .frame(width: w * 0.032, height: h * 0.055)
                            .rotationEffect(.degrees(14))
                        RaindropShape().fill(CalmColors.accentDustySky.color)
                            .frame(width: w * 0.032, height: h * 0.055)
                            .rotationEffect(.degrees(14))
                            .offset(y: h * 0.03)
                        RaindropShape().fill(CalmColors.accentDustySky.color)
                            .frame(width: w * 0.032, height: h * 0.055)
                            .rotationEffect(.degrees(14))
                    }
                    .offset(y: h * 0.09)
                }
                .position(x: w * 0.32, y: h * 0.49)

                // Folded ochre raincoat beside the window
                RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius * 1.4, style: .continuous)
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: w * 0.24, height: h * 0.18)
                    .overlay(
                        VStack(spacing: h * 0.028) {
                            Capsule().fill(CalmColors.accentTerracotta.color).frame(width: w * 0.04, height: w * 0.04)
                            Capsule().fill(CalmColors.accentTerracotta.color).frame(width: w * 0.04, height: w * 0.04)
                        }
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: CalmRadii.illustrationMinCornerRadius * 1.4, style: .continuous)
                            .stroke(stroke, lineWidth: lineW)
                    )
                    .position(x: w * 0.68, y: h * 0.66)

                // Miniature terracotta rain boot resting on the raincoat / shelf
                SingleRainBootShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: w * 0.17, height: h * 0.21)
                    .overlay(SingleRainBootShape().stroke(stroke, lineWidth: lineW))
                    .position(x: w * 0.72, y: h * 0.47)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Reusable Organic Storybook Shapes

struct ArchedWindowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r = rect.width * 0.5
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.minY + r),
            radius: r,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct SoftCloudShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.2, y: h * 0.85))
        p.addCurve(to: CGPoint(x: w * 0.18, y: h * 0.42), control1: CGPoint(x: 0, y: h * 0.85), control2: CGPoint(x: 0, y: h * 0.42))
        p.addCurve(to: CGPoint(x: w * 0.52, y: h * 0.14), control1: CGPoint(x: w * 0.22, y: h * 0.12), control2: CGPoint(x: w * 0.44, y: h * 0.08))
        p.addCurve(to: CGPoint(x: w * 0.83, y: h * 0.44), control1: CGPoint(x: w * 0.68, y: h * 0.08), control2: CGPoint(x: w * 0.84, y: h * 0.22))
        p.addCurve(to: CGPoint(x: w * 0.82, y: h * 0.85), control1: CGPoint(x: w, y: h * 0.46), control2: CGPoint(x: w, y: h * 0.85))
        p.closeSubpath()
        return p
    }
}

struct RaindropShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.5, y: 0))
        p.addCurve(to: CGPoint(x: w * 0.92, y: h * 0.65), control1: CGPoint(x: w * 0.72, y: h * 0.3), control2: CGPoint(x: w * 0.92, y: h * 0.46))
        p.addArc(center: CGPoint(x: w * 0.5, y: h * 0.65), radius: w * 0.42, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        p.addCurve(to: CGPoint(x: w * 0.5, y: 0), control1: CGPoint(x: w * 0.08, y: h * 0.46), control2: CGPoint(x: w * 0.28, y: h * 0.3))
        p.closeSubpath()
        return p
    }
}

struct SingleRainBootShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.22, y: h * 0.12))
        p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.12))
        p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.64))
        p.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.82), control: CGPoint(x: w * 0.88, y: h * 0.64))
        p.addQuadCurve(to: CGPoint(x: w * 0.84, y: h * 0.94), control: CGPoint(x: w * 0.95, y: h * 0.93))
        p.addLine(to: CGPoint(x: w * 0.18, y: h * 0.94))
        p.addQuadCurve(to: CGPoint(x: w * 0.14, y: h * 0.82), control: CGPoint(x: w * 0.12, y: h * 0.91))
        p.addLine(to: CGPoint(x: w * 0.22, y: h * 0.12))
        p.closeSubpath()
        return p
    }
}

struct OrganicLeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.08, y: h * 0.52))
        p.addQuadCurve(to: CGPoint(x: w * 0.94, y: h * 0.44), control: CGPoint(x: w * 0.45, y: h * 0.02))
        p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.52), control: CGPoint(x: w * 0.52, y: h * 0.98))
        p.closeSubpath()
        return p
    }
}

struct StarfishShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX
        let cy = rect.midY
        let outerR = min(rect.width, rect.height) * 0.48
        let innerR = outerR * 0.44
        let points = 5
        var vertices: [CGPoint] = []
        for i in 0..<(points * 2) {
            let angle = (Double(i) * .pi / Double(points)) - (.pi / 2.0)
            let r = i.isMultiple(of: 2) ? outerR : innerR
            vertices.append(CGPoint(x: cx + CGFloat(cos(angle)) * r, y: cy + CGFloat(sin(angle)) * r))
        }
        guard let last = vertices.last, let first = vertices.first else { return p }
        let startMid = CGPoint(x: (last.x + first.x) / 2, y: (last.y + first.y) / 2)
        p.move(to: startMid)
        for i in 0..<vertices.count {
            let curr = vertices[i]
            let next = vertices[(i + 1) % vertices.count]
            let mid = CGPoint(x: (curr.x + next.x) / 2, y: (curr.y + next.y) / 2)
            p.addQuadCurve(to: mid, control: curr)
        }
        p.closeSubpath()
        return p
    }
}

struct ScallopShellShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.34, y: h * 0.90))
        p.addLine(to: CGPoint(x: w * 0.66, y: h * 0.90))
        p.addLine(to: CGPoint(x: w * 0.64, y: h * 0.78))
        p.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.46), control: CGPoint(x: w * 0.90, y: h * 0.70))
        p.addQuadCurve(to: CGPoint(x: w * 0.74, y: h * 0.18), control: CGPoint(x: w * 0.94, y: h * 0.24))
        p.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.10), control: CGPoint(x: w * 0.64, y: h * 0.08))
        p.addQuadCurve(to: CGPoint(x: w * 0.26, y: h * 0.18), control: CGPoint(x: w * 0.36, y: h * 0.08))
        p.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.46), control: CGPoint(x: w * 0.06, y: h * 0.24))
        p.addQuadCurve(to: CGPoint(x: w * 0.36, y: h * 0.78), control: CGPoint(x: w * 0.10, y: h * 0.70))
        p.closeSubpath()
        return p
    }
}

struct SnowflakeGlyph: View {
    let size: CGFloat
    let stroke: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { idx in
                Capsule()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: lineWidth * 1.4, height: size)
                    .overlay(Capsule().stroke(stroke, lineWidth: max(0.8, lineWidth * 0.38)))
                    .rotationEffect(.degrees(Double(idx) * 60))
            }
            Circle()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: size * 0.26, height: size * 0.26)
                .overlay(Circle().stroke(stroke, lineWidth: max(0.8, lineWidth * 0.38)))
        }
        .frame(width: size, height: size)
    }
}

struct StorybookSunGlyph: View {
    let size: CGFloat
    let stroke: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { idx in
                Capsule()
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: max(3, size * 0.10), height: size * 0.20)
                    .overlay(Capsule().stroke(stroke, lineWidth: max(1.0, lineWidth * 0.55)))
                    .offset(y: -size * 0.43)
                    .rotationEffect(.degrees(Double(idx) * 45))
            }
            Circle()
                .fill(CalmColors.accentOchre.color)
                .frame(width: size * 0.56, height: size * 0.56)
                .overlay(Circle().stroke(stroke, lineWidth: lineWidth))
        }
        .frame(width: size, height: size)
    }
}

struct StorybookPineTree: View {
    let width: CGFloat
    let height: CGFloat
    let stroke: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            // Sturdy wooden trunk
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: width * 0.20, height: height * 0.24)
                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(stroke, lineWidth: lineWidth))
                .position(x: width * 0.5, y: height * 0.87)

            // 3 tiered scalloped evergreen boughs with soft snow caps
            tier(tierWidth: width * 0.92, tierHeight: height * 0.34, y: height * 0.63)
            tier(tierWidth: width * 0.72, tierHeight: height * 0.30, y: height * 0.44)
            tier(tierWidth: width * 0.52, tierHeight: height * 0.28, y: height * 0.25)
        }
        .frame(width: width, height: height)
    }

    @ViewBuilder
    private func tier(tierWidth: CGFloat, tierHeight: CGFloat, y: CGFloat) -> some View {
        let bough = Path { p in
            p.move(to: CGPoint(x: tierWidth * 0.5, y: 0))
            p.addQuadCurve(to: CGPoint(x: tierWidth * 0.95, y: tierHeight * 0.86), control: CGPoint(x: tierWidth * 0.82, y: tierHeight * 0.50))
            p.addQuadCurve(to: CGPoint(x: tierWidth * 0.5, y: tierHeight * 0.94), control: CGPoint(x: tierWidth * 0.72, y: tierHeight))
            p.addQuadCurve(to: CGPoint(x: tierWidth * 0.05, y: tierHeight * 0.86), control: CGPoint(x: tierWidth * 0.28, y: tierHeight))
            p.addQuadCurve(to: CGPoint(x: tierWidth * 0.5, y: 0), control: CGPoint(x: tierWidth * 0.18, y: tierHeight * 0.50))
            p.closeSubpath()
        }
        let snowCap = Path { p in
            p.move(to: CGPoint(x: tierWidth * 0.5, y: 0))
            p.addQuadCurve(to: CGPoint(x: tierWidth * 0.72, y: tierHeight * 0.40), control: CGPoint(x: tierWidth * 0.64, y: tierHeight * 0.20))
            p.addQuadCurve(to: CGPoint(x: tierWidth * 0.50, y: tierHeight * 0.34), control: CGPoint(x: tierWidth * 0.60, y: tierHeight * 0.46))
            p.addQuadCurve(to: CGPoint(x: tierWidth * 0.28, y: tierHeight * 0.40), control: CGPoint(x: tierWidth * 0.40, y: tierHeight * 0.46))
            p.addQuadCurve(to: CGPoint(x: tierWidth * 0.5, y: 0), control: CGPoint(x: tierWidth * 0.36, y: tierHeight * 0.20))
            p.closeSubpath()
        }
        ZStack {
            bough
                .fill(CalmColors.accentSage.color)
                .overlay(bough.stroke(stroke, style: StrokeStyle(lineWidth: lineWidth, lineJoin: .round)))
            snowCap
                .fill(CalmColors.surfaceTile.color)
                .overlay(snowCap.stroke(stroke, style: StrokeStyle(lineWidth: max(1.0, lineWidth * 0.65), lineJoin: .round)))
        }
        .frame(width: tierWidth, height: tierHeight)
        .position(x: width * 0.5, y: y)
    }
}

struct RubberDuckView: View {
    let size: CGFloat
    let stroke: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            // Curved floating body
            Path { p in
                p.move(to: CGPoint(x: size * 0.14, y: size * 0.66))
                p.addQuadCurve(to: CGPoint(x: size * 0.24, y: size * 0.46), control: CGPoint(x: size * 0.08, y: size * 0.50))
                p.addQuadCurve(to: CGPoint(x: size * 0.72, y: size * 0.50), control: CGPoint(x: size * 0.48, y: size * 0.44))
                p.addCurve(to: CGPoint(x: size * 0.80, y: size * 0.78), control1: CGPoint(x: size * 0.86, y: size * 0.56), control2: CGPoint(x: size * 0.88, y: size * 0.72))
                p.addQuadCurve(to: CGPoint(x: size * 0.22, y: size * 0.78), control: CGPoint(x: size * 0.50, y: size * 0.86))
                p.closeSubpath()
            }
            .fill(CalmColors.accentOchre.color)
            .overlay(
                Path { p in
                    p.move(to: CGPoint(x: size * 0.14, y: size * 0.66))
                    p.addQuadCurve(to: CGPoint(x: size * 0.24, y: size * 0.46), control: CGPoint(x: size * 0.08, y: size * 0.50))
                    p.addQuadCurve(to: CGPoint(x: size * 0.72, y: size * 0.50), control: CGPoint(x: size * 0.48, y: size * 0.44))
                    p.addCurve(to: CGPoint(x: size * 0.80, y: size * 0.78), control1: CGPoint(x: size * 0.86, y: size * 0.56), control2: CGPoint(x: size * 0.88, y: size * 0.72))
                    p.addQuadCurve(to: CGPoint(x: size * 0.22, y: size * 0.78), control: CGPoint(x: size * 0.50, y: size * 0.86))
                    p.closeSubpath()
                }
                .stroke(stroke, style: StrokeStyle(lineWidth: lineWidth, lineJoin: .round))
            )

            // Folded wing arc
            Path { p in
                p.move(to: CGPoint(x: size * 0.34, y: size * 0.64))
                p.addQuadCurve(to: CGPoint(x: size * 0.60, y: size * 0.60), control: CGPoint(x: size * 0.48, y: size * 0.76))
            }
            .stroke(stroke, style: StrokeStyle(lineWidth: max(1.3, lineWidth * 0.75), lineCap: .round))

            // Terracotta bill
            Ellipse()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: size * 0.22, height: size * 0.12)
                .overlay(Ellipse().stroke(stroke, lineWidth: max(1.2, lineWidth * 0.75)))
                .position(x: size * 0.80, y: size * 0.36)

            // Rounded head
            Circle()
                .fill(CalmColors.accentOchre.color)
                .frame(width: size * 0.34, height: size * 0.34)
                .overlay(Circle().stroke(stroke, lineWidth: lineWidth))
                .position(x: size * 0.64, y: size * 0.34)

            // Dot eye
            Circle()
                .fill(stroke)
                .frame(width: size * 0.06, height: size * 0.06)
                .position(x: size * 0.69, y: size * 0.31)
        }
        .frame(width: size, height: size)
    }
}

struct MiniSnowmanView: View {
    let size: CGFloat
    let stroke: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            // Lower snowball
            Circle()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: size * 0.56, height: size * 0.56)
                .overlay(Circle().stroke(stroke, lineWidth: lineWidth))
                .position(x: size * 0.5, y: size * 0.70)

            // Cozy terracotta scarf band + tail
            Path { p in
                p.move(to: CGPoint(x: size * 0.62, y: size * 0.48))
                p.addQuadCurve(to: CGPoint(x: size * 0.78, y: size * 0.66), control: CGPoint(x: size * 0.74, y: size * 0.52))
            }
            .stroke(CalmColors.accentTerracotta.color, style: StrokeStyle(lineWidth: size * 0.10, lineCap: .round))
            Capsule()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: size * 0.42, height: size * 0.11)
                .overlay(Capsule().stroke(stroke, lineWidth: max(1.2, lineWidth * 0.75)))
                .position(x: size * 0.5, y: size * 0.47)

            // Upper head snowball
            Circle()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: size * 0.40, height: size * 0.40)
                .overlay(Circle().stroke(stroke, lineWidth: lineWidth))
                .position(x: size * 0.5, y: size * 0.28)

            // Dot eyes
            Circle().fill(stroke).frame(width: size * 0.055, height: size * 0.055)
                .position(x: size * 0.43, y: size * 0.24)
            Circle().fill(stroke).frame(width: size * 0.055, height: size * 0.055)
                .position(x: size * 0.57, y: size * 0.24)

            // Tiny terracotta carrot nose
            Path { p in
                p.move(to: CGPoint(x: size * 0.50, y: size * 0.28))
                p.addLine(to: CGPoint(x: size * 0.66, y: size * 0.30))
                p.addLine(to: CGPoint(x: size * 0.50, y: size * 0.33))
                p.closeSubpath()
            }
            .fill(CalmColors.accentTerracotta.color)
            .overlay(
                Path { p in
                    p.move(to: CGPoint(x: size * 0.50, y: size * 0.28))
                    p.addLine(to: CGPoint(x: size * 0.66, y: size * 0.30))
                    p.addLine(to: CGPoint(x: size * 0.50, y: size * 0.33))
                    p.closeSubpath()
                }
                .stroke(stroke, lineWidth: max(0.9, lineWidth * 0.55))
            )

            // Gentle curved smile
            Path { p in
                p.move(to: CGPoint(x: size * 0.43, y: size * 0.37))
                p.addQuadCurve(to: CGPoint(x: size * 0.57, y: size * 0.37), control: CGPoint(x: size * 0.50, y: size * 0.42))
            }
            .stroke(stroke, style: StrokeStyle(lineWidth: max(1.1, lineWidth * 0.65), lineCap: .round))
        }
        .frame(width: size, height: size)
    }
}

struct OceanWaveCrestView: View {
    let width: CGFloat
    let height: CGFloat
    let stroke: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            let bodyPath = Path { p in
                p.move(to: CGPoint(x: 0, y: height * 0.62))
                p.addCurve(to: CGPoint(x: width * 0.46, y: height * 0.24), control1: CGPoint(x: width * 0.14, y: height * 0.58), control2: CGPoint(x: width * 0.28, y: height * 0.22))
                p.addCurve(to: CGPoint(x: width * 0.66, y: height * 0.52), control1: CGPoint(x: width * 0.58, y: height * 0.24), control2: CGPoint(x: width * 0.68, y: height * 0.36))
                p.addCurve(to: CGPoint(x: width, y: height * 0.62), control1: CGPoint(x: width * 0.78, y: height * 0.48), control2: CGPoint(x: width * 0.90, y: height * 0.62))
                p.addLine(to: CGPoint(x: width, y: height))
                p.addLine(to: CGPoint(x: 0, y: height))
                p.closeSubpath()
            }
            bodyPath
                .fill(CalmColors.accentDustySky.color)
                .overlay(bodyPath.stroke(stroke, style: StrokeStyle(lineWidth: lineWidth, lineJoin: .round)))

            // Soft foam curl along the crest
            Path { p in
                p.move(to: CGPoint(x: width * 0.36, y: height * 0.30))
                p.addCurve(to: CGPoint(x: width * 0.64, y: height * 0.48), control1: CGPoint(x: width * 0.48, y: height * 0.22), control2: CGPoint(x: width * 0.62, y: height * 0.30))
            }
            .stroke(CalmColors.surfaceTile.color, style: StrokeStyle(lineWidth: max(3.5, height * 0.11), lineCap: .round))
        }
        .frame(width: width, height: height)
    }
}

struct StorybookBirchTree: View {
    let width: CGFloat
    let height: CGFloat
    let leafStep: Int
    let reduceMotion: Bool
    let stroke: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            // Soft rounded leafy crown
            SoftCloudShape()
                .fill(CalmColors.accentSage.color.opacity(0.85))
                .frame(width: width * 0.88, height: height * 0.42)
                .overlay(SoftCloudShape().stroke(stroke, lineWidth: lineWidth))
                .position(x: width * 0.5, y: height * 0.26)

            // Tapered slender white birch trunk
            let trunk = Path { p in
                p.move(to: CGPoint(x: width * 0.42, y: height * 0.90))
                p.addQuadCurve(to: CGPoint(x: width * 0.44, y: height * 0.32), control: CGPoint(x: width * 0.46, y: height * 0.62))
                p.addLine(to: CGPoint(x: width * 0.54, y: height * 0.32))
                p.addQuadCurve(to: CGPoint(x: width * 0.60, y: height * 0.90), control: CGPoint(x: width * 0.54, y: height * 0.62))
                p.closeSubpath()
            }
            trunk
                .fill(CalmColors.surfaceTile.color)
                .overlay(trunk.stroke(stroke, style: StrokeStyle(lineWidth: lineWidth, lineJoin: .round)))

            // Soft Y-branches
            Path { p in
                p.move(to: CGPoint(x: width * 0.46, y: height * 0.48))
                p.addLine(to: CGPoint(x: width * 0.32, y: height * 0.36))
                p.move(to: CGPoint(x: width * 0.53, y: height * 0.42))
                p.addLine(to: CGPoint(x: width * 0.68, y: height * 0.32))
            }
            .stroke(stroke, style: StrokeStyle(lineWidth: max(1.6, lineWidth * 0.8), lineCap: .round))

            // Horizontal inkPrimary bark dashes
            VStack(spacing: height * 0.08) {
                Capsule().fill(stroke).frame(width: width * 0.09, height: 2.2).offset(x: -width * 0.01)
                Capsule().fill(stroke).frame(width: width * 0.07, height: 2.2).offset(x: width * 0.02)
                Capsule().fill(stroke).frame(width: width * 0.10, height: 2.2).offset(x: -width * 0.01)
                Capsule().fill(stroke).frame(width: width * 0.08, height: 2.2).offset(x: width * 0.01)
            }
            .position(x: width * 0.50, y: height * 0.64)

            // 3 distinct organic leaf Paths (flutter to pile on step 1, lift gently on step 0)
            let leafY: CGFloat = reduceMotion ? height * 0.34 : (leafStep == 1 ? height * 0.88 : height * 0.34)
            let leafOpacity: Double = (reduceMotion && leafStep == 1) ? 0.55 : 1.0
            HStack(spacing: width * 0.08) {
                OrganicLeafShape()
                    .fill(CalmColors.accentOchre.color)
                    .frame(width: width * 0.22, height: height * 0.12)
                    .overlay(OrganicLeafShape().stroke(stroke, lineWidth: max(1.2, lineWidth * 0.7)))
                    .rotationEffect(.degrees(leafStep == 1 && !reduceMotion ? -18 : -28))
                OrganicLeafShape()
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: width * 0.20, height: height * 0.11)
                    .overlay(OrganicLeafShape().stroke(stroke, lineWidth: max(1.2, lineWidth * 0.7)))
                    .rotationEffect(.degrees(leafStep == 1 && !reduceMotion ? 10 : 22))
                OrganicLeafShape()
                    .fill(CalmColors.accentSage.color)
                    .frame(width: width * 0.22, height: height * 0.12)
                    .overlay(OrganicLeafShape().stroke(stroke, lineWidth: max(1.2, lineWidth * 0.7)))
                    .rotationEffect(.degrees(leafStep == 1 && !reduceMotion ? 24 : -12))
            }
            .opacity(leafOpacity)
            .position(x: width * 0.50, y: leafY)
        }
        .frame(width: width, height: height)
    }
}

// MARK: - 12 Distinct Clothing Silhouettes (Unmistakable at 64pt)

public struct ClothingItemIllustration: View {
    public let item: ClothingItem
    public var isFlippedInWind: Bool = false
    public var strokeWidth: CGFloat = 2.5

    public init(item: ClothingItem, isFlippedInWind: Bool = false, strokeWidth: CGFloat = 2.5) {
        self.item = item
        self.isFlippedInWind = isFlippedInWind
        self.strokeWidth = strokeWidth
    }

    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let s = min(w, h)
            let ink = CalmColors.inkPrimary.color
            let lw = min(strokeWidth, max(1.6, s * 0.042))

            ZStack {
                switch item {
                case .umbrella:
                    umbrellaView(s: s, ink: ink, lw: lw)
                case .knitBeanie:
                    knitBeanieView(s: s, ink: ink, lw: lw)
                case .sunHat:
                    sunHatView(s: s, ink: ink, lw: lw)
                case .pinwheel:
                    pinwheelView(s: s, ink: ink, lw: lw)
                case .raincoat:
                    raincoatView(s: s, ink: ink, lw: lw)
                case .winterCoat:
                    winterCoatView(s: s, ink: ink, lw: lw)
                case .windbreaker:
                    windbreakerView(s: s, ink: ink, lw: lw)
                case .swimsuit:
                    swimsuitView(s: s, ink: ink, lw: lw)
                case .rainBoots:
                    rainBootsView(s: s, ink: ink, lw: lw)
                case .snowBoots:
                    snowBootsView(s: s, ink: ink, lw: lw)
                case .sandals:
                    sandalsView(s: s, ink: ink, lw: lw)
                case .trailSneakers:
                    trailSneakersView(s: s, ink: ink, lw: lw)
                }
            }
            .frame(width: w, height: h)
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func umbrellaView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        let cw = s * 0.78
        let ch = s * 0.36
        ZStack {
            // Curved J-handle
            Path { p in
                p.move(to: CGPoint(x: s * 0.5, y: s * 0.34))
                p.addLine(to: CGPoint(x: s * 0.5, y: s * 0.78))
                p.addArc(center: CGPoint(x: s * 0.42, y: s * 0.78), radius: s * 0.08, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
            }
            .stroke(ink, style: StrokeStyle(lineWidth: lw * 1.15, lineCap: .round, lineJoin: .round))

            // Canopy (flips inside-out briefly in wind!)
            let canopy = Path { p in
                if isFlippedInWind {
                    p.move(to: CGPoint(x: (s - cw) / 2, y: s * 0.32))
                    p.addQuadCurve(to: CGPoint(x: s * 0.5, y: s * 0.56), control: CGPoint(x: s * 0.28, y: s * 0.54))
                    p.addQuadCurve(to: CGPoint(x: (s + cw) / 2, y: s * 0.32), control: CGPoint(x: s * 0.72, y: s * 0.54))
                    p.addQuadCurve(to: CGPoint(x: s * 0.5, y: s * 0.42), control: CGPoint(x: s * 0.70, y: s * 0.40))
                    p.addQuadCurve(to: CGPoint(x: (s - cw) / 2, y: s * 0.32), control: CGPoint(x: s * 0.30, y: s * 0.40))
                    p.closeSubpath()
                } else {
                    p.move(to: CGPoint(x: (s - cw) / 2, y: s * 0.46))
                    p.addArc(center: CGPoint(x: s * 0.5, y: s * 0.46), radius: cw / 2, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
                    let seg = cw / 3
                    let startX = (s - cw) / 2
                    p.addQuadCurve(to: CGPoint(x: startX + seg * 2, y: s * 0.46), control: CGPoint(x: startX + seg * 2.5, y: s * 0.40))
                    p.addQuadCurve(to: CGPoint(x: startX + seg, y: s * 0.46), control: CGPoint(x: startX + seg * 1.5, y: s * 0.40))
                    p.addQuadCurve(to: CGPoint(x: startX, y: s * 0.46), control: CGPoint(x: startX + seg * 0.5, y: s * 0.40))
                    p.closeSubpath()
                }
            }
            canopy
                .fill(CalmColors.accentSoftPlum.color)
                .overlay(canopy.stroke(ink, style: StrokeStyle(lineWidth: lw, lineJoin: .round)))

            // Scalloped ochre rim accent
            if !isFlippedInWind {
                Path { p in
                    let startX = (s - cw) / 2 + s * 0.04
                    let endX = (s + cw) / 2 - s * 0.04
                    p.move(to: CGPoint(x: startX, y: s * 0.42))
                    p.addQuadCurve(to: CGPoint(x: endX, y: s * 0.42), control: CGPoint(x: s * 0.5, y: s * 0.34))
                }
                .stroke(CalmColors.accentOchre.color, style: StrokeStyle(lineWidth: lw * 1.4, lineCap: .round))
            }

            // Tip
            Circle()
                .fill(CalmColors.accentOchre.color)
                .frame(width: s * 0.09, height: s * 0.09)
                .overlay(Circle().stroke(ink, lineWidth: lw * 0.8))
                .position(x: s * 0.5, y: isFlippedInWind ? s * 0.56 : s * 0.46 - ch)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func knitBeanieView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: s * 0.22, height: s * 0.22)
                .overlay(Circle().stroke(ink, lineWidth: lw))
                .position(x: s * 0.5, y: s * 0.20)

            let dome = Path { p in
                p.move(to: CGPoint(x: s * 0.18, y: s * 0.62))
                p.addCurve(to: CGPoint(x: s * 0.5, y: s * 0.26), control1: CGPoint(x: s * 0.18, y: s * 0.36), control2: CGPoint(x: s * 0.34, y: s * 0.26))
                p.addCurve(to: CGPoint(x: s * 0.82, y: s * 0.62), control1: CGPoint(x: s * 0.66, y: s * 0.26), control2: CGPoint(x: s * 0.82, y: s * 0.36))
                p.closeSubpath()
            }
            dome
                .fill(CalmColors.accentTerracotta.color)
                .overlay(dome.stroke(ink, lineWidth: lw))

            RoundedRectangle(cornerRadius: s * 0.10, style: .continuous)
                .fill(CalmColors.surfaceTile.color)
                .frame(width: s * 0.72, height: s * 0.21)
                .overlay(
                    HStack(spacing: s * 0.11) {
                        ForEach(0..<4, id: \.self) { _ in
                            Capsule().fill(ink.opacity(0.45)).frame(width: lw * 0.8, height: s * 0.12)
                        }
                    }
                )
                .overlay(RoundedRectangle(cornerRadius: s * 0.10, style: .continuous).stroke(ink, lineWidth: lw))
                .position(x: s * 0.5, y: s * 0.68)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func sunHatView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        ZStack {
            Ellipse()
                .fill(CalmColors.accentOchre.color)
                .frame(width: s * 0.80, height: s * 0.26)
                .overlay(Ellipse().stroke(ink, lineWidth: lw))
                .position(x: s * 0.5, y: s * 0.63)

            let crown = Path { p in
                p.move(to: CGPoint(x: s * 0.29, y: s * 0.59))
                p.addCurve(to: CGPoint(x: s * 0.5, y: s * 0.26), control1: CGPoint(x: s * 0.28, y: s * 0.34), control2: CGPoint(x: s * 0.38, y: s * 0.26))
                p.addCurve(to: CGPoint(x: s * 0.71, y: s * 0.59), control1: CGPoint(x: s * 0.62, y: s * 0.26), control2: CGPoint(x: s * 0.72, y: s * 0.34))
                p.closeSubpath()
            }
            crown
                .fill(CalmColors.accentOchre.color)
                .overlay(crown.stroke(ink, lineWidth: lw))

            RoundedRectangle(cornerRadius: s * 0.04, style: .continuous)
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: s * 0.43, height: s * 0.09)
                .overlay(RoundedRectangle(cornerRadius: s * 0.04, style: .continuous).stroke(ink, lineWidth: lw * 0.85))
                .position(x: s * 0.5, y: s * 0.55)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func pinwheelView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: s * 0.04)
                .fill(CalmColors.surfaceSubtle.color)
                .frame(width: s * 0.09, height: s * 0.50)
                .overlay(RoundedRectangle(cornerRadius: s * 0.04).stroke(ink, lineWidth: lw * 0.9))
                .position(x: s * 0.5, y: s * 0.66)

            ForEach(0..<4, id: \.self) { idx in
                let isPlum = idx.isMultiple(of: 2)
                Capsule()
                    .fill(isPlum ? CalmColors.accentSoftPlum.color : CalmColors.accentOchre.color)
                    .frame(width: s * 0.24, height: s * 0.30)
                    .overlay(Capsule().stroke(ink, lineWidth: lw * 0.9))
                    .offset(y: -s * 0.16)
                    .rotationEffect(.degrees(Double(idx) * 90 + 20))
                    .position(x: s * 0.5, y: s * 0.38)
            }

            Circle()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: s * 0.15, height: s * 0.15)
                .overlay(Circle().stroke(ink, lineWidth: lw))
                .position(x: s * 0.5, y: s * 0.38)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func raincoatView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        ZStack {
            let coatPath = Path { p in
                p.move(to: CGPoint(x: s * 0.36, y: s * 0.24))
                p.addQuadCurve(to: CGPoint(x: s * 0.5, y: s * 0.10), control: CGPoint(x: s * 0.38, y: s * 0.10))
                p.addQuadCurve(to: CGPoint(x: s * 0.64, y: s * 0.24), control: CGPoint(x: s * 0.62, y: s * 0.10))
                p.addLine(to: CGPoint(x: s * 0.84, y: s * 0.44))
                p.addLine(to: CGPoint(x: s * 0.74, y: s * 0.52))
                p.addLine(to: CGPoint(x: s * 0.68, y: s * 0.45))
                p.addLine(to: CGPoint(x: s * 0.78, y: s * 0.86))
                p.addQuadCurve(to: CGPoint(x: s * 0.22, y: s * 0.86), control: CGPoint(x: s * 0.5, y: s * 0.92))
                p.addLine(to: CGPoint(x: s * 0.32, y: s * 0.45))
                p.addLine(to: CGPoint(x: s * 0.26, y: s * 0.52))
                p.addLine(to: CGPoint(x: s * 0.16, y: s * 0.44))
                p.closeSubpath()
            }
            coatPath
                .fill(CalmColors.accentOchre.color)
                .overlay(coatPath.stroke(ink, style: StrokeStyle(lineWidth: lw, lineJoin: .round)))

            VStack(spacing: s * 0.10) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .fill(CalmColors.accentTerracotta.color)
                        .frame(width: s * 0.10, height: s * 0.10)
                        .overlay(Circle().stroke(ink, lineWidth: lw * 0.75))
                }
            }
            .position(x: s * 0.5, y: s * 0.58)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func winterCoatView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        ZStack {
            let path = Path { p in
                p.move(to: CGPoint(x: s * 0.30, y: s * 0.24))
                p.addLine(to: CGPoint(x: s * 0.70, y: s * 0.24))
                p.addQuadCurve(to: CGPoint(x: s * 0.86, y: s * 0.48), control: CGPoint(x: s * 0.86, y: s * 0.30))
                p.addLine(to: CGPoint(x: s * 0.76, y: s * 0.56))
                p.addLine(to: CGPoint(x: s * 0.72, y: s * 0.48))
                p.addLine(to: CGPoint(x: s * 0.73, y: s * 0.84))
                p.addQuadCurve(to: CGPoint(x: s * 0.27, y: s * 0.84), control: CGPoint(x: s * 0.5, y: s * 0.88))
                p.addLine(to: CGPoint(x: s * 0.28, y: s * 0.48))
                p.addLine(to: CGPoint(x: s * 0.24, y: s * 0.56))
                p.addLine(to: CGPoint(x: s * 0.14, y: s * 0.48))
                p.addQuadCurve(to: CGPoint(x: s * 0.30, y: s * 0.24), control: CGPoint(x: s * 0.14, y: s * 0.30))
                p.closeSubpath()
            }
            path
                .fill(CalmColors.accentDustySky.color)
                .overlay(path.stroke(ink, style: StrokeStyle(lineWidth: lw, lineJoin: .round)))

            VStack(spacing: s * 0.14) {
                Capsule().fill(ink.opacity(0.45)).frame(width: s * 0.40, height: lw * 0.8)
                Capsule().fill(ink.opacity(0.45)).frame(width: s * 0.42, height: lw * 0.8)
            }
            .position(x: s * 0.5, y: s * 0.58)

            Capsule()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: s * 0.42, height: s * 0.15)
                .overlay(Capsule().stroke(ink, lineWidth: lw * 0.9))
                .position(x: s * 0.5, y: s * 0.23)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func windbreakerView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        ZStack {
            let path = Path { p in
                p.move(to: CGPoint(x: s * 0.34, y: s * 0.20))
                p.addLine(to: CGPoint(x: s * 0.66, y: s * 0.20))
                p.addLine(to: CGPoint(x: s * 0.86, y: s * 0.44))
                p.addLine(to: CGPoint(x: s * 0.75, y: s * 0.54))
                p.addLine(to: CGPoint(x: s * 0.68, y: s * 0.46))
                p.addLine(to: CGPoint(x: s * 0.68, y: s * 0.76))
                p.addLine(to: CGPoint(x: s * 0.32, y: s * 0.76))
                p.addLine(to: CGPoint(x: s * 0.32, y: s * 0.46))
                p.addLine(to: CGPoint(x: s * 0.25, y: s * 0.54))
                p.addLine(to: CGPoint(x: s * 0.14, y: s * 0.44))
                p.closeSubpath()
            }
            path
                .fill(CalmColors.accentSage.color)
                .overlay(path.stroke(ink, style: StrokeStyle(lineWidth: lw, lineJoin: .round)))

            Path { p in
                p.move(to: CGPoint(x: s * 0.50, y: s * 0.20))
                p.addLine(to: CGPoint(x: s * 0.50, y: s * 0.76))
            }
            .stroke(ink, lineWidth: lw * 0.9)

            RoundedRectangle(cornerRadius: s * 0.04)
                .fill(CalmColors.accentOchre.color)
                .frame(width: s * 0.36, height: s * 0.10)
                .overlay(RoundedRectangle(cornerRadius: s * 0.04).stroke(ink, lineWidth: lw * 0.85))
                .position(x: s * 0.5, y: s * 0.72)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func swimsuitView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        ZStack {
            let path = Path { p in
                p.move(to: CGPoint(x: s * 0.32, y: s * 0.20))
                p.addLine(to: CGPoint(x: s * 0.38, y: s * 0.20))
                p.addQuadCurve(to: CGPoint(x: s * 0.62, y: s * 0.20), control: CGPoint(x: s * 0.5, y: s * 0.36))
                p.addLine(to: CGPoint(x: s * 0.68, y: s * 0.20))
                p.addLine(to: CGPoint(x: s * 0.72, y: s * 0.62))
                p.addQuadCurve(to: CGPoint(x: s * 0.56, y: s * 0.82), control: CGPoint(x: s * 0.60, y: s * 0.68))
                p.addLine(to: CGPoint(x: s * 0.44, y: s * 0.82))
                p.addQuadCurve(to: CGPoint(x: s * 0.28, y: s * 0.62), control: CGPoint(x: s * 0.40, y: s * 0.68))
                p.closeSubpath()
            }
            path
                .fill(CalmColors.accentSage.color)
                .overlay(path.stroke(ink, style: StrokeStyle(lineWidth: lw, lineJoin: .round)))

            Capsule()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: s * 0.36, height: s * 0.11)
                .overlay(Capsule().stroke(ink, lineWidth: lw * 0.7))
                .position(x: s * 0.5, y: s * 0.49)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func rainBootsView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        HStack(spacing: s * 0.06) {
            SingleRainBootShape()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: s * 0.38, height: s * 0.66)
                .overlay(SingleRainBootShape().stroke(ink, lineWidth: lw))
            SingleRainBootShape()
                .fill(CalmColors.accentTerracotta.color)
                .frame(width: s * 0.38, height: s * 0.66)
                .overlay(SingleRainBootShape().stroke(ink, lineWidth: lw))
                .scaleEffect(x: -1, y: 1)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func snowBootsView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        HStack(spacing: s * 0.06) {
            ForEach(0..<2, id: \.self) { idx in
                ZStack {
                    SingleRainBootShape()
                        .fill(CalmColors.accentSoftPlum.color)
                        .frame(width: s * 0.38, height: s * 0.60)
                        .overlay(SingleRainBootShape().stroke(ink, lineWidth: lw))
                        .scaleEffect(x: idx == 1 ? -1 : 1, y: 1)

                    Capsule()
                        .fill(CalmColors.surfaceTile.color)
                        .frame(width: s * 0.28, height: s * 0.15)
                        .overlay(Capsule().stroke(ink, lineWidth: lw * 0.85))
                        .offset(x: idx == 1 ? s * 0.03 : -s * 0.03, y: -s * 0.21)
                }
            }
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func sandalsView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        HStack(spacing: s * 0.08) {
            ForEach(0..<2, id: \.self) { _ in
                ZStack {
                    // Open rounded sandal footbed
                    Capsule()
                        .fill(CalmColors.accentOchre.color)
                        .frame(width: s * 0.34, height: s * 0.62)
                        .overlay(Capsule().stroke(ink, lineWidth: lw))

                    // Two soft terracotta arch straps
                    VStack(spacing: s * 0.12) {
                        Capsule()
                            .fill(CalmColors.accentTerracotta.color)
                            .frame(width: s * 0.36, height: s * 0.10)
                            .overlay(Capsule().stroke(ink, lineWidth: lw * 0.8))
                        Capsule()
                            .fill(CalmColors.accentTerracotta.color)
                            .frame(width: s * 0.36, height: s * 0.10)
                            .overlay(Capsule().stroke(ink, lineWidth: lw * 0.8))
                    }
                    .offset(y: -s * 0.03)
                }
            }
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func trailSneakersView(s: CGFloat, ink: Color, lw: CGFloat) -> some View {
        HStack(spacing: s * 0.04) {
            ForEach(0..<2, id: \.self) { idx in
                singleSneaker(w: s * 0.44, h: s * 0.44, ink: ink, lw: lw * 0.9)
                    .scaleEffect(x: idx == 1 ? -1 : 1, y: 1)
            }
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func singleSneaker(w: CGFloat, h: CGFloat, ink: Color, lw: CGFloat) -> some View {
        ZStack {
            let path = Path { p in
                p.move(to: CGPoint(x: w * 0.08, y: h * 0.78))
                p.addLine(to: CGPoint(x: w * 0.08, y: h * 0.32))
                p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.24))
                p.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.58), control: CGPoint(x: w * 0.68, y: h * 0.40))
                p.addQuadCurve(to: CGPoint(x: w * 0.88, y: h * 0.82), control: CGPoint(x: w * 0.96, y: h * 0.78))
                p.addLine(to: CGPoint(x: w * 0.10, y: h * 0.82))
                p.closeSubpath()
            }
            path
                .fill(CalmColors.accentOchre.color)
                .overlay(path.stroke(ink, style: StrokeStyle(lineWidth: lw, lineJoin: .round)))

            Capsule()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: w * 0.82, height: h * 0.16)
                .overlay(Capsule().stroke(ink, lineWidth: lw * 0.85))
                .position(x: w * 0.50, y: h * 0.79)

            // Twin lace arcs
            HStack(spacing: w * 0.06) {
                Capsule().fill(CalmColors.surfaceTile.color).frame(width: w * 0.09, height: h * 0.20)
                    .overlay(Capsule().stroke(ink, lineWidth: max(0.9, lw * 0.65)))
                    .rotationEffect(.degrees(22))
                Capsule().fill(CalmColors.surfaceTile.color).frame(width: w * 0.09, height: h * 0.20)
                    .overlay(Capsule().stroke(ink, lineWidth: max(0.9, lw * 0.65)))
                    .rotationEffect(.degrees(22))
            }
            .position(x: w * 0.52, y: h * 0.46)
        }
        .frame(width: w, height: h)
    }
}

// MARK: - Big Weather Window Vista (Indoor, 100% Still at Rest)

public struct WeatherWindowSceneView: View {
    public let weather: WeatherRound
    public let isAnimating: Bool
    public let reduceMotion: Bool

    public init(weather: WeatherRound, isAnimating: Bool, reduceMotion: Bool) {
        self.weather = weather
        self.isAnimating = isAnimating
        self.reduceMotion = reduceMotion
    }

    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let ink = CalmColors.inkPrimary.color
            let lw: CGFloat = 2.5

            ZStack {
                RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous)
                    .fill(skyColor)

                switch weather {
                case .rain:
                    rainVista(w: w, h: h, ink: ink, lw: lw)
                case .snow:
                    snowVista(w: w, h: h, ink: ink, lw: lw)
                case .beach:
                    beachVista(w: w, h: h, ink: ink, lw: lw)
                case .wind:
                    windVista(w: w, h: h, ink: ink, lw: lw)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous)
                    .stroke(CalmColors.surfaceTile.color, lineWidth: 5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous)
                    .stroke(ink, lineWidth: lw)
            )
        }
        .animation(
            .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.60),
            value: isAnimating
        )
    }

    private var skyColor: Color {
        switch weather {
        case .rain: return CalmColors.accentDustySkyTint.color
        case .snow: return CalmColors.accentDustySkyTint.color
        case .beach: return CalmColors.accentOchreTint.color
        case .wind: return CalmColors.accentSageTint.color
        }
    }

    @ViewBuilder
    private func rainVista(w: CGFloat, h: CGFloat, ink: Color, lw: CGFloat) -> some View {
        Ellipse()
            .fill(CalmColors.accentSage.color.opacity(0.65))
            .frame(width: w * 1.15, height: h * 0.42)
            .position(x: w * 0.5, y: h * 0.94)

        Ellipse()
            .fill(CalmColors.accentDustySky.color)
            .frame(width: w * 0.46, height: h * 0.14)
            .overlay(Ellipse().stroke(ink, lineWidth: lw * 0.7))
            .scaleEffect(isAnimating && !reduceMotion ? 1.08 : 1.0)
            .position(x: w * 0.52, y: h * 0.85)

        SoftCloudShape()
            .fill(CalmColors.surfaceTile.color)
            .frame(width: w * 0.54, height: h * 0.30)
            .overlay(SoftCloudShape().stroke(ink, lineWidth: lw * 0.85))
            .position(x: w * 0.48, y: h * 0.28)

        HStack(spacing: w * 0.11) {
            ForEach(0..<3, id: \.self) { i in
                RaindropShape()
                    .fill(CalmColors.accentDustySky.color)
                    .frame(width: w * 0.06, height: h * 0.14)
                    .rotationEffect(.degrees(14))
                    .offset(y: isAnimating && !reduceMotion ? h * 0.14 : CGFloat(i % 2) * h * 0.05)
                    .opacity(isAnimating && reduceMotion ? 0.55 : 1.0)
            }
        }
        .position(x: w * 0.49, y: h * 0.56)
    }

    @ViewBuilder
    private func snowVista(w: CGFloat, h: CGFloat, ink: Color, lw: CGFloat) -> some View {
        Ellipse()
            .fill(CalmColors.surfaceTile.color)
            .frame(width: w * 1.15, height: h * 0.40)
            .overlay(Ellipse().stroke(ink, lineWidth: lw * 0.7))
            .position(x: w * 0.5, y: h * 0.94)

        // 3-tiered snow-capped pine tree
        StorybookPineTree(width: w * 0.34, height: h * 0.54, stroke: ink, lineWidth: lw * 0.75)
            .position(x: w * 0.75, y: h * 0.58)

        SoftCloudShape()
            .fill(CalmColors.surfaceTile.color)
            .frame(width: w * 0.50, height: h * 0.28)
            .overlay(SoftCloudShape().stroke(ink, lineWidth: lw * 0.8))
            .position(x: w * 0.34, y: h * 0.25)

        // True 6-branch rounded snowflakes
        HStack(spacing: w * 0.09) {
            ForEach(0..<3, id: \.self) { i in
                SnowflakeGlyph(size: min(w, h) * 0.14, stroke: ink, lineWidth: 2.2)
                    .offset(y: isAnimating && !reduceMotion ? h * 0.14 : CGFloat(i == 1 ? 1 : 0) * h * 0.06)
                    .opacity(isAnimating && reduceMotion ? 0.55 : 1.0)
            }
        }
        .position(x: w * 0.34, y: h * 0.56)
    }

    @ViewBuilder
    private func beachVista(w: CGFloat, h: CGFloat, ink: Color, lw: CGFloat) -> some View {
        // Warm ochre sun with rounded pill rays
        StorybookSunGlyph(size: min(w, h) * 0.46, stroke: ink, lineWidth: lw * 0.8)
            .scaleEffect(isAnimating && !reduceMotion ? 1.10 : 1.0)
            .position(x: w * 0.72, y: h * 0.28)

        // Grounded curled ocean wave along the lower horizon
        OceanWaveCrestView(width: w, height: h * 0.38, stroke: ink, lineWidth: lw * 0.8)
            .offset(x: isAnimating && !reduceMotion ? w * 0.03 : 0)
            .position(x: w * 0.5, y: h * 0.68)

        // Scalloped sand shore
        Ellipse()
            .fill(CalmColors.surfaceTile.color)
            .frame(width: w * 1.2, height: h * 0.36)
            .overlay(Ellipse().stroke(ink, lineWidth: lw * 0.7))
            .position(x: w * 0.5, y: h * 0.94)
    }

    @ViewBuilder
    private func windVista(w: CGFloat, h: CGFloat, ink: Color, lw: CGFloat) -> some View {
        Ellipse()
            .fill(CalmColors.surfaceSubtle.color)
            .frame(width: w * 1.2, height: h * 0.32)
            .position(x: w * 0.5, y: h * 0.94)

        // Storybook birch tree with bark dashes & Y-branches
        StorybookBirchTree(
            width: w * 0.36,
            height: h * 0.64,
            leafStep: isAnimating ? 1 : 0,
            reduceMotion: reduceMotion,
            stroke: ink,
            lineWidth: lw * 0.75
        )
        .position(x: w * 0.74, y: h * 0.56)

        // Curled wind ribbon
        Path { p in
            p.move(to: CGPoint(x: w * 0.12, y: h * 0.42))
            p.addCurve(to: CGPoint(x: w * 0.52, y: h * 0.38), control1: CGPoint(x: w * 0.24, y: h * 0.24), control2: CGPoint(x: w * 0.40, y: h * 0.54))
        }
        .stroke(CalmColors.accentDustySky.color, style: StrokeStyle(lineWidth: lw * 1.1, lineCap: .round))
        .offset(x: isAnimating && !reduceMotion ? w * 0.06 : 0)

        // 2 organic tumbling leaves
        HStack(spacing: w * 0.10) {
            OrganicLeafShape().fill(CalmColors.accentOchre.color).frame(width: w * 0.14, height: h * 0.08)
                .overlay(OrganicLeafShape().stroke(ink, lineWidth: lw * 0.6))
                .rotationEffect(.degrees(isAnimating && !reduceMotion ? 30 : -18))
            OrganicLeafShape().fill(CalmColors.accentSage.color).frame(width: w * 0.14, height: h * 0.08)
                .overlay(OrganicLeafShape().stroke(ink, lineWidth: lw * 0.6))
                .rotationEffect(.degrees(isAnimating && !reduceMotion ? -26 : 20))
        }
        .offset(x: isAnimating && !reduceMotion ? w * 0.08 : 0)
        .position(x: w * 0.32, y: h * 0.60)
    }
}

// MARK: - Friendly Character (Buddy) With Worn Items & Mismatch Comedy

public struct BuddyCharacterView: View {
    public let wornItems: [ClothingSlot: ClothingItem]
    public let draggingSlotHighlight: ClothingSlot?
    public let activeReaction: ClothingEvaluation?
    public let reactionMotionPhase: Int
    public let isUmbrellaFlippedInWind: Bool
    public let isWaving: Bool
    public let isArriving: Bool
    public let reduceMotion: Bool
    public let onTapWornSlot: ((ClothingSlot) -> Void)?

    public init(
        wornItems: [ClothingSlot: ClothingItem],
        draggingSlotHighlight: ClothingSlot? = nil,
        activeReaction: ClothingEvaluation? = nil,
        reactionMotionPhase: Int = 0,
        isUmbrellaFlippedInWind: Bool = false,
        isWaving: Bool = false,
        isArriving: Bool = false,
        reduceMotion: Bool = false,
        onTapWornSlot: ((ClothingSlot) -> Void)? = nil
    ) {
        self.wornItems = wornItems
        self.draggingSlotHighlight = draggingSlotHighlight
        self.activeReaction = activeReaction
        self.reactionMotionPhase = reactionMotionPhase
        self.isUmbrellaFlippedInWind = isUmbrellaFlippedInWind
        self.isWaving = isWaving
        self.isArriving = isArriving
        self.reduceMotion = reduceMotion
        self.onTapWornSlot = onTapWornSlot
    }

    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let s = min(w, h)
            let ink = CalmColors.inkPrimary.color
            let lw: CGFloat = 2.5

            // Bounded mismatch comedy motions (100% disabled under Reduce Motion)
            let wiggleX: CGFloat = {
                guard !reduceMotion, activeReaction == .tooCold else { return 0 }
                return CGFloat(reactionMotionPhase) * 4.0
            }()
            let headTilt: Double = (!reduceMotion && activeReaction == .sillyWeather) ? 8 : 0
            let arrivalHopY: CGFloat = (!reduceMotion && isArriving) ? -8 : 0

            ZStack {
                // Soft grounding oval
                Ellipse()
                    .fill(CalmColors.surfaceSubtle.color.opacity(0.65))
                    .frame(width: s * 0.56, height: s * 0.08)
                    .position(x: w * 0.5, y: h * 0.90)

                // Buddy legs
                HStack(spacing: s * 0.11) {
                    RoundedRectangle(cornerRadius: s * 0.06, style: .continuous)
                        .fill(CalmColors.accentTerracottaTint.color)
                        .frame(width: s * 0.11, height: s * 0.22)
                        .overlay(RoundedRectangle(cornerRadius: s * 0.06, style: .continuous).stroke(ink, lineWidth: lw * 0.9))
                    RoundedRectangle(cornerRadius: s * 0.06, style: .continuous)
                        .fill(CalmColors.accentTerracottaTint.color)
                        .frame(width: s * 0.11, height: s * 0.22)
                        .overlay(RoundedRectangle(cornerRadius: s * 0.06, style: .continuous).stroke(ink, lineWidth: lw * 0.9))
                }
                .position(x: w * 0.5, y: h * 0.77)

                // Base linen tee & shorts torso
                RoundedRectangle(cornerRadius: s * 0.13, style: .continuous)
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: s * 0.36, height: s * 0.30)
                    .overlay(RoundedRectangle(cornerRadius: s * 0.13, style: .continuous).stroke(ink, lineWidth: lw))
                    .position(x: w * 0.5, y: h * 0.56)

                // Articulated arms (fan oscillation for tooHot, arm-hug for tooCold, wave for 3/3)
                let leftArmAngle: Double = activeReaction == .tooCold ? -35 : 18
                let rightArmAngle: Double = {
                    if isWaving { return -135 }
                    if activeReaction == .tooHot { return reactionMotionPhase < 0 ? -98 : -118 }
                    if activeReaction == .tooCold { return 35 }
                    return -18
                }()

                Capsule()
                    .fill(CalmColors.accentTerracottaTint.color)
                    .frame(width: s * 0.09, height: s * 0.22)
                    .overlay(Capsule().stroke(ink, lineWidth: lw * 0.9))
                    .rotationEffect(.degrees(reduceMotion ? 14 : leftArmAngle), anchor: .top)
                    .position(x: w * 0.5 - s * 0.22, y: h * 0.56)

                Capsule()
                    .fill(CalmColors.accentTerracottaTint.color)
                    .frame(width: s * 0.09, height: s * 0.22)
                    .overlay(Capsule().stroke(ink, lineWidth: lw * 0.9))
                    .rotationEffect(.degrees(reduceMotion ? -14 : rightArmAngle), anchor: .top)
                    .position(x: w * 0.5 + s * 0.22, y: h * 0.56)

                // Head
                ZStack {
                    Circle()
                        .fill(CalmColors.accentTerracottaTint.color)
                        .frame(width: s * 0.36, height: s * 0.36)
                        .overlay(Circle().stroke(ink, lineWidth: lw))

                    Ellipse()
                        .fill(CalmColors.inkSecondary.color)
                        .frame(width: s * 0.18, height: s * 0.08)
                        .offset(y: -s * 0.17)

                    // Expressive curved Path eyes (never Text("◡"))
                    HStack(spacing: s * 0.07) {
                        if activeReaction != nil || isWaving {
                            happyEyePath(size: max(8, s * 0.07), ink: ink, lw: max(1.8, lw * 0.8))
                            happyEyePath(size: max(8, s * 0.07), ink: ink, lw: max(1.8, lw * 0.8))
                        } else {
                            Circle().fill(ink).frame(width: s * 0.04, height: s * 0.04)
                            Circle().fill(ink).frame(width: s * 0.04, height: s * 0.04)
                        }
                    }
                    .offset(y: -s * 0.02)

                    // Rosy muted cheeks (deeper when tooHot)
                    HStack(spacing: s * 0.16) {
                        Circle().fill(CalmColors.accentTerracotta.color.opacity(activeReaction == .tooHot ? 0.65 : 0.32))
                            .frame(width: s * 0.065, height: s * 0.065)
                        Circle().fill(CalmColors.accentTerracotta.color.opacity(activeReaction == .tooHot ? 0.65 : 0.32))
                            .frame(width: s * 0.065, height: s * 0.065)
                    }
                    .offset(y: s * 0.045)

                    // Warm smile
                    Path { p in
                        p.move(to: CGPoint(x: s * 0.14, y: s * 0.24))
                        p.addQuadCurve(to: CGPoint(x: s * 0.22, y: s * 0.24), control: CGPoint(x: s * 0.18, y: s * 0.29))
                    }
                    .stroke(ink, style: StrokeStyle(lineWidth: lw * 0.8, lineCap: .round))
                    .frame(width: s * 0.36, height: s * 0.36)
                }
                .rotationEffect(.degrees(headTilt))
                .position(x: w * 0.5, y: h * 0.30)

                // Worn Feet (>= 64pt hit target)
                if let feet = wornItems[.feet] {
                    Button {
                        onTapWornSlot?(.feet)
                    } label: {
                        ClothingItemIllustration(item: feet)
                            .frame(width: s * 0.42, height: s * 0.26)
                            .frame(minWidth: 64, minHeight: 64)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(x: w * 0.5, y: h * 0.84)
                    .accessibilityLabel("Wearing \(feet.accessibilityName). Tap to return to closet.")
                }

                // Worn Body (>= 64pt hit target)
                if let bodyItem = wornItems[.body] {
                    Button {
                        onTapWornSlot?(.body)
                    } label: {
                        ClothingItemIllustration(item: bodyItem)
                            .frame(width: s * 0.56, height: s * 0.42)
                            .frame(minWidth: 64, minHeight: 64)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(x: w * 0.5, y: h * 0.58)
                    .accessibilityLabel("Wearing \(bodyItem.accessibilityName). Tap to return to closet.")
                }

                // Worn Top / Held (>= 64pt hit target)
                if let top = wornItems[.topOrHeld] {
                    let isHeld = (top == .umbrella || top == .pinwheel)
                    Button {
                        onTapWornSlot?(.topOrHeld)
                    } label: {
                        ClothingItemIllustration(item: top, isFlippedInWind: top == .umbrella && isUmbrellaFlippedInWind)
                            .frame(width: isHeld ? s * 0.52 : s * 0.48, height: isHeld ? s * 0.50 : s * 0.32)
                            .frame(minWidth: 64, minHeight: 64)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(
                        x: isHeld ? w * 0.5 + s * 0.26 : w * 0.5,
                        y: isHeld ? h * 0.34 : h * 0.14
                    )
                    .accessibilityLabel("Wearing \(top.accessibilityName). Tap to return to closet.")
                }

                // Soft dashed drag target highlight guide ring for the dragging item's slot
                if let highlightSlot = draggingSlotHighlight {
                    let targetY: CGFloat = {
                        switch highlightSlot {
                        case .topOrHeld: return h * 0.22
                        case .body: return h * 0.57
                        case .feet: return h * 0.84
                        }
                    }()
                    RoundedRectangle(cornerRadius: CalmRadii.tileCornerRadius, style: .continuous)
                        .stroke(
                            CalmColors.borderHairline.color,
                            style: StrokeStyle(lineWidth: 2.5, dash: [7, 5])
                        )
                        .frame(width: s * 0.62, height: highlightSlot == .body ? s * 0.34 : s * 0.24)
                        .position(x: w * 0.5, y: targetY)
                }

                // Mismatch comedy props (zero text, 100% mute-resilient)
                if let reaction = activeReaction {
                    mismatchEffects(for: reaction, w: w, h: h, s: s, ink: ink)
                        .transition(.opacity)
                }
            }
            .offset(x: wiggleX, y: arrivalHopY)
            .animation(
                reduceMotion
                    ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                    : .spring(response: 0.38, dampingFraction: CalmMotion.dampedSpringDampingFraction),
                value: activeReaction
            )
            .animation(
                reduceMotion
                    ? .easeInOut(duration: CalmMotion.reduceMotionDuration)
                    : .spring(response: 0.25, dampingFraction: CalmMotion.dampedSpringDampingFraction),
                value: reactionMotionPhase
            )
            .animation(
                .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.25),
                value: isWaving
            )
            .animation(
                .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.40),
                value: isArriving
            )
        }
    }

    @ViewBuilder
    private func happyEyePath(size: CGFloat, ink: Color, lw: CGFloat) -> some View {
        Path { p in
            p.move(to: CGPoint(x: 0, y: size * 0.65))
            p.addQuadCurve(to: CGPoint(x: size, y: size * 0.65), control: CGPoint(x: size * 0.5, y: 0))
        }
        .stroke(ink, style: StrokeStyle(lineWidth: lw, lineCap: .round))
        .frame(width: size, height: size * 0.8)
    }

    @ViewBuilder
    private func mismatchEffects(for evaluation: ClothingEvaluation, w: CGFloat, h: CGFloat, s: CGFloat, ink: Color) -> some View {
        switch evaluation {
        case .tooHot:
            // 2 calm curved breeze-arc lines fanning near Buddy's face
            VStack(spacing: 5) {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 8))
                    p.addQuadCurve(to: CGPoint(x: 26, y: 2), control: CGPoint(x: 12, y: 0))
                }
                .stroke(CalmColors.accentTerracotta.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                .frame(width: 26, height: 10)
                Path { p in
                    p.move(to: CGPoint(x: 4, y: 8))
                    p.addQuadCurve(to: CGPoint(x: 28, y: 4), control: CGPoint(x: 16, y: 0))
                }
                .stroke(CalmColors.accentTerracotta.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                .frame(width: 28, height: 10)
            }
            .position(x: w * 0.5 + s * 0.28, y: h * 0.25)

            // Warm sun badge
            ZStack {
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: max(36, s * 0.19), height: max(36, s * 0.19))
                    .overlay(Circle().stroke(ink, lineWidth: 2))
                StorybookSunGlyph(size: max(22, s * 0.12), stroke: CalmColors.accentTerracotta.color, lineWidth: 1.5)
            }
            .position(x: w * 0.5 + s * 0.30, y: h * 0.14)
            .accessibilityLabel(evaluation.accessibilityName)

        case .tooCold:
            // Tiny rounded breath-puff cloud Path drifting out 18pt
            SoftCloudShape()
                .fill(CalmColors.surfaceTile.color)
                .frame(width: 26, height: 15)
                .overlay(SoftCloudShape().stroke(ink, lineWidth: 1.6))
                .offset(x: reduceMotion ? 0 : (reactionMotionPhase >= 0 ? 18 : 6))
                .position(x: w * 0.5 + s * 0.16, y: h * 0.36)

            // True 6-branch snowflake badge
            ZStack {
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: max(36, s * 0.19), height: max(36, s * 0.19))
                    .overlay(Circle().stroke(ink, lineWidth: 2))
                SnowflakeGlyph(size: max(20, s * 0.11), stroke: CalmColors.accentDustySky.color, lineWidth: 2.0)
            }
            .position(x: w * 0.5 + s * 0.30, y: h * 0.14)
            .accessibilityLabel(evaluation.accessibilityName)

        case .sillyWeather:
            // Playful curved swirl Path beside tilted head / umbrella
            Path { p in
                p.move(to: CGPoint(x: 2, y: 18))
                p.addCurve(to: CGPoint(x: 26, y: 6), control1: CGPoint(x: 8, y: 2), control2: CGPoint(x: 22, y: 18))
            }
            .stroke(CalmColors.accentSoftPlum.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            .frame(width: 28, height: 20)
            .position(x: w * 0.5 - s * 0.25, y: h * 0.20)

            // Custom playful swirl badge (never generic wind symbol)
            ZStack {
                Circle()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: max(36, s * 0.19), height: max(36, s * 0.19))
                    .overlay(Circle().stroke(ink, lineWidth: 2))
                Path { p in
                    p.move(to: CGPoint(x: 10, y: 18))
                    p.addCurve(to: CGPoint(x: 18, y: 8), control1: CGPoint(x: 4, y: 12), control2: CGPoint(x: 12, y: 4))
                    p.addCurve(to: CGPoint(x: 14, y: 14), control1: CGPoint(x: 22, y: 11), control2: CGPoint(x: 18, y: 17))
                }
                .stroke(CalmColors.accentSoftPlum.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                .frame(width: 24, height: 24)
            }
            .position(x: w * 0.5 + s * 0.30, y: h * 0.14)
            .accessibilityLabel(evaluation.accessibilityName)

        case .match:
            EmptyView()
        }
    }
}

// MARK: - Outdoor Weather Play Scene (Wear-Aware + 3 Calm Hotspots + 2-Step Discoveries)

public struct OutdoorWeatherSceneView: View {
    public let controller: WeatherDressUpClosetController
    public let isIPad: Bool
    public let reduceMotion: Bool

    public init(controller: WeatherDressUpClosetController, isIPad: Bool, reduceMotion: Bool) {
        self.controller = controller
        self.isIPad = isIPad
        self.reduceMotion = reduceMotion
    }

    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let ink = CalmColors.inkPrimary.color
            let minHotspot: CGFloat = isIPad ? 84 : 72

            ZStack {
                skyBackground

                // Ground band
                VStack {
                    Spacer()
                    Ellipse()
                        .fill(groundColor)
                        .frame(width: w * 1.4, height: h * 0.44)
                        .offset(y: h * 0.14)
                }

                // Beach sun gently resting in upper sky when at beach
                if controller.currentRound == .beach {
                    StorybookSunGlyph(size: isIPad ? 112 : 84, stroke: ink, lineWidth: 2.4)
                        .position(x: w * 0.78, y: h * 0.22)
                }

                // Hotspot 1: Weather feature (grounded appropriately per weather!)
                Button {
                    controller.tapOutdoorWeatherFeature()
                } label: {
                    weatherFeatureView(w: w, h: h, ink: ink)
                        .frame(minWidth: minHotspot, minHeight: minHotspot)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(
                    x: controller.currentRound == .beach ? w * 0.28 : w * 0.22,
                    y: featureVerticalPosition(h: h)
                )
                .accessibilityLabel(weatherFeatureLabel)

                // Hotspot 2: Discovery object (2-step: duck / snowman / starfish / birch leaf pile)
                Button {
                    controller.tapOutdoorDiscovery()
                } label: {
                    discoveryView(w: w, h: h, ink: ink)
                        .frame(minWidth: minHotspot, minHeight: minHotspot)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(x: w * 0.76, y: h * 0.66)
                .accessibilityLabel(discoveryLabel)

                // Hotspot 3: Wear-aware Buddy standing outside (gentle arrival settle!)
                Button {
                    controller.tapOutdoorBuddy()
                } label: {
                    BuddyCharacterView(
                        wornItems: controller.wornItems,
                        draggingSlotHighlight: nil,
                        activeReaction: controller.activeReaction,
                        reactionMotionPhase: controller.reactionMotionPhase,
                        isUmbrellaFlippedInWind: controller.isUmbrellaFlippedInWind,
                        isWaving: controller.outdoorBuddyAnimation == .cozyWave
                            || controller.outdoorBuddyAnimation == .sunHatTip,
                        isArriving: controller.isOutdoorArriving,
                        reduceMotion: reduceMotion
                    )
                    .frame(width: min(w * 0.46, 260), height: min(h * 0.56, 300))
                    .rotationEffect(
                        .degrees(!reduceMotion && (controller.outdoorBuddyAnimation == .umbrellaTwirl || controller.outdoorBuddyAnimation == .pinwheelSpin) ? 6 : 0)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(x: w * 0.46, y: h * 0.62)
                .accessibilityLabel("Play with Buddy outside")
            }
            .animation(
                .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.45),
                value: controller.activeOutdoorHotspot
            )
            .animation(
                .easeInOut(duration: reduceMotion ? CalmMotion.reduceMotionDuration : 0.45),
                value: controller.outdoorDiscoveryStep
            )
        }
    }

    private func featureVerticalPosition(h: CGFloat) -> CGFloat {
        switch controller.currentRound {
        case .rain: return h * 0.26
        case .snow: return h * 0.56
        case .beach: return h * 0.60 // Grounded along the shoreline horizon!
        case .wind: return h * 0.58 // Wooden post anchored to ground hill
        }
    }

    private var skyBackground: Color {
        switch controller.currentRound {
        case .rain: return CalmColors.accentDustySkyTint.color
        case .snow: return CalmColors.accentDustySkyTint.color
        case .beach: return CalmColors.accentOchreTint.color
        case .wind: return CalmColors.accentSageTint.color
        }
    }

    private var groundColor: Color {
        switch controller.currentRound {
        case .rain: return CalmColors.accentSage.color.opacity(0.65)
        case .snow: return CalmColors.surfaceTile.color
        case .beach: return CalmColors.surfaceSubtle.color
        case .wind: return CalmColors.accentOchreTint.color
        }
    }

    private var weatherFeatureLabel: String {
        switch controller.currentRound {
        case .rain: return "Rain cloud"
        case .snow: return "Pine tree"
        case .beach: return "Ocean wave"
        case .wind: return "Pinwheel post"
        }
    }

    private var discoveryLabel: String {
        switch controller.currentRound {
        case .rain: return "Rain puddle"
        case .snow: return "Snow bank"
        case .beach: return "Beach shell"
        case .wind: return "Birch tree"
        }
    }

    @ViewBuilder
    private func weatherFeatureView(w: CGFloat, h: CGFloat, ink: Color) -> some View {
        let active = controller.activeOutdoorHotspot == .weatherFeature || controller.isOutdoorArriving
        switch controller.currentRound {
        case .rain:
            VStack(spacing: 6) {
                SoftCloudShape()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: 118, height: 64)
                    .overlay(SoftCloudShape().stroke(ink, lineWidth: 2.5))
                if active {
                    HStack(spacing: 14) {
                        RaindropShape().fill(CalmColors.accentDustySky.color).frame(width: 11, height: 19)
                        RaindropShape().fill(CalmColors.accentDustySky.color).frame(width: 11, height: 19)
                        RaindropShape().fill(CalmColors.accentDustySky.color).frame(width: 11, height: 19)
                    }
                    .transition(.opacity)
                }
            }
        case .snow:
            ZStack(alignment: .top) {
                StorybookPineTree(width: 112, height: 142, stroke: ink, lineWidth: 2.5)
                if active {
                    HStack(spacing: 18) {
                        SnowflakeGlyph(size: 16, stroke: ink, lineWidth: 1.8)
                        SnowflakeGlyph(size: 14, stroke: ink, lineWidth: 1.8)
                    }
                    .offset(y: 44)
                    .transition(.opacity)
                }
            }
            .frame(width: 116, height: 146)
        case .beach:
            OceanWaveCrestView(width: 164, height: 68, stroke: ink, lineWidth: 2.5)
                .scaleEffect(active && !reduceMotion ? 1.06 : 1.0)
        case .wind:
            ZStack(alignment: .top) {
                // Sturdy wooden post anchored to the ground hill
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(CalmColors.accentTerracotta.color)
                    .frame(width: 14, height: 120)
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(ink, lineWidth: 2.5))
                    .offset(y: 44)

                ClothingItemIllustration(item: .pinwheel)
                    .frame(width: 88, height: 88)
                    .rotationEffect(.degrees(active && !reduceMotion ? 90 : 0))
            }
            .frame(width: 96, height: 166)
        }
    }

    @ViewBuilder
    private func discoveryView(w: CGFloat, h: CGFloat, ink: Color) -> some View {
        let step = controller.outdoorDiscoveryStep
        switch controller.currentRound {
        case .rain:
            ZStack(alignment: .top) {
                Ellipse()
                    .fill(CalmColors.accentDustySky.color)
                    .frame(width: 124, height: 46)
                    .overlay(Ellipse().stroke(ink, lineWidth: 2.5))
                    .scaleEffect(step == 1 && !reduceMotion ? 1.10 : 1.0)
                    .offset(y: 38)
                if step == 2 {
                    RubberDuckView(size: 62, stroke: ink, lineWidth: 2.2)
                        .offset(y: -4)
                        .transition(.opacity)
                }
            }
            .frame(width: 128, height: 92)
        case .snow:
            ZStack(alignment: .top) {
                Ellipse()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: 122, height: 50)
                    .overlay(Ellipse().stroke(ink, lineWidth: 2.5))
                    .scaleEffect(step == 1 && !reduceMotion ? 1.08 : 1.0)
                    .offset(y: 42)
                if step == 2 {
                    MiniSnowmanView(size: 68, stroke: ink, lineWidth: 2.2)
                        .offset(y: -6)
                        .transition(.opacity)
                }
            }
            .frame(width: 128, height: 98)
        case .beach:
            ZStack {
                ScallopShellShape()
                    .fill(CalmColors.surfaceTile.color)
                    .frame(width: 78, height: 68)
                    .overlay(
                        ScallopShellShape()
                            .stroke(ink, style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
                    )
                    .overlay(
                        // Radiating scallop ridges
                        Path { p in
                            p.move(to: CGPoint(x: 39, y: 58))
                            p.addLine(to: CGPoint(x: 20, y: 20))
                            p.move(to: CGPoint(x: 39, y: 58))
                            p.addLine(to: CGPoint(x: 39, y: 12))
                            p.move(to: CGPoint(x: 39, y: 58))
                            p.addLine(to: CGPoint(x: 58, y: 20))
                        }
                        .stroke(ink.opacity(0.45), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                    )
                    .rotationEffect(.degrees(step == 1 && !reduceMotion ? -10 : 0))

                if step == 2 {
                    StarfishShape()
                        .fill(CalmColors.accentTerracotta.color)
                        .frame(width: 48, height: 48)
                        .overlay(StarfishShape().stroke(ink, lineWidth: 2.2))
                        .offset(x: 22, y: -34)
                        .transition(.opacity)
                }
            }
            .frame(width: 108, height: 104)
        case .wind:
            StorybookBirchTree(
                width: 108,
                height: 146,
                leafStep: step,
                reduceMotion: reduceMotion,
                stroke: ink,
                lineWidth: 2.5
            )
        }
    }
}
