import XCTest
@testable import PizzaCore

final class PizzaCoreTests: XCTestCase {
    func testRoundAreaUsesSquareDecimetres() throws {
        let size = try PizzaSize(shape: .round, widthCM: 30)
        XCTAssertEqual(size.areaDM2, 7.0685834705770345, accuracy: 1e-10)
        let offer = try PizzaOffer(variety: "Margherita", shop: "A", size: size, priceCents: 900)
        XCTAssertEqual(offer.eurosPerDM2, 1.2732395447351628, accuracy: 1e-10)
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
        XCTAssertEqual(offers.count, 48)
        XCTAssertEqual(Set(offers.map(\.shop)).count, 5)
        XCTAssertTrue(offers.allSatisfy { $0.isExample && $0.exampleSnapshot == PizzaExamples.snapshotDate })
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
        XCTAssertEqual(refreshed.count, 49)
        XCTAssertEqual(refreshed.first, own)
        XCTAssertEqual(Set(refreshed.map(\.id)).count, 49)
    }

    func testOlderSavedOffersStillLoadWithoutExampleSnapshot() throws {
        let old = try PizzaOffer(variety: "Salami", shop: "Alt", size: PizzaSize(shape: .round, widthCM: 28), priceCents: 900, isExample: true)
        let encoded = try JSONEncoder().encode(old)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        object.removeValue(forKey: "exampleSnapshot")
        let decoded = try JSONDecoder().decode(PizzaOffer.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertEqual(decoded, old)
        XCTAssertNil(decoded.exampleSnapshot)
    }
}
