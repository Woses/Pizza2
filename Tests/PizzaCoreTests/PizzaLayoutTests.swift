import XCTest
@testable import PizzaCore

final class PizzaLayoutTests: XCTestCase {
    func testPhonePortraitUsesBottomNavigation() {
        XCTAssertEqual(PizzaLayoutEngine.decide(viewport: PizzaLayoutSize(width: 320, height: 640)).placement, .bottom)
        XCTAssertEqual(PizzaLayoutEngine.decide(viewport: PizzaLayoutSize(width: 390, height: 844)).placement, .bottom)
    }

    func testRailNeedsMeasuredContentWidthAndRailHeight() {
        let below = PizzaLayoutEngine.decide(viewport: PizzaLayoutSize(width: 767, height: 500))
        XCTAssertEqual(below.placement, .bottom)
        XCTAssertEqual(below.reason, "narrow")
        let rail = PizzaLayoutEngine.decide(viewport: PizzaLayoutSize(width: 768, height: 500))
        XCTAssertEqual(rail.placement, .rail)
        XCTAssertEqual(rail.reason, "wide-short")
        XCTAssertEqual(rail.contentRegion.width, 580)
        XCTAssertEqual(rail.railRegion?.width, 168)
        XCTAssertEqual(rail.contentRegion.x + rail.contentRegion.width + 20, rail.railRegion?.x ?? -1)
        XCTAssertEqual(PizzaLayoutEngine.decide(viewport: PizzaLayoutSize(width: 768, height: 339)).placement, .bottom)
    }

    func testTwoSegmentsPutContentLeftAndNavigationRight() {
        let decision = PizzaLayoutEngine.decide(viewport: PizzaLayoutSize(width: 1240, height: 800), segments: [
            PizzaLayoutBox(x: 0, y: 0, width: 600, height: 800),
            PizzaLayoutBox(x: 640, y: 0, width: 600, height: 800),
        ])
        XCTAssertEqual(decision.placement, .rail)
        XCTAssertEqual(decision.reason, "two-usable-segments")
        XCTAssertEqual(decision.usableSegmentCount, 2)
        XCTAssertEqual(decision.railRegion?.x ?? -1, 1072)
        XCTAssertEqual(decision.contentRegion.width, 600)
    }

    func testLargestUsableSegmentOrViewportFallback() {
        let one = PizzaLayoutEngine.decide(viewport: PizzaLayoutSize(width: 1000, height: 700), segments: [
            PizzaLayoutBox(x: 0, y: 0, width: 900, height: 700),
            PizzaLayoutBox(x: 910, y: 0, width: 90, height: 700),
        ])
        XCTAssertEqual(one.usableSegmentCount, 1)
        XCTAssertEqual(one.width, 900)
        let none = PizzaLayoutEngine.decide(viewport: PizzaLayoutSize(width: 800, height: 600), segments: [
            PizzaLayoutBox(x: 0, y: 0, width: 100, height: 100),
        ])
        XCTAssertEqual(none.reason, "viewport-fallback")
        XCTAssertEqual(none.placement, .rail)
        XCTAssertEqual(none.usableSegmentCount, 0)
    }
}
