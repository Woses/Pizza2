import XCTest
@testable import PizzaCore

final class PizzaCoreTests: XCTestCase {
    func testRoundAreaUsesSquareDecimetres() throws {
        let size = try PizzaSize(shape: .round, widthCM: 30)
        XCTAssertEqual(size.areaDM2, 7.0685834705770345, accuracy: 1e-10)
        let offer = try PizzaOffer(variety: "Margherita", shop: "A", size: size, priceCents: 900)
        XCTAssertEqual(offer.eurosPerDM2, 1.2732395447351628, accuracy: 1e-10)
    }

    func testBuilderHelpExplainsWhatABelegerIs() throws {
        let topic = try XCTUnwrap(PizzaEditorHelp.topics["builder"])
        XCTAssertEqual(topic.title, "Beleger")
        XCTAssertTrue(topic.text.contains("Margherita-Basis"))
        XCTAssertTrue(topic.text.contains("Aufpreise"))
        XCTAssertTrue(topic.text.contains("selbst zusammengestellt"))
        XCTAssertTrue(topic.text.contains("symbolisch"))
        for key in ["overview", "name", "shop", "preset", "size", "price", "toppings", "example", "builder"] {
            let entry = try XCTUnwrap(PizzaEditorHelp.topics[key], key)
            XCTAssertFalse(entry.title.isEmpty, key)
            XCTAssertFalse(entry.text.isEmpty, key)
        }
    }

    func testRectangleAndEquivalentCircleCompareFairly() throws {
        let tray = try PizzaSize(shape: .rectangle, widthCM: 40, heightCM: 60)
        XCTAssertEqual(tray.areaDM2, 24)
        let circle = try PizzaSize(shape: .round, widthCM: 2 * sqrt(2400 / .pi))
        XCTAssertEqual(tray.areaDM2, circle.areaDM2, accuracy: 1e-10)
    }

    func testDoubleDiameterQuadruplesArea() throws {
        let a = try PizzaSize(shape: .round, widthCM: 26)
        let b = try PizzaSize(shape: .round, widthCM: 52)
        XCTAssertEqual(b.areaDM2 / a.areaDM2, 4, accuracy: 1e-10)
    }

    func testCheapestTotalIsNotNecessarilyBestValue() throws {
        let small = try PizzaOffer(variety: "Salami", shop: "A", size: PizzaSize(shape: .round, widthCM: 26), priceCents: 700)
        let big = try PizzaOffer(variety: "Salami", shop: "B", size: PizzaSize(shape: .round, widthCM: 32), priceCents: 900)
        let other = try PizzaOffer(variety: "Margherita", shop: "A", size: PizzaSize(shape: .round, widthCM: 32), priceCents: 500)
        XCTAssertEqual(PizzaComparison.ranked([small, big, other], variety: "salami").map(\.id), [big.id, small.id])
        XCTAssertEqual(PizzaComparison.ranked([small, big, other], variety: "Salami", shop: "a").count, 1)
    }

    func testGermanAndEnglishPriceInput() throws {
        XCTAssertEqual(try PizzaInput.cents("9,90"), 990)
        XCTAssertEqual(try PizzaInput.cents(" 12.5 "), 1250)
        XCTAssertEqual(try PizzaInput.cents("8"), 800)
        XCTAssertEqual(try PizzaInput.cents("100000"), 10_000_000)
        for value in ["0", "-3", "NaN", "1,234", "1.000,00", "100001", "", "3e2"] {
            XCTAssertThrowsError(try PizzaInput.cents(value), value)
        }
    }

    func testInvalidMeasurementsAndNamesAreRejected() throws {
        for value in [0.0, -1, 1e-200, .infinity, .nan, 1001] {
            XCTAssertThrowsError(try PizzaSize(shape: .round, widthCM: value))
        }
        XCTAssertThrowsError(try PizzaSize(shape: .rectangle, widthCM: 40, heightCM: 0))
        XCTAssertThrowsError(try PizzaOffer(variety: " ", shop: "A", size: PizzaSize(shape: .round, widthCM: 30), priceCents: 500))
        XCTAssertEqual(try PizzaInput.dimension("28,5"), 28.5)
    }

    func testPersistenceRoundTripAndCorruptDataProtection() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = OfferFile(url: directory.appendingPathComponent("offers.json"))
        XCTAssertTrue(try file.load().isEmpty)
        let offer = try PizzaOffer(variety: "Salami", shop: "B", size: PizzaSize(shape: .rectangle, widthCM: 40, heightCM: 60), priceCents: 2500)
        try file.save([offer])
        XCTAssertEqual(try file.load(), [offer])
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: file.url)) as? [[String: Any]])
        object[0]["priceCents"] = -100
        try JSONSerialization.data(withJSONObject: object).write(to: file.url)
        XCTAssertThrowsError(try file.load())
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.url.path))
    }

    func testRealMenuExamplesHaveNeutralNamesAndKnownSizes() throws {
        let offers = try PizzaExamples.makeOffers()
        let legacy = offers.filter { $0.exampleSnapshot == PizzaExamples.snapshotDate }
        let additions = offers.filter { $0.exampleSnapshot == PizzaExamples.researchedSnapshotDate }
        XCTAssertEqual(legacy.count, 51)
        XCTAssertEqual(Set(legacy.map(\.shop)).count, 6)
        XCTAssertFalse(additions.isEmpty)
        XCTAssertEqual(additions.count, PizzaExamples.researchedMenuRows.count)
        XCTAssertTrue(offers.allSatisfy { $0.isExample && $0.exampleSnapshot != nil })
        XCTAssertTrue(offers.allSatisfy { $0.shop.hasPrefix("Beispiel Pizzeria ") && $0.eurosPerDM2.isFinite })
        XCTAssertTrue(offers.contains { $0.size.shape == .round && $0.size.widthCM == 24 })
        XCTAssertTrue(offers.contains { $0.size.shape == .round && $0.size.widthCM == 34 })
        let sample = try XCTUnwrap(offers.first { $0.shop == "Beispiel Pizzeria A" && $0.variety == "Margherita" && $0.size.widthCM == 24 })
        XCTAssertEqual(sample.priceCents, 690)
    }

    func testRefreshingExamplesPreservesOwnOffersAndAvoidsDuplicates() throws {
        let own = try PizzaOffer(variety: "Eigene Pizza", shop: "Mein Laden", size: PizzaSize(shape: .round, widthCM: 34), priceCents: 1250)
        let first = try PizzaExamples.replacingExamples(in: [own])
        let refreshed = try PizzaExamples.replacingExamples(in: first)
        XCTAssertEqual(refreshed.count, try PizzaExamples.makeOffers().count + 1)
        XCTAssertEqual(refreshed.first, own)
        XCTAssertEqual(Set(refreshed.map(\.id)).count, refreshed.count)
    }

    func testOlderSavedOffersStillLoadWithoutExampleSnapshot() throws {
        let old = try PizzaOffer(variety: "Salami", shop: "Alt", size: PizzaSize(shape: .round, widthCM: 28), priceCents: 900, isExample: true)
        let encoded = try JSONEncoder().encode(old)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        object.removeValue(forKey: "exampleSnapshot")
        object.removeValue(forKey: "isFavorite")
        let decoded = try JSONDecoder().decode(PizzaOffer.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertEqual(decoded, old)
        XCTAssertNil(decoded.exampleSnapshot)
    }
    func testCombinedSearchBudgetSourceAndFavoriteFilters() throws {
        let size = try PizzaSize(shape: .round, widthCM: 30)
        let own = try PizzaOffer(variety: PizzaCatalog.chicken, shop: "Café", size: size, priceCents: 1200, isFavorite: true)
        let example = try PizzaOffer(variety: PizzaCatalog.chicken, shop: "Beispiel", size: size, priceCents: 900, isExample: true)
        XCTAssertEqual(PizzaComparison.ranked([own, example], query: "cafe", favoritesOnly: true, scope: .own, maximumPriceCents: 1200), [own])
        XCTAssertTrue(PizzaComparison.ranked([own], maximumPriceCents: 1199).isEmpty)
        XCTAssertEqual(PizzaComparison.ranked([own, example], scope: .examples), [example])
        XCTAssertTrue(PizzaComparison.ranked([example], favoritesOnly: true).isEmpty)
        XCTAssertEqual(PizzaComparison.ranked([own], query: "HAHNCHEN"), [own])
    }

    func testFavoritesPersistAndSurviveExampleRefresh() throws {
        var examples = try PizzaExamples.makeOffers()
        let chickenIndex = try XCTUnwrap(examples.firstIndex { $0.variety == PizzaCatalog.chicken })
        XCTAssertTrue(examples[chickenIndex].isFavorite)
        examples[chickenIndex].isFavorite = false
        examples[0].isFavorite = true
        let decoded = try JSONDecoder().decode([PizzaOffer].self, from: JSONEncoder().encode(examples))
        XCTAssertEqual(decoded, examples)
        let refreshed = try PizzaExamples.replacingExamples(in: decoded)
        XCTAssertTrue(refreshed[0].isFavorite)
        XCTAssertFalse(refreshed[chickenIndex].isFavorite)
        let chicken = refreshed.filter { $0.variety == PizzaCatalog.chicken }
        XCTAssertEqual(chicken.map(\.priceCents), [690, 950, 1350])
        XCTAssertEqual(chicken.map { $0.size.widthCM }, [28, 32, 40])
    }

    func testEveryPizzaArtworkHasMeasuredVisibleBounds() {
        for variety in PizzaCatalog.varieties {
            let bounds = PizzaCatalog.artworkBounds(for: variety)
            XCTAssertNotEqual(bounds, .full, variety)
            XCTAssertGreaterThan(bounds.width, 0, variety)
            XCTAssertGreaterThan(bounds.height, 0, variety)
            XCTAssertGreaterThanOrEqual(bounds.minX, 0, variety)
            XCTAssertGreaterThanOrEqual(bounds.minY, 0, variety)
            XCTAssertLessThanOrEqual(bounds.minX + bounds.width, bounds.sourceSize, variety)
            XCTAssertLessThanOrEqual(bounds.minY + bounds.height, bounds.sourceSize, variety)
        }
        XCTAssertEqual(PizzaCatalog.artworkBounds(for: "Unbekannte Sorte"), .full)
    }

}
