import CoreGraphics
import Foundation
import MiniGameKit

// MARK: - Path Sets, Guides, Destinations & Letter Anchors

public enum TracerPathSet: String, CaseIterable, Hashable, Sendable {
    case preWriting
    case earlyLetters

    public var toggled: TracerPathSet {
        switch self {
        case .preWriting: return .earlyLetters
        case .earlyLetters: return .preWriting
        }
    }

    public var accessibilityName: String {
        switch self {
        case .preWriting: return "Pre-Writing Paths"
        case .earlyLetters: return "Early Letters"
        }
    }
}

public enum TracerDestinationKind: String, CaseIterable, Hashable, Sendable {
    case flower
    case leaf

    public var accessibilityName: String {
        switch self {
        case .flower: return "Flower"
        case .leaf: return "Garden Leaf"
        }
    }
}

public enum TracerGuideKind: String, CaseIterable, Hashable, Sendable {
    case bee
    case snail
    case ladybug

    public var accessibilityName: String {
        switch self {
        case .bee: return "Honeybee"
        case .snail: return "Garden Snail"
        case .ladybug: return "Meadow Ladybug"
        }
    }

    public var next: TracerGuideKind {
        switch self {
        case .bee: return .snail
        case .snail: return .ladybug
        case .ladybug: return .bee
        }
    }

    /// 6-note rising pentatonic acoustic register shift per guide:
    /// - Honeybee: brighter `E4 → E5`
    /// - Garden Snail: warm lower `C4 → C5`
    /// - Meadow Ladybug: cozy middle `D4 → D5`
    public var pentatonicScale: [CalmAcousticCue] {
        switch self {
        case .bee:
            return [.marimbaE4, .marimbaG4, .marimbaA4, .marimbaC5, .marimbaD5, .marimbaE5]
        case .snail:
            return [.marimbaC4, .marimbaD4, .marimbaE4, .marimbaG4, .marimbaA4, .marimbaC5]
        case .ladybug:
            return [.marimbaD4, .marimbaE4, .marimbaG4, .marimbaA4, .marimbaC5, .marimbaD5]
        }
    }

    public func noteForMilestone(_ milestoneIndex: Int) -> CalmAcousticCue {
        let clamped = max(0, min(7, milestoneIndex))
        let scale = pentatonicScale
        let scaledIndex = min(scale.count - 1, (clamped * scale.count) / 8)
        return scale[scaledIndex]
    }
}

public enum LetterAnchorKind: String, CaseIterable, Hashable, Sendable {
    case cloud
    case owl
    case sun
    case leaf
    case apple
    case mushroom

    /// Displayed rounded letter form (single-story handwritten `ɑ` for lowercase `a`).
    public var glyph: String {
        switch self {
        case .cloud: return "C"
        case .owl: return "O"
        case .sun: return "S"
        case .leaf: return "L"
        case .apple: return "ɑ"
        case .mushroom: return "m"
        }
    }

    public var phonemeID: String {
        switch self {
        case .cloud: return "c"
        case .owl: return "o"
        case .sun: return "s"
        case .leaf: return "l"
        case .apple: return "a"
        case .mushroom: return "m"
        }
    }

    public var accessibilityName: String {
        switch self {
        case .cloud: return "Letter C for Cloud"
        case .owl: return "Letter O for Owl"
        case .sun: return "Letter S for Sun"
        case .leaf: return "Letter L for Leaf"
        case .apple: return "Letter a for Apple"
        case .mushroom: return "Letter m for Mushroom"
        }
    }
}

// MARK: - Normalized Arc-Length Polyline Definition

public struct TracerPathDefinition: Identifiable, Hashable, Sendable {
    public let id: String
    public let set: TracerPathSet
    public let indexInSet: Int
    public let title: String
    public let defaultGuide: TracerGuideKind
    public let defaultDestination: TracerDestinationKind
    public let letterAnchor: LetterAnchorKind?
    /// Arc-length resampled points in normalized `[0, 1] × [0, 1]` mat coordinates.
    public let samples: [CGPoint]
    /// Cumulative normalized arc length at each sample (`0.0` at index 0, `totalLength` at last index).
    public let cumulativeLengths: [CGFloat]
    public let totalLength: CGFloat
    /// Minimum Euclidean distance in normalized `[0, 1]` space between non-adjacent sections
    /// of the curve (used to clamp the lateral touch corridor so spirals/loops never jump rings).
    public let minNonAdjacentGap: CGFloat

    public init(
        id: String,
        set: TracerPathSet,
        indexInSet: Int,
        title: String,
        defaultGuide: TracerGuideKind,
        defaultDestination: TracerDestinationKind,
        letterAnchor: LetterAnchorKind? = nil,
        rawPoints: [CGPoint],
        resampleCount: Int = 160
    ) {
        self.id = id
        self.set = set
        self.indexInSet = indexInSet
        self.title = title
        self.defaultGuide = defaultGuide
        self.defaultDestination = defaultDestination
        self.letterAnchor = letterAnchor

        let resampled = Self.resampleByArcLength(rawPoints, count: max(24, resampleCount))
        self.samples = resampled.points
        self.cumulativeLengths = resampled.cumulativeLengths
        self.totalLength = max(0.0001, resampled.totalLength)
        self.minNonAdjacentGap = Self.computeMinNonAdjacentGap(
            samples: resampled.points,
            cumulativeLengths: resampled.cumulativeLengths,
            totalLength: max(0.0001, resampled.totalLength)
        )
    }

    /// Evaluates normalized `[0, 1] × [0, 1]` point at normalized arc-length progress `0.0...1.0`.
    public func point(at progress: CGFloat) -> CGPoint {
        guard let first = samples.first, let last = samples.last else { return .zero }
        let t = min(max(progress, 0), 1)
        if t <= 0 { return first }
        if t >= 1 { return last }

        let targetLength = t * totalLength
        // Binary search cumulativeLengths
        var low = 0
        var high = cumulativeLengths.count - 1
        while low < high - 1 {
            let mid = (low + high) / 2
            if cumulativeLengths[mid] <= targetLength {
                low = mid
            } else {
                high = mid
            }
        }

        let segStart = cumulativeLengths[low]
        let segEnd = cumulativeLengths[high]
        let segLen = max(0.00001, segEnd - segStart)
        let localT = min(max((targetLength - segStart) / segLen, 0), 1)
        let p0 = samples[low]
        let p1 = samples[high]
        return CGPoint(
            x: p0.x + (p1.x - p0.x) * localT,
            y: p0.y + (p1.y - p0.y) * localT
        )
    }

    /// Evaluates smoothed tangent angle (in radians) at normalized arc-length progress `0.0...1.0`.
    public func tangentAngle(at progress: CGFloat) -> CGFloat {
        let eps: CGFloat = 0.015
        let t0 = max(0, progress - eps)
        let t1 = min(1, progress + eps)
        let p0 = point(at: t0)
        let p1 = point(at: t1)
        let dx = p1.x - p0.x
        let dy = p1.y - p0.y
        if hypot(dx, dy) < 0.00001 {
            return 0
        }
        return atan2(dy, dx)
    }

    /// Scales a normalized point into view coordinates inside `size`.
    public func pointInView(at progress: CGFloat, size: CGSize) -> CGPoint {
        let p = point(at: progress)
        return CGPoint(x: p.x * size.width, y: p.y * size.height)
    }

    /// Scales tangent angle into view coordinates inside `size` (accounts for aspect ratio).
    public func tangentAngleInView(at progress: CGFloat, size: CGSize) -> CGFloat {
        let eps: CGFloat = 0.015
        let t0 = max(0, progress - eps)
        let t1 = min(1, progress + eps)
        let p0 = pointInView(at: t0, size: size)
        let p1 = pointInView(at: t1, size: size)
        let dx = p1.x - p0.x
        let dy = p1.y - p0.y
        if hypot(dx, dy) < 0.00001 {
            return 0
        }
        return atan2(dy, dx)
    }

    /// Computes effective lateral touch corridor radius clamped to
    /// `min(targetRadius, halfMinNonAdjacentGap * 0.85)` so open paths grant full forgiveness
    /// (`>= 56pt` iPhone / `>= 64pt` iPad) while spirals never jump across adjacent rings.
    public func effectiveCorridorRadius(forMatSize size: CGSize, targetRadius: CGFloat) -> CGFloat {
        let minDim = min(size.width, size.height)
        guard minDim > 0 else { return targetRadius }
        let gapInPoints = minNonAdjacentGap * minDim
        let halfGapClamped = (gapInPoints * 0.5) * 0.85
        return min(targetRadius, max(16, halfGapClamped))
    }

    /// Projects a touch point (in view coordinates for `size`) onto the monotonic forward window
    /// `[fromProgress, min(1.0, fromProgress + windowLength)]`, returning the best normalized
    /// progress if the touch lies within `maxLateralDistance`.
    public func project(
        point touchPoint: CGPoint,
        in size: CGSize,
        fromProgress: CGFloat,
        windowLength: CGFloat,
        maxLateralDistance: CGFloat
    ) -> CGFloat? {
        guard size.width > 0, size.height > 0, samples.count >= 2 else { return nil }
        let startT = min(max(fromProgress, 0), 1)
        let endT = min(1, startT + max(0.01, windowLength))
        if startT >= 1 { return 1 }

        let steps = 36
        var bestProgress: CGFloat?
        var bestDistance = CGFloat.greatestFiniteMagnitude

        for i in 0...steps {
            let frac = CGFloat(i) / CGFloat(steps)
            let candidateT = startT + (endT - startT) * frac
            let candidatePt = pointInView(at: candidateT, size: size)
            let d = hypot(touchPoint.x - candidatePt.x, touchPoint.y - candidatePt.y)
            if d < bestDistance {
                bestDistance = d
                bestProgress = candidateT
            }
        }

        guard let best = bestProgress, bestDistance <= maxLateralDistance else {
            return nil
        }
        return best
    }

    /// Returns a polyline in normalized coordinates from `0.0` up to `progress`.
    public func normalizedSubpath(upTo progress: CGFloat) -> [CGPoint] {
        let clamped = min(max(progress, 0), 1)
        guard clamped > 0, let first = samples.first else { return [] }
        let targetLen = clamped * totalLength
        var result: [CGPoint] = [first]
        for i in 1..<samples.count {
            if cumulativeLengths[i] <= targetLen {
                result.append(samples[i])
            } else {
                result.append(point(at: clamped))
                break
            }
        }
        return result
    }

    // MARK: - Resampling & Gap Analysis

    private static func resampleByArcLength(
        _ rawPoints: [CGPoint],
        count: Int
    ) -> (points: [CGPoint], cumulativeLengths: [CGFloat], totalLength: CGFloat) {
        guard rawPoints.count >= 2 else {
            let p = rawPoints.first ?? CGPoint(x: 0.5, y: 0.5)
            return ([p, p], [0, 0], 0)
        }

        var rawCum: [CGFloat] = [0]
        rawCum.reserveCapacity(rawPoints.count)
        for i in 1..<rawPoints.count {
            let d = hypot(rawPoints[i].x - rawPoints[i - 1].x, rawPoints[i].y - rawPoints[i - 1].y)
            rawCum.append(rawCum[i - 1] + d)
        }
        let total = max(0.0001, rawCum.last ?? 0.0001)

        var points: [CGPoint] = []
        var cum: [CGFloat] = []
        points.reserveCapacity(count)
        cum.reserveCapacity(count)

        var segIdx = 0
        for i in 0..<count {
            let frac = CGFloat(i) / CGFloat(count - 1)
            let target = frac * total
            while segIdx < rawCum.count - 2 && rawCum[segIdx + 1] < target {
                segIdx += 1
            }
            let s0 = rawCum[segIdx]
            let s1 = rawCum[segIdx + 1]
            let len = max(0.00001, s1 - s0)
            let localT = min(max((target - s0) / len, 0), 1)
            let p0 = rawPoints[segIdx]
            let p1 = rawPoints[segIdx + 1]
            points.append(
                CGPoint(
                    x: p0.x + (p1.x - p0.x) * localT,
                    y: p0.y + (p1.y - p0.y) * localT
                )
            )
            cum.append(target)
        }

        return (points, cum, total)
    }

    private static func computeMinNonAdjacentGap(
        samples: [CGPoint],
        cumulativeLengths: [CGFloat],
        totalLength: CGFloat
    ) -> CGFloat {
        // Only treat a pair as a "non-adjacent ring/fold gap" when the curve genuinely doubles back
        // toward itself (arc separation >= 25% of total length AND Euclidean chord is < 45% of the
        // arc distance between them). Straight lines and open waves return 1.0 so toddlers always
        // receive the full wide forgiveness corridor (`>= 56pt` iPhone / `>= 64pt` iPad).
        let minArcSeparation = totalLength * 0.25
        var minGap: CGFloat = 1.0
        let strideStep = max(1, samples.count / 64)

        for i in stride(from: 0, to: samples.count, by: strideStep) {
            for j in stride(from: i + strideStep, to: samples.count, by: strideStep) {
                let arcDist = cumulativeLengths[j] - cumulativeLengths[i]
                if arcDist < minArcSeparation {
                    continue
                }
                let euclidDist = hypot(samples[j].x - samples[i].x, samples[j].y - samples[i].y)
                if euclidDist < arcDist * 0.45 && euclidDist < minGap {
                    minGap = euclidDist
                }
            }
        }
        return minGap
    }
}

// MARK: - Curated Catalog (6 Pre-Writing Paths + 6 Single-Stroke Early Letters)

public enum TracerPathCatalog {
    public static let preWritingPaths: [TracerPathDefinition] = [
        // 1. Gentle Straight Path (Bee -> Flower)
        TracerPathDefinition(
            id: "gentle-straight",
            set: .preWriting,
            indexInSet: 0,
            title: "Gentle Straight",
            defaultGuide: .bee,
            defaultDestination: .flower,
            rawPoints: [
                CGPoint(x: 0.14, y: 0.50),
                CGPoint(x: 0.86, y: 0.50)
            ]
        ),
        // 2. Rolling Meadow Curve (Snail -> Leaf)
        TracerPathDefinition(
            id: "rolling-meadow",
            set: .preWriting,
            indexInSet: 1,
            title: "Rolling Meadow",
            defaultGuide: .snail,
            defaultDestination: .leaf,
            rawPoints: (0...80).map { i in
                let t = CGFloat(i) / 80.0
                let x = 0.14 + 0.72 * t
                let y = 0.50 - 0.20 * sin(t * .pi * 2.0)
                return CGPoint(x: x, y: y)
            }
        ),
        // 3. Sunny Hill Rainbow Arc (Ladybug -> Flower)
        TracerPathDefinition(
            id: "sunny-hill",
            set: .preWriting,
            indexInSet: 2,
            title: "Sunny Hill",
            defaultGuide: .ladybug,
            defaultDestination: .flower,
            rawPoints: (0...80).map { i in
                let t = CGFloat(i) / 80.0
                let angle = CGFloat.pi - (t * CGFloat.pi)
                let x = 0.50 + 0.36 * cos(angle)
                let y = 0.68 - 0.42 * sin(angle)
                return CGPoint(x: x, y: y)
            }
        ),
        // 4. Stepping Zigzag — 3 soft-cornered mountain peaks (Bee -> Leaf)
        TracerPathDefinition(
            id: "stepping-zigzag",
            set: .preWriting,
            indexInSet: 3,
            title: "Stepping Peaks",
            defaultGuide: .bee,
            defaultDestination: .leaf,
            rawPoints: roundedPolyline(
                vertices: [
                    CGPoint(x: 0.12, y: 0.68),
                    CGPoint(x: 0.25, y: 0.32),
                    CGPoint(x: 0.38, y: 0.68),
                    CGPoint(x: 0.50, y: 0.32),
                    CGPoint(x: 0.62, y: 0.68),
                    CGPoint(x: 0.75, y: 0.32),
                    CGPoint(x: 0.88, y: 0.68)
                ],
                cornerFraction: 0.26,
                stepsPerArc: 10
            )
        ),
        // 5. Lazy River S-Wave (Snail -> Flower)
        TracerPathDefinition(
            id: "lazy-river",
            set: .preWriting,
            indexInSet: 4,
            title: "Lazy River",
            defaultGuide: .snail,
            defaultDestination: .flower,
            rawPoints: cubicBezierSamples(
                p0: CGPoint(x: 0.16, y: 0.28),
                p1: CGPoint(x: 0.84, y: 0.14),
                p2: CGPoint(x: 0.16, y: 0.86),
                p3: CGPoint(x: 0.84, y: 0.72),
                steps: 100
            )
        ),
        // 6. Garden Spiral Curl — wide open 1.25 turns into center leaf (Ladybug -> Leaf)
        TracerPathDefinition(
            id: "garden-spiral",
            set: .preWriting,
            indexInSet: 5,
            title: "Garden Spiral",
            defaultGuide: .ladybug,
            defaultDestination: .leaf,
            rawPoints: (0...140).map { i in
                let t = CGFloat(i) / 140.0
                let turns: CGFloat = 1.25
                let theta = -CGFloat.pi * 0.5 + t * turns * 2.0 * CGFloat.pi
                let radiusX = 0.36 - 0.25 * t
                let radiusY = 0.36 - 0.25 * t
                return CGPoint(
                    x: 0.50 + radiusX * cos(theta),
                    y: 0.50 + radiusY * sin(theta)
                )
            }
        )
    ]

    public static let earlyLetterPaths: [TracerPathDefinition] = [
        // 1. C (Bee -> Flower, Cloud)
        TracerPathDefinition(
            id: "letter-c",
            set: .earlyLetters,
            indexInSet: 0,
            title: "Letter C",
            defaultGuide: .bee,
            defaultDestination: .flower,
            letterAnchor: .cloud,
            rawPoints: (0...90).map { i in
                let t = CGFloat(i) / 90.0
                // Counter-clockwise arc from upper-right (~42 deg) to lower-right (~318 deg)
                let startAngle: CGFloat = -CGFloat.pi * 0.22
                let endAngle: CGFloat = -CGFloat.pi * 1.78
                let angle = startAngle + (endAngle - startAngle) * t
                return CGPoint(
                    x: 0.52 + 0.28 * cos(angle),
                    y: 0.50 + 0.31 * sin(angle)
                )
            }
        ),
        // 2. O (Snail -> Leaf, Owl) — explicit ~24° angular gap between Start & End
        TracerPathDefinition(
            id: "letter-o",
            set: .earlyLetters,
            indexInSet: 1,
            title: "Letter O",
            defaultGuide: .snail,
            defaultDestination: .leaf,
            letterAnchor: .owl,
            rawPoints: (0...120).map { i in
                let t = CGFloat(i) / 120.0
                let gapRadians: CGFloat = 24.0 * CGFloat.pi / 180.0
                let sweep = (2.0 * CGFloat.pi) - gapRadians
                // Start just to the left of top-center, sweep counter-clockwise to just right of top-center
                let startAngle = -CGFloat.pi * 0.5 - gapRadians * 0.5
                let angle = startAngle - t * sweep
                return CGPoint(
                    x: 0.50 + 0.27 * cos(angle),
                    y: 0.50 + 0.31 * sin(angle)
                )
            }
        ),
        // 3. S (Ladybug -> Flower, Sun)
        TracerPathDefinition(
            id: "letter-s",
            set: .earlyLetters,
            indexInSet: 2,
            title: "Letter S",
            defaultGuide: .ladybug,
            defaultDestination: .flower,
            letterAnchor: .sun,
            rawPoints:
                cubicBezierSamples(
                    p0: CGPoint(x: 0.66, y: 0.24),
                    p1: CGPoint(x: 0.26, y: 0.14),
                    p2: CGPoint(x: 0.22, y: 0.46),
                    p3: CGPoint(x: 0.50, y: 0.50),
                    steps: 60
                )
                + cubicBezierSamples(
                    p0: CGPoint(x: 0.50, y: 0.50),
                    p1: CGPoint(x: 0.78, y: 0.54),
                    p2: CGPoint(x: 0.74, y: 0.86),
                    p3: CGPoint(x: 0.34, y: 0.76),
                    steps: 60
                ).dropFirst()
        ),
        // 4. L (Bee -> Leaf, Leaf)
        TracerPathDefinition(
            id: "letter-l",
            set: .earlyLetters,
            indexInSet: 3,
            title: "Letter L",
            defaultGuide: .bee,
            defaultDestination: .leaf,
            letterAnchor: .leaf,
            rawPoints: roundedPolyline(
                vertices: [
                    CGPoint(x: 0.34, y: 0.20),
                    CGPoint(x: 0.34, y: 0.78),
                    CGPoint(x: 0.74, y: 0.78)
                ],
                cornerFraction: 0.18,
                stepsPerArc: 16
            )
        ),
        // 5. a (Snail -> Flower, Apple) — classic single-story handwritten ɑ (bowl + right vertical tail)
        TracerPathDefinition(
            id: "letter-a",
            set: .earlyLetters,
            indexInSet: 4,
            title: "Letter a",
            defaultGuide: .snail,
            defaultDestination: .flower,
            letterAnchor: .apple,
            rawPoints: singleStoryLowercaseA()
        ),
        // 6. m (Ladybug -> Leaf, Mushroom) — gentle double-arch hops across the mat
        TracerPathDefinition(
            id: "letter-m",
            set: .earlyLetters,
            indexInSet: 5,
            title: "Letter m",
            defaultGuide: .ladybug,
            defaultDestination: .leaf,
            letterAnchor: .mushroom,
            rawPoints: doubleArchLowercaseM()
        )
    ]

    public static var allPaths: [TracerPathDefinition] {
        preWritingPaths + earlyLetterPaths
    }

    public static func paths(for set: TracerPathSet) -> [TracerPathDefinition] {
        switch set {
        case .preWriting: return preWritingPaths
        case .earlyLetters: return earlyLetterPaths
        }
    }

    public static func path(for set: TracerPathSet, index: Int) -> TracerPathDefinition {
        let list = paths(for: set)
        guard !list.isEmpty else { return preWritingPaths[0] }
        let safeIndex = ((index % list.count) + list.count) % list.count
        return list[safeIndex]
    }

    // MARK: - Curve Generators

    private static func cubicBezierSamples(
        p0: CGPoint,
        p1: CGPoint,
        p2: CGPoint,
        p3: CGPoint,
        steps: Int
    ) -> [CGPoint] {
        (0...steps).map { i in
            let t = CGFloat(i) / CGFloat(steps)
            let mt = 1 - t
            let x = mt * mt * mt * p0.x
                + 3 * mt * mt * t * p1.x
                + 3 * mt * t * t * p2.x
                + t * t * t * p3.x
            let y = mt * mt * mt * p0.y
                + 3 * mt * mt * t * p1.y
                + 3 * mt * t * t * p2.y
                + t * t * t * p3.y
            return CGPoint(x: x, y: y)
        }
    }

    private static func quadraticBezierSamples(
        p0: CGPoint,
        p1: CGPoint,
        p2: CGPoint,
        steps: Int
    ) -> [CGPoint] {
        (0...steps).map { i in
            let t = CGFloat(i) / CGFloat(steps)
            let mt = 1 - t
            return CGPoint(
                x: mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x,
                y: mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y
            )
        }
    }

    private static func roundedPolyline(
        vertices: [CGPoint],
        cornerFraction: CGFloat,
        stepsPerArc: Int
    ) -> [CGPoint] {
        guard vertices.count >= 3 else { return vertices }
        var pts: [CGPoint] = [vertices[0]]
        for i in 1..<(vertices.count - 1) {
            let prev = vertices[i - 1]
            let curr = vertices[i]
            let next = vertices[i + 1]
            let before = CGPoint(
                x: curr.x + (prev.x - curr.x) * cornerFraction,
                y: curr.y + (prev.y - curr.y) * cornerFraction
            )
            let after = CGPoint(
                x: curr.x + (next.x - curr.x) * cornerFraction,
                y: curr.y + (next.y - curr.y) * cornerFraction
            )
            pts.append(before)
            let arc = quadraticBezierSamples(p0: before, p1: curr, p2: after, steps: stepsPerArc)
            pts.append(contentsOf: arc.dropFirst())
        }
        pts.append(vertices[vertices.count - 1])
        return pts
    }

    /// Single-story handwritten `ɑ`: starts upper-right of the rounded bowl, sweeps counter-clockwise
    /// around the bowl back up to the top-right, then descends smoothly into a short right vertical tail.
    private static func singleStoryLowercaseA() -> [CGPoint] {
        let bowlCenter = CGPoint(x: 0.44, y: 0.54)
        let rx: CGFloat = 0.21
        let ry: CGFloat = 0.22
        let bowl = (0...80).map { i -> CGPoint in
            let t = CGFloat(i) / 80.0
            let startAngle: CGFloat = -CGFloat.pi * 0.18
            let endAngle: CGFloat = -CGFloat.pi * 2.12
            let angle = startAngle + (endAngle - startAngle) * t
            return CGPoint(
                x: bowlCenter.x + rx * cos(angle),
                y: bowlCenter.y + ry * sin(angle)
            )
        }
        let stemTop = bowl.last ?? CGPoint(x: 0.64, y: 0.42)
        let stem = cubicBezierSamples(
            p0: stemTop,
            p1: CGPoint(x: 0.66, y: 0.52),
            p2: CGPoint(x: 0.66, y: 0.68),
            p3: CGPoint(x: 0.68, y: 0.77),
            steps: 36
        )
        return bowl + stem.dropFirst()
    }

    /// Continuous double-arch lowercase `m` with zero teleport jumps:
    /// down left stem -> smooth retrace up -> arch 1 down -> smooth retrace up -> arch 2 down.
    private static func doubleArchLowercaseM() -> [CGPoint] {
        let leftStemDown: [CGPoint] = (0...18).map { i in
            let t = CGFloat(i) / 18.0
            return CGPoint(x: 0.18, y: 0.34 + 0.42 * t)
        }
        let leftStemRetraceUp: [CGPoint] = (1...10).map { i in
            let t = CGFloat(i) / 10.0
            return CGPoint(x: 0.18, y: 0.76 - 0.20 * t)
        }
        let arch1 = cubicBezierSamples(
            p0: CGPoint(x: 0.18, y: 0.56),
            p1: CGPoint(x: 0.24, y: 0.22),
            p2: CGPoint(x: 0.49, y: 0.22),
            p3: CGPoint(x: 0.50, y: 0.76),
            steps: 44
        )
        let midStemRetraceUp: [CGPoint] = (1...10).map { i in
            let t = CGFloat(i) / 10.0
            return CGPoint(x: 0.50, y: 0.76 - 0.20 * t)
        }
        let arch2 = cubicBezierSamples(
            p0: CGPoint(x: 0.50, y: 0.56),
            p1: CGPoint(x: 0.56, y: 0.22),
            p2: CGPoint(x: 0.81, y: 0.22),
            p3: CGPoint(x: 0.82, y: 0.76),
            steps: 44
        )
        return leftStemDown
            + leftStemRetraceUp
            + arch1.dropFirst()
            + midStemRetraceUp
            + arch2.dropFirst()
    }
}
