import XCTest
@testable import PizzaCore

/// Vertragstests für das Bewertungssystem (CONTRACT.md), unabhängig von den
/// Implementierungsbranches geschrieben. Klasse heißt bewusst *nicht*
/// `PizzaRatingsTests`, um Kollisionen mit Tests aus feature/ratings-model zu vermeiden.
final class PizzaRatingsVertragTests: XCTestCase {
    private func offer(shop: String = "A", rating: Int? = nil, id: UUID = UUID()) throws -> PizzaOffer {
        try PizzaOffer(id: id, variety: "Margherita", shop: shop,
                       size: PizzaSize(shape: .round, widthCM: 30), priceCents: 900, rating: rating)
    }

    // MARK: - Modell: Validierung

    func testVertragRating1Bis5UndNilErlaubt() throws {
        for stars in 1...5 {
            let offer = try offer(rating: stars)
            XCTAssertEqual(offer.rating, stars)
        }
        XCTAssertNil(try offer(rating: nil).rating)
        XCTAssertNil(try offer().rating)
    }

    func testVertragUngueltigeBewertungWirdAbgelehnt() throws {
        for stars in [0, 6, -1, 100] {
            XCTAssertThrowsError(try offer(rating: stars), "rating \(stars)")
            do {
                _ = try offer(rating: stars)
            } catch let error as PizzaError {
                XCTAssertEqual(error, .invalidRating)
                XCTAssertNotNil(error.errorDescription)
                XCTAssertTrue(error.errorDescription!.contains("Stern") || error.errorDescription!.contains("Bewertung"),
                              "deutsche Meldung erwartet, war: \(error.errorDescription!)")
            }
        }
    }

    func testVertragFavoritBleibtUnabhaengigVonBewertung() throws {
        var offer = try offer(rating: 4)
        offer.isFavorite = true
        XCTAssertEqual(offer.rating, 4)
        XCTAssertTrue(offer.isFavorite)
        var unrated = try offer()
        unrated.isFavorite = true
        XCTAssertNil(unrated.rating)
        XCTAssertTrue(unrated.isFavorite)
    }

    // MARK: - Codable

    func testVertragRoundtripBewahrtBewertungUndNil() throws {
        let rated = try offer(rating: 3)
        let unrated = try offer(shop: "B", rating: nil)
        let decoded = try JSONDecoder().decode([PizzaOffer].self, from: JSONEncoder().encode([rated, unrated]))
        XCTAssertEqual(decoded, [rated, unrated])
        XCTAssertEqual(decoded[0].rating, 3)
        XCTAssertNil(decoded[1].rating)
    }

    func testVertragAlteDateienOhneRatingSindLesbarUndNil() throws {
        let old = try offer(rating: nil)
        let encoded = try JSONEncoder().encode(old)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        object.removeValue(forKey: "rating")
        let decoded = try JSONDecoder().decode(PizzaOffer.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertNil(decoded.rating)
        XCTAssertEqual(decoded, old)
    }

    func testVertragUngueltigeRatingWerteInJSONWerdenAbgelehnt() throws {
        let base = try offer(rating: 4)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(base)) as? [String: Any])
        for invalid in [0, 6, -1, 4.5] as [Any] {
            var copy = object
            copy["rating"] = invalid
            let data = try JSONSerialization.data(withJSONObject: copy)
            XCTAssertThrowsError(try JSONDecoder().decode(PizzaOffer.self, from: data), "rating \(invalid)")
        }
        for invalid in ["4", "fünf", true] as [Any] {
            var copy = object
            copy["rating"] = invalid
            let data = try JSONSerialization.data(withJSONObject: copy)
            XCTAssertThrowsError(try JSONDecoder().decode(PizzaOffer.self, from: data), "rating \(invalid)")
        }
        // Fehlendes Feld bleibt erlaubt
        object.removeValue(forKey: "rating")
        XCTAssertNoThrow(try JSONDecoder().decode(PizzaOffer.self, from: JSONSerialization.data(withJSONObject: object)))
    }

    // MARK: - Durchschnitt

    func testVertrag10mal4Plus5mal5Ergibt65Durch15UndDeutsch4Komma3() throws {
        var offers: [PizzaOffer] = []
        for _ in 0..<10 { offers.append(try offer(rating: 4)) }
        for _ in 0..<5 { offers.append(try offer(rating: 5)) }
        let summary = PizzaRatings.summary(for: offers)
        XCTAssertEqual(summary.count, 15)
        XCTAssertEqual(try XCTUnwrap(summary.average), 65.0 / 15.0, accuracy: 1e-12)
        XCTAssertEqual(PizzaFormat.rating(try XCTUnwrap(summary.average)), "4,3")
    }

    func testVertrag5mal5Plus5mal4Ergibt4Komma5() throws {
        let offers = try (0..<5).map { _ in try offer(rating: 5) } + (0..<5).map { _ in try offer(rating: 4) }
        let summary = PizzaRatings.summary(for: offers)
        XCTAssertEqual(summary.count, 10)
        XCTAssertEqual(try XCTUnwrap(summary.average), 4.5, accuracy: 1e-12)
        XCTAssertEqual(PizzaFormat.rating(4.5), "4,5")
        XCTAssertEqual(PizzaFormat.rating(4), "4,0")
    }

    func testVertragUnbewerteteZaehlenNichtUndLeereListeErgibtNil() throws {
        let summary = PizzaRatings.summary(for: try [offer(rating: 3), offer(rating: nil), offer()])
        XCTAssertEqual(summary.count, 1)
        XCTAssertEqual(try XCTUnwrap(summary.average), 3.0, accuracy: 1e-12)

        let empty = PizzaRatings.summary(for: [])
        XCTAssertNil(empty.average)
        XCTAssertEqual(empty.count, 0)

        let onlyUnrated = PizzaRatings.summary(for: try [offer(), offer(shop: "B")])
        XCTAssertNil(onlyUnrated.average)
        XCTAssertEqual(onlyUnrated.count, 0)
    }

    func testVertragGeschaeftsfilterIgnoriertGrossKleinschreibungUndFremdeGeschaefte() throws {
        let offers = try [offer(shop: "Pizzeria Vertrag", rating: 5),
                          offer(shop: "pizzeria vertrag", rating: 3),
                          offer(shop: "Andere Pizzeria", rating: 2)]
        let filtered = PizzaRatings.summary(for: offers, shop: "PIZZERIA VERTRAG")
        XCTAssertEqual(filtered.count, 2)
        XCTAssertEqual(try XCTUnwrap(filtered.average), 4.0, accuracy: 1e-12)

        let none = PizzaRatings.summary(for: offers, shop: "Unbekannt")
        XCTAssertNil(none.average)
        XCTAssertEqual(none.count, 0)
    }

    // MARK: - Backup, Import, Beispiele

    func testVertragBackupRoundtripBewahrtBewertung() throws {
        let rated = try offer(rating: 5)
        let unrated = try offer(shop: "B", rating: nil)
        let backup = try PizzaBackup(offers: [rated, unrated])
        let decoded = try PizzaBackup.decode(backup.data())
        XCTAssertEqual(decoded.offers, [rated, unrated])
        XCTAssertEqual(decoded.offers.map(\.rating), [5, nil])
        // Alte Rohliste bleibt importierbar
        let legacy = try PizzaBackup.decode(JSONEncoder().encode([rated, unrated]))
        XCTAssertEqual(legacy.offers.map(\.rating), [5, nil])
    }

    func testVertragImportPlanBehandeltBewertungAlsInhalt() throws {
        let ratedFour = try offer(rating: 4)
        let ratedFive = try offer(rating: 5)
        // gleicher Inhalt, andere Bewertung → neues Angebot
        let different = try PizzaImportPlan(existing: [ratedFour], incoming: [ratedFive])
        XCTAssertEqual(different.additions.map(\.rating), [5])
        XCTAssertEqual(different.unchanged, 0)
        // gleiche Kennung, andere Bewertung → Konflikt
        let changed = try offer(rating: 5, id: ratedFour.id)
        let conflict = try PizzaImportPlan(existing: [ratedFour], incoming: [changed])
        XCTAssertEqual(conflict.conflicts, 1)
        XCTAssertEqual(conflict.unchanged, 0)
        XCTAssertTrue(conflict.additions.isEmpty)
        // gleicher Inhalt inkl. Bewertung, andere Kennung → bereits vorhanden
        XCTAssertEqual(try PizzaImportPlan(existing: [ratedFour], incoming: [try offer(rating: 4)]).unchanged, 1)
        // unbewertet und bewertet sind verschieden
        XCTAssertEqual(try PizzaImportPlan(existing: [ratedFour], incoming: [try offer(rating: nil)]).additions.count, 1)
    }

    func testVertragBeispielRefreshBewahrtNutzerbewertungUndFavorit() throws {
        let examples = try PizzaExamples.makeOffers()
        let first = try XCTUnwrap(examples.first)
        var old = first
        old.rating = 5
        old.isFavorite = true
        let refreshed = try PizzaExamples.replacingExamples(in: [old])
        let match = try XCTUnwrap(refreshed.first { $0.isExample && $0.shop == old.shop && $0.variety == old.variety && $0.size == old.size })
        XCTAssertEqual(match.rating, old.rating, "Beispiel-Refresh muss die Nutzerbewertung erhalten")
        XCTAssertEqual(match.isFavorite, old.isFavorite)
    }
}
