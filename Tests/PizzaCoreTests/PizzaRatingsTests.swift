import XCTest
@testable import PizzaCore

final class PizzaRatingsTests: XCTestCase {
    private func offer(shop: String = "A", rating: Int? = nil, id: UUID = UUID()) throws -> PizzaOffer {
        try PizzaOffer(id: id, variety: "Margherita", shop: shop,
                       size: PizzaSize(shape: .round, widthCM: 30), priceCents: 900, rating: rating)
    }

    func testRatingValidationInInitializer() throws {
        let valid = try offer(rating: 5)
        XCTAssertEqual(valid.rating, 5)
        XCTAssertNil(try offer().rating)
        for value in [0, 6, -1, 100] {
            XCTAssertThrowsError(try offer(rating: value), "rating \(value)") { error in
                guard case PizzaError.invalidRating = error else { return XCTFail("Unexpected error: \(error)") }
                XCTAssertEqual(error.localizedDescription, "Bitte vergib 1 bis 5 Sterne oder keine Bewertung.")
            }
        }
    }

    func testRatingCodableRoundTripIncludingNil() throws {
        let rated = try offer(rating: 4)
        let unrated = try offer(shop: "B", rating: nil)
        let decoded = try JSONDecoder().decode([PizzaOffer].self, from: JSONEncoder().encode([rated, unrated]))
        XCTAssertEqual(decoded, [rated, unrated])
        XCTAssertEqual(decoded[0].rating, 4)
        XCTAssertNil(decoded[1].rating)

        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(rated)) as? [String: Any])
        XCTAssertEqual(object["rating"] as? Int, 4)
        let nilObject = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(unrated)) as? [String: Any])
        XCTAssertNil(nilObject["rating"])
    }

    func testLegacyJSONWithoutRatingDecodesAsUnrated() throws {
        let old = try offer()
        let encoded = try JSONEncoder().encode(old)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        object.removeValue(forKey: "rating")
        let decoded = try JSONDecoder().decode(PizzaOffer.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertNil(decoded.rating)
        XCTAssertEqual(decoded, old)
    }

    func testInvalidRatingValuesAreRejectedWhenDecoding() throws {
        let base = try offer(rating: 4)
        let encoded = try JSONEncoder().encode(base)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        for invalid in [0, 6, -1, 4.5] as [Any] {
            var copy = object
            copy["rating"] = invalid
            let data = try JSONSerialization.data(withJSONObject: copy)
            XCTAssertThrowsError(try JSONDecoder().decode(PizzaOffer.self, from: data), "\(invalid)")
        }
        for invalid in ["4", "fünf", true] as [Any] {
            var copy = object
            copy["rating"] = invalid
            let data = try JSONSerialization.data(withJSONObject: copy)
            XCTAssertThrowsError(try JSONDecoder().decode(PizzaOffer.self, from: data), "\(invalid)")
        }
    }

    func testAverageUsesAllRatedOffersUnweighted() throws {
        var offers = [PizzaOffer]()
        for _ in 0..<10 { offers.append(try offer(rating: 4)) }
        for _ in 0..<5 { offers.append(try offer(rating: 5)) }
        let summary = PizzaRatings.summary(for: offers)
        XCTAssertEqual(summary.count, 15)
        XCTAssertEqual(try XCTUnwrap(summary.average), 65.0 / 15.0, accuracy: 1e-12)
        XCTAssertEqual(PizzaFormat.rating(try XCTUnwrap(summary.average)), "4,3")

        let half = try (0..<5).map { _ in try offer(rating: 5) } + (0..<5).map { _ in try offer(rating: 4) }
        let halfSummary = PizzaRatings.summary(for: half)
        XCTAssertEqual(try XCTUnwrap(halfSummary.average), 4.5, accuracy: 1e-12)
        XCTAssertEqual(PizzaFormat.rating(4.5), "4,5")
    }

    func testUnratedOffersAreIgnoredAndConversionsUseRealMean() throws {
        let offers = try [offer(rating: 3), offer(rating: nil), offer(rating: 4)]
        let summary = PizzaRatings.summary(for: offers)
        XCTAssertEqual(summary.count, 2)
        XCTAssertEqual(try XCTUnwrap(summary.average), 3.5, accuracy: 1e-12)
        XCTAssertEqual(PizzaFormat.rating(3.5), "3,5")
        XCTAssertEqual(PizzaFormat.rating(4.0), "4,0")
    }

    func testEmptyListHasNoRating() {
        let summary = PizzaRatings.summary(for: [])
        XCTAssertNil(summary.average)
        XCTAssertEqual(summary.count, 0)
    }

    func testShopFilterIsCaseInsensitiveAndIgnoresOtherShops() throws {
        let offers = try [offer(shop: "Mario", rating: 5), offer(shop: "mario", rating: 4),
                          offer(shop: "Marios", rating: 2), offer(shop: "Mario", rating: nil)]
        let summary = PizzaRatings.summary(for: offers, shop: "MARIO")
        XCTAssertEqual(summary.count, 2)
        XCTAssertEqual(try XCTUnwrap(summary.average), 4.5, accuracy: 1e-12)
        XCTAssertEqual(PizzaRatings.summary(for: offers, shop: "Unbekannt"), PizzaRatingSummary(average: nil, count: 0))
    }

    func testComparisonFilterByMinimumRatingKeepsRankingIntact() throws {
        let size = try PizzaSize(shape: .round, widthCM: 30)
        let unrated = try PizzaOffer(variety: "Salami", shop: "A", size: size, priceCents: 500)
        let low = try PizzaOffer(variety: "Salami", shop: "A", size: size, priceCents: 400, rating: 2)
        let high = try PizzaOffer(variety: "Salami", shop: "A", size: size, priceCents: 900, rating: 5)
        XCTAssertEqual(PizzaComparison.ranked([unrated, low, high]).map(\.id), [low.id, unrated.id, high.id])
        XCTAssertEqual(PizzaComparison.ranked([unrated, low, high], minimumRating: 4).map(\.id), [high.id])
        XCTAssertEqual(PizzaComparison.ranked([unrated, low, high], minimumRating: 1).map(\.id), [low.id, high.id])
        XCTAssertEqual(PizzaComparison.ranked([unrated, low, high], favoritesOnly: true, minimumRating: 4).count, 0)
    }
}
