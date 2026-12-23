import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
/// Scalar/geometry aliases keep the Apple API identical to CoreGraphics while
/// allowing the pure layout logic to compile and be tested on Linux Swift.
public typealias PizzaLayoutScalar = CGFloat
public typealias PizzaLayoutSize = CGSize
public typealias PizzaLayoutBox = CGRect
#else
public typealias PizzaLayoutScalar = Double

public struct PizzaLayoutSize: Equatable, Sendable {
    public var width: PizzaLayoutScalar
    public var height: PizzaLayoutScalar
    public init(width: PizzaLayoutScalar, height: PizzaLayoutScalar) {
        self.width = width
        self.height = height
    }
}

public struct PizzaLayoutBox: Equatable, Sendable {
    public var x: PizzaLayoutScalar
    public var y: PizzaLayoutScalar
    public var width: PizzaLayoutScalar
    public var height: PizzaLayoutScalar
    public init(x: PizzaLayoutScalar, y: PizzaLayoutScalar, width: PizzaLayoutScalar, height: PizzaLayoutScalar) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
    public var minX: PizzaLayoutScalar { x }
    public var minY: PizzaLayoutScalar { y }
    public var maxX: PizzaLayoutScalar { x + width }
    public var maxY: PizzaLayoutScalar { y + height }
}
#endif

/// Shared responsive layout thresholds for Pizza² on Apple platforms.
/// Web mirrors these values in web/layout.mjs (LAYOUT_RULES).
public enum PizzaLayoutRules {
    public static let wideMinWidth: PizzaLayoutScalar = 768
    public static let railMinHeight: PizzaLayoutScalar = 340
    public static let contentMinWidth: PizzaLayoutScalar = 520
    public static let contentPadding: PizzaLayoutScalar = 24
    public static let railWidth: PizzaLayoutScalar = 168
    public static let gap: PizzaLayoutScalar = 20
    public static let shortMaxHeight: PizzaLayoutScalar = 600
    public static let segmentMinWidth: PizzaLayoutScalar = 240
    public static let segmentMinHeight: PizzaLayoutScalar = 320
    public static let minimumTouchTarget: PizzaLayoutScalar = 44
}

public enum PizzaActionBarPlacement: String, Equatable, Sendable {
    case bottom, rail
}

public struct PizzaLayoutRect: Equatable, Sendable {
    public var x: PizzaLayoutScalar
    public var y: PizzaLayoutScalar
    public var width: PizzaLayoutScalar
    public var height: PizzaLayoutScalar

    public init(x: PizzaLayoutScalar, y: PizzaLayoutScalar, width: PizzaLayoutScalar, height: PizzaLayoutScalar) {
        self.x = x; self.y = y; self.width = width; self.height = height
    }
}

public struct PizzaLayoutDecision: Equatable, Sendable {
    public var placement: PizzaActionBarPlacement
    public var reason: String
    public var width: PizzaLayoutScalar
    public var height: PizzaLayoutScalar
    public var contentRegion: PizzaLayoutRect
    public var railRegion: PizzaLayoutRect?
    public var usableSegmentCount: Int
}

public enum PizzaLayoutEngine {
    private static func usable(_ rect: PizzaLayoutBox) -> Bool {
        rect.width >= PizzaLayoutRules.segmentMinWidth && rect.height >= PizzaLayoutRules.segmentMinHeight
    }

    private static func fitsRail(_ rect: PizzaLayoutBox) -> Bool {
        let needed = PizzaLayoutRules.contentMinWidth + 2 * PizzaLayoutRules.contentPadding
            + PizzaLayoutRules.railWidth + PizzaLayoutRules.gap
        return rect.width >= PizzaLayoutRules.wideMinWidth && rect.width >= needed
            && rect.height >= PizzaLayoutRules.railMinHeight
    }

    private static func rect(_ value: PizzaLayoutBox) -> PizzaLayoutRect {
        PizzaLayoutRect(x: value.minX, y: value.minY, width: value.width, height: value.height)
    }

    private static func bottom(_ surface: PizzaLayoutBox, reason: String, count: Int) -> PizzaLayoutDecision {
        PizzaLayoutDecision(placement: .bottom, reason: reason, width: surface.width, height: surface.height,
                            contentRegion: rect(surface), railRegion: nil, usableSegmentCount: count)
    }

    private static func rail(_ surface: PizzaLayoutBox, reason: String, count: Int) -> PizzaLayoutDecision {
        let contentWidth = surface.width - PizzaLayoutRules.railWidth - PizzaLayoutRules.gap
        let navigation = PizzaLayoutBox(x: surface.maxX - PizzaLayoutRules.railWidth, y: surface.minY,
                                width: PizzaLayoutRules.railWidth, height: surface.height)
        return PizzaLayoutDecision(placement: .rail, reason: reason, width: surface.width, height: surface.height,
                                   contentRegion: PizzaLayoutRect(x: surface.minX, y: surface.minY, width: contentWidth, height: surface.height),
                                   railRegion: rect(navigation), usableSegmentCount: count)
    }

    private static func single(_ surface: PizzaLayoutBox, count: Int, segmentContext: Bool) -> PizzaLayoutDecision {
        if surface.width < PizzaLayoutRules.wideMinWidth {
            return bottom(surface, reason: segmentContext ? "largest-usable-segment-narrow" : "narrow", count: count)
        }
        if surface.height < PizzaLayoutRules.railMinHeight {
            return bottom(surface, reason: "short-height", count: count)
        }
        if !fitsRail(surface) {
            return bottom(surface, reason: "insufficient-content-width", count: count)
        }
        return rail(surface, reason: surface.height <= PizzaLayoutRules.shortMaxHeight ? "wide-short" : "wide-single", count: count)
    }

    /// Applies the ordered rules from the product brief:
    /// 1. two usable side-by-side segments: content left, global navigation right;
    /// 2. otherwise the largest usable segment;
    /// 3. wide/short or wide single surfaces use the rail when the measured minimums fit;
    /// 4. narrow, too-short or missing segment APIs fall back to bottom navigation.
    public static func decide(viewport: PizzaLayoutSize, segments: [PizzaLayoutBox] = []) -> PizzaLayoutDecision {
        let whole = PizzaLayoutBox(x: 0, y: 0, width: viewport.width, height: viewport.height)
        let usableSegments = segments.filter(usable).sorted { $0.minX < $1.minX }
        if usableSegments.count >= 2,
           let content = usableSegments.first,
           let navigation = usableSegments.last,
           content.maxX <= navigation.minX + 0.01,
           navigation.width >= PizzaLayoutRules.railWidth,
           navigation.height >= PizzaLayoutRules.railMinHeight,
           content.width - 2 * PizzaLayoutRules.contentPadding >= PizzaLayoutRules.contentMinWidth,
           content.height >= PizzaLayoutRules.railMinHeight {
            let rail = PizzaLayoutBox(x: navigation.maxX - PizzaLayoutRules.railWidth, y: navigation.minY,
                              width: PizzaLayoutRules.railWidth, height: navigation.height)
            return PizzaLayoutDecision(placement: .rail, reason: "two-usable-segments",
                                       width: content.width + navigation.width, height: max(content.height, navigation.height),
                                       contentRegion: rect(content), railRegion: rect(rail),
                                       usableSegmentCount: usableSegments.count)
        }
        if !segments.isEmpty {
            if let largest = usableSegments.max(by: { $0.width * $0.height < $1.width * $1.height }) {
                return single(largest, count: usableSegments.count, segmentContext: true)
            }
            var fallback = single(whole, count: 0, segmentContext: false)
            fallback.reason = "viewport-fallback"
            return fallback
        }
        return single(whole, count: 0, segmentContext: false)
    }
}
