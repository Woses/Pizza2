import XCTest
@testable import PizzaCore

/// Verifies the curated example ratings against the binding rating contract:
/// unweighted arithmetic mean over rated offers only (`sum / count`).
final class PizzaRatingsExampleTests: XCTestCase {
    private struct Expected {
        let shop: String
        let count: Int
        let sum: Int
        var average: Double { Double(sum) / Double(count) }
    }

    private static let expected: [Expected] = [
        // 5×5★ + 5×4★ = 45/10 = 4,5
        Expected(shop: "Beispiel Pizzeria A", count: 10, sum: 45),
        // 8×4★ + 4×5★ = 52/12 = 4,333… (the user's 10×4 + 5×5 pattern, scaled to the 12 offers of this menu)
        Expected(shop: "Beispiel Pizzeria B", count: 12, sum: 52),
        // 1×5★ + 3×4★ + 1×3★ = 20/5 = 4,0
        Expected(shop: "Beispiel Pizzeria C", count: 5, sum: 20),
        // 7×5★ + 3×4★ = 47/10 = 4,7
        Expected(shop: "Beispiel Pizzeria D", count: 10, sum: 47),
        // 1×5★ + 2×4★ + 2×3★ + 1×2★ = 21/6 = 3,5
        Expected(shop: "Beispiel Pizzeria E", count: 6, sum: 21),
        // 3×5★ = 15/3 = 5,0
        Expected(shop: "Beispiel Pizzeria F", count: 3, sum: 15)
    ]

    func testExampleOffersCarryValidRatingsOrNil() throws {
        let offers = try PizzaExamples.makeOffers()
        let curated = offers.filter { $0.exampleSnapshot == PizzaExamples.snapshotDate }
        XCTAssertEqual(curated.count, 51)
        XCTAssertTrue(curated.contains { $0.rating == nil }, "some curated offers must stay unrated")
        XCTAssertTrue(curated.contains { $0.rating != nil }, "some curated offers must be rated")
        for offer in curated {
            if let rating = offer.rating {
                XCTAssertTrue((1...5).contains(rating), "rating \(rating) out of range for \(offer.shop) \(offer.variety)")
            }
        }
        // Researched rows stay unrated.
        let additions = offers.filter { $0.exampleSnapshot == PizzaExamples.researchedSnapshotDate }
        XCTAssertTrue(additions.allSatisfy { $0.rating == nil })
    }

    func testCuratedShopAveragesMatchRealArithmetic() throws {
        let offers = try PizzaExamples.makeOffers()
        let curated = offers.filter { $0.exampleSnapshot == PizzaExamples.snapshotDate }
        for expectation in Self.expected {
            let shopOffers = curated.filter { $0.shop == expectation.shop }
            let ratings = shopOffers.compactMap(\.rating)
            XCTAssertEqual(ratings.count, expectation.count, "count mismatch for \(expectation.shop)")
            XCTAssertEqual(ratings.reduce(0, +), expectation.sum, "sum mismatch for \(expectation.shop)")
            XCTAssertEqual(Double(ratings.reduce(0, +)) / Double(ratings.count), expectation.average, accuracy: 1e-9)
            // Shared helper must agree with the plain arithmetic.
            let summary = PizzaRatings.summary(for: curated, shop: expectation.shop)
            XCTAssertEqual(summary.count, expectation.count, "summary count mismatch for \(expectation.shop)")
            XCTAssertEqual(try XCTUnwrap(summary.average), expectation.average, accuracy: 1e-9)
            XCTAssertEqual(PizzaFormat.rating(expectation.average), String(format: "%.1f", expectation.average).replacingOccurrences(of: ".", with: ","))
        }
    }

    func testExampleShopBUsesEightFourStarAndFourFiveStarFor4Point333() throws {
        let offers = try PizzaExamples.makeOffers().filter { $0.exampleSnapshot == PizzaExamples.snapshotDate }
        let ratings = offers.filter { $0.shop == "Beispiel Pizzeria B" }.compactMap(\.rating)
        XCTAssertEqual(ratings.count, 12)
        XCTAssertEqual(ratings.filter { $0 == 4 }.count, 8)
        XCTAssertEqual(ratings.filter { $0 == 5 }.count, 4)
        let average = Double(ratings.reduce(0, +)) / Double(ratings.count)
        XCTAssertEqual(average, 4.0 + 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual((average * 10).rounded() / 10, 4.3, accuracy: 1e-9, "4,333… displays as 4,3")
        XCTAssertNotEqual(average, 4.5, "a plain average of 8×4★ + 4×5★ is 4,3 — never weight it to 4,5")
        let summary = PizzaRatings.summary(for: offers, shop: "Beispiel Pizzeria B")
        XCTAssertEqual(summary.count, 12)
        XCTAssertEqual(try XCTUnwrap(summary.average), 4.0 + 1.0 / 3.0, accuracy: 1e-9)
        XCTAssertEqual(PizzaFormat.rating(try XCTUnwrap(summary.average)), "4,3")
    }

    func testExampleShopAIsExactly4Point5() throws {
        let offers = try PizzaExamples.makeOffers().filter { $0.exampleSnapshot == PizzaExamples.snapshotDate }
        let ratings = offers.filter { $0.shop == "Beispiel Pizzeria A" }.compactMap(\.rating)
        XCTAssertEqual(ratings.filter { $0 == 5 }.count, 5)
        XCTAssertEqual(ratings.filter { $0 == 4 }.count, 5)
        XCTAssertEqual(Double(ratings.reduce(0, +)) / Double(ratings.count), 4.5, accuracy: 1e-9)
    }

    func testFavoriteChickenExampleIsRated() throws {
        let offers = try PizzaExamples.makeOffers()
        let chicken = offers.filter { $0.variety == PizzaCatalog.chicken }
        XCTAssertFalse(chicken.isEmpty)
        XCTAssertTrue(chicken.allSatisfy { $0.isFavorite })
        XCTAssertTrue(chicken.allSatisfy { $0.rating != nil }, "the favorite example must carry a rating")
    }

    func testReplacingExamplesPreservesRatingAndFavorite() throws {
        var examples = try PizzaExamples.makeOffers()
        let chickenIndex = try XCTUnwrap(examples.firstIndex { $0.variety == PizzaCatalog.chicken })
        let changedIndex = try XCTUnwrap(examples.firstIndex { $0.rating != nil && $0.variety != PizzaCatalog.chicken })

        // User changes: clear favorite and rating on chicken, favorite another offer, set a custom rating.
        examples[chickenIndex].isFavorite = false
        examples[chickenIndex].rating = nil
        examples[changedIndex].isFavorite = true
        examples[changedIndex].rating = 2

        let fresh = try PizzaExamples.makeOffers()
        let refreshed = try PizzaExamples.replacingExamples(in: examples)
        XCTAssertEqual(refreshed.count, fresh.count)

        XCTAssertFalse(refreshed[chickenIndex].isFavorite, "favorite change must survive refresh")
        XCTAssertNil(refreshed[chickenIndex].rating, "cleared rating must survive refresh")
        XCTAssertTrue(refreshed[changedIndex].isFavorite)
        XCTAssertEqual(refreshed[changedIndex].rating, 2, "user rating must survive refresh")

        // Every other catalog offer keeps exactly its curated rating and favorite flag.
        for (index, original) in fresh.enumerated() where index != chickenIndex && index != changedIndex {
            XCTAssertEqual(refreshed[index].rating, original.rating, "rating changed for \(original.shop) \(original.variety)")
            XCTAssertEqual(refreshed[index].isFavorite, original.isFavorite)
        }
    }

    func testRatingsRoundTripThroughJSON() throws {
        let offers = try PizzaExamples.makeOffers().filter { $0.exampleSnapshot == PizzaExamples.snapshotDate }
        let decoded = try JSONDecoder().decode([PizzaOffer].self, from: JSONEncoder().encode(offers))
        XCTAssertEqual(decoded, offers)
        XCTAssertEqual(decoded.compactMap(\.rating), offers.compactMap(\.rating))
    }
}
