import XCTest
import PizzaCore
@testable import PizzaStorage

/// Vertragstests für `OfferStore.setRating` (CONTRACT.md). Folgt dem Muster von
/// OfferStoreTests.swift (PizzaStorageTests hat PizzaStorage + PizzaCore als Abhängigkeit).
final class PizzaRatingsStoreTests: XCTestCase {
    private func offer(_ name: String = "A", rating: Int? = nil) throws -> PizzaOffer {
        try PizzaOffer(variety: "Margherita", shop: name,
                       size: PizzaSize(shape: .round, widthCM: 30), priceCents: 900, rating: rating)
    }

    @MainActor func testVertragSetRatingSpeichertFiltertUndLaesstFavoritUnberuehrt() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let file = OfferFile(url: dir.appendingPathComponent("offers.json"))
        let store = OfferStore(file: file)
        var a = try offer(); a.isFavorite = true
        XCTAssertTrue(store.save(a))

        XCTAssertTrue(store.setRating(a, to: 5))
        XCTAssertEqual(store.offers.first?.rating, 5)
        XCTAssertEqual(store.offers.first?.isFavorite, true)
        XCTAssertEqual(OfferStore(file: file).offers.first?.rating, 5)

        // Ungültige Werte werden abgelehnt und ändern nichts
        XCTAssertFalse(store.setRating(a, to: 0))
        XCTAssertFalse(store.setRating(a, to: 6))
        XCTAssertFalse(store.setRating(a, to: -1))
        XCTAssertEqual(store.offers.first?.rating, 5)
        XCTAssertEqual(store.errorMessage, PizzaError.invalidRating.errorDescription)

        // nil entfernt die Bewertung, Favorit bleibt
        XCTAssertTrue(store.setRating(a, to: nil))
        XCTAssertNil(store.offers.first?.rating)
        XCTAssertEqual(store.offers.first?.isFavorite, true)
        XCTAssertNil(OfferStore(file: file).offers.first?.rating)
    }

    @MainActor func testVertragBewertungUeberlebtBackupUndRestart() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let file = OfferFile(url: dir.appendingPathComponent("offers.json"))
        let store = OfferStore(file: file)
        let rated = try offer("A", rating: 4)
        XCTAssertTrue(store.save(rated))
        XCTAssertTrue(store.setRating(rated, to: 5))

        let backup = try PizzaBackup(offers: store.offers)
        let decoded = try PizzaBackup.decode(backup.data())
        XCTAssertEqual(decoded.offers.first?.rating, 5)
        XCTAssertEqual(try file.load().first?.rating, 5)
    }
}
