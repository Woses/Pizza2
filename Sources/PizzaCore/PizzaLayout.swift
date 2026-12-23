import Foundation
import CoreGraphics

/// Shared responsive layout thresholds for Pizza² on Apple platforms.
/// Web mirrors these values in web/layout.mjs (LAYOUT_RULES).
public enum PizzaLayoutRules {
    public static let wideMinWidth: CGFloat = 768
    public static let railMinHeight: CGFloat = 340
    public static let contentMinWidth: CGFloat = 520
    public static let contentPadding: CGFloat = 24
    public static let railWidth: CGFloat = 168
    public static let gap: CGFloat = 20
    public static let shortMaxHeight: CGFloat = 600
    public static let segmentMinWidth: CGFloat = 240
    public static let segmentMinHeight: CGFloat = 320
    public static let minimumTouchTarget: CGFloat = 44
}

public enum PizzaActionBarPlacement: String, Equatable, Sendable {
    case bottom, rail
}

public struct PizzaLayoutRect: Equatable, Sendable {
    public var x: CGFloat
    public var y: CGFloat
    public var width: CGFloat
    public var height: CGFloat

    public init(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        self.x = x; self.y = y; self.width = width; self.height = height
    }
}

public struct PizzaLayoutDecision: Equatable, Sendable {
    public var placement: PizzaActionBarPlacement
    public var reason: String
    public var width: CGFloat
    public var height: CGFloat
    public var contentRegion: PizzaLayoutRect
    public var railRegion: PizzaLayoutRect?
    public var usableSegmentCount: Int
}

public enum PizzaLayoutEngine {
    private static func usable(_ rect: CGRect) -> Bool {
        rect.width >= PizzaLayoutRules.segmentMinWidth && rect.height >= PizzaLayoutRules.segmentMinHeight
    }

    private static func fitsRail(_ rect: CGRect) -> Bool {
        let needed = PizzaLayoutRules.contentMinWidth + 2 * PizzaLayoutRules.contentPadding
            + PizzaLayoutRules.railWidth + PizzaLayoutRules.gap
        return rect.width >= PizzaLayoutRules.wideMinWidth && rect.width >= needed
            && rect.height >= PizzaLayoutRules.railMinHeight
    }

    private static func rect(_ value: CGRect) -> PizzaLayoutRect {
        PizzaLayoutRect(x: value.minX, y: value.minY, width: value.width, height: value.height)
    }

    private static func bottom(_ surface: CGRect, reason: String, count: Int) -> PizzaLayoutDecision {
        PizzaLayoutDecision(placement: .bottom, reason: reason, width: surface.width, height: surface.height,
                            contentRegion: rect(surface), railRegion: nil, usableSegmentCount: count)
    }

    private static func rail(_ surface: CGRect, reason: String, count: Int) -> PizzaLayoutDecision {
        let contentWidth = surface.width - PizzaLayoutRules.railWidth - PizzaLayoutRules.gap
        let navigation = CGRect(x: surface.maxX - PizzaLayoutRules.railWidth, y: surface.minY,
                                width: PizzaLayoutRules.railWidth, height: surface.height)
        return PizzaLayoutDecision(placement: .rail, reason: reason, width: surface.width, height: surface.height,
                                   contentRegion: PizzaLayoutRect(x: surface.minX, y: surface.minY, width: contentWidth, height: surface.height),
                                   railRegion: rect(navigation), usableSegmentCount: count)
    }

    private static func single(_ surface: CGRect, count: Int, segmentContext: Bool) -> PizzaLayoutDecision {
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
    public static func decide(viewport: CGSize, segments: [CGRect] = []) -> PizzaLayoutDecision {
        let whole = CGRect(origin: .zero, size: viewport)
        let usableSegments = segments.filter(usable).sorted { $0.minX < $1.minX }
        if usableSegments.count >= 2,
           let content = usableSegments.first,
           let navigation = usableSegments.last,
           content.maxX <= navigation.minX + 0.01,
           navigation.width >= PizzaLayoutRules.railWidth,
           navigation.height >= PizzaLayoutRules.railMinHeight,
           content.width - 2 * PizzaLayoutRules.contentPadding >= PizzaLayoutRules.contentMinWidth,
           content.height >= PizzaLayoutRules.railMinHeight {
            let rail = CGRect(x: navigation.maxX - PizzaLayoutRules.railWidth, y: navigation.minY,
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
