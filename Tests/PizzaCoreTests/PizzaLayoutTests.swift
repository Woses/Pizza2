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

    func testBothOfferActionsAreDirectAndKeepTheirLabels() {
        XCTAssertEqual(PizzaGlobalAction.addOffer.title, "Angebot hinzufügen")
        XCTAssertEqual(PizzaGlobalAction.assembleBuilder.title, "Beleger zusammenstellen")
        XCTAssertEqual(PizzaGlobalAction.dataHelp.title, "Daten & Hilfe")
        XCTAssertEqual(PizzaGlobalAction.addOffer.accessibilityIdentifier, "addOffer")
        XCTAssertEqual(PizzaGlobalAction.assembleBuilder.accessibilityIdentifier, "assembleBuilder")
        XCTAssertEqual(PizzaGlobalAction.dataHelp.accessibilityIdentifier, "dataHelp")

        let viewports: [(PizzaLayoutSize, Bool)] = [
            (PizzaLayoutSize(width: 320, height: 640), false),
            (PizzaLayoutSize(width: 390, height: 844), false),
            (PizzaLayoutSize(width: 390, height: 844), true),
            (PizzaLayoutSize(width: 844, height: 390), false),
            (PizzaLayoutSize(width: 768, height: 340), false),
            (PizzaLayoutSize(width: 768, height: 339), false),
        ]
        for (viewport, accessibilityText) in viewports {
            let layout = PizzaLayoutEngine.decide(viewport: viewport)
            let width = layout.placement == .rail
                ? (layout.railRegion?.width ?? PizzaLayoutRules.railWidth)
                : layout.contentRegion.width
            let actions = PizzaActionBarEngine.decide(placement: layout.placement,
                                                      availableWidth: width,
                                                      isAccessibilityTextSize: accessibilityText)
            XCTAssertTrue(actions.directActions.contains(.addOffer), "\(viewport) \(accessibilityText)")
            XCTAssertTrue(actions.directActions.contains(.assembleBuilder), "\(viewport) \(accessibilityText)")
            XCTAssertTrue(actions.directActions.contains(.dataHelp), "\(viewport) \(accessibilityText)")
            XCTAssertGreaterThanOrEqual(actions.minimumTouchTarget, PizzaLayoutRules.minimumTouchTarget)
        }
    }

    func testActionBarAdaptsToWidthAndAccessibilityTextSize() {
        let narrow = PizzaActionBarEngine.decide(placement: .bottom, availableWidth: 320)
        XCTAssertEqual(narrow.layout, .stacked)
        XCTAssertFalse(narrow.showsFullHelpLabel)

        let regular = PizzaActionBarEngine.decide(placement: .bottom, availableWidth: 390)
        XCTAssertEqual(regular.layout, .stacked)

        let threshold = PizzaActionBarEngine.decide(placement: .bottom,
                                                    availableWidth: PizzaActionBarEngine.horizontalMinWidth)
        XCTAssertEqual(threshold.layout, .horizontal)
        XCTAssertTrue(threshold.showsFullHelpLabel)

        let belowThreshold = PizzaActionBarEngine.decide(placement: .bottom,
                                                         availableWidth: PizzaActionBarEngine.horizontalMinWidth - 1)
        XCTAssertEqual(belowThreshold.layout, .stacked)

        let rail = PizzaActionBarEngine.decide(placement: .rail, availableWidth: PizzaLayoutRules.railWidth)
        XCTAssertEqual(rail.layout, .rail)
        XCTAssertTrue(rail.showsFullHelpLabel)

        let accessibility = PizzaActionBarEngine.decide(placement: .bottom, availableWidth: 390,
                                                        isAccessibilityTextSize: true)
        XCTAssertEqual(accessibility.layout, .accessibleStack)
        XCTAssertTrue(accessibility.showsFullHelpLabel)

        let lowAccessibility = PizzaActionBarEngine.decide(
            placement: .bottom, availableWidth: 768, availableHeight: 339,
            isAccessibilityTextSize: true)
        XCTAssertEqual(lowAccessibility.layout, .stacked)
        XCTAssertTrue(lowAccessibility.directActions.contains(.addOffer))
        XCTAssertTrue(lowAccessibility.directActions.contains(.assembleBuilder))
    }

    func testLayoutTransitionsKeepDirectActionsAvailable() {
        let transitions: [(PizzaLayoutSize, PizzaActionBarPlacement)] = [
            (PizzaLayoutSize(width: 390, height: 844), .bottom),
            (PizzaLayoutSize(width: 844, height: 390), .rail),
            (PizzaLayoutSize(width: 768, height: 340), .rail),
            (PizzaLayoutSize(width: 768, height: 339), .bottom),
            (PizzaLayoutSize(width: 1240, height: 800), .rail),
        ]
        for (viewport, placement) in transitions {
            XCTAssertEqual(PizzaLayoutEngine.decide(viewport: viewport).placement, placement)
            let layout = PizzaLayoutEngine.decide(viewport: viewport)
            let actions = PizzaActionBarEngine.decide(
                placement: layout.placement,
                availableWidth: layout.placement == .rail ? PizzaLayoutRules.railWidth : layout.contentRegion.width)
            XCTAssertEqual(actions.directActions, PizzaGlobalAction.allCases)
        }
    }

    func testBottomActionClearanceKeepsButtonsOffTheScreenEdge() {
        XCTAssertEqual(PizzaLayoutRules.bottomActionClearance, 16)
        XCTAssertGreaterThanOrEqual(PizzaLayoutRules.bottomActionClearance, 14)
        XCTAssertGreaterThan(PizzaLayoutRules.bottomActionClearance, PizzaLayoutRules.actionSpacing)
    }
}
