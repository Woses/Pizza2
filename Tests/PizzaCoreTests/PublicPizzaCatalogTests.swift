import Foundation
import XCTest
@testable import PizzaCore

final class PublicPizzaCatalogTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func pizza(city: String = "Köln", price: Int = 850, expires: Date? = nil, source: String = "https://example.org/menu") throws -> PublicPizzaDetails {
        PublicPizzaDetails(variety: "Margherita", shop: "Pizza Muster", city: city, branch: "Mitte",
                           size: try PizzaSize(shape: .round, widthCM: 28), priceCents: price,
                           source: URL(string: source)!, expiresAt: expires)
    }

    private func feed(_ entries: [PublicPizzaEntry]) throws -> PublicPizzaCatalog {
        struct Fixture: Encodable { let schemaVersion = 1; let entries: [PublicPizzaEntry] }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try PublicPizzaCatalog.decode(encoder.encode(Fixture(entries: entries)))
    }

    private func entry(_ id: String, _ details: PublicPizzaDetails) -> PublicPizzaEntry {
        PublicPizzaEntry(id: id, pizza: details, addedAt: start, updatedAt: start)
    }

    func testCheckedInFeedValidates() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let feed = try PublicPizzaCatalog.decode(Data(contentsOf: root.appendingPathComponent("catalog/pizza-prices.txt")))
        XCTAssertFalse(feed.entries.isEmpty)
        XCTAssertGreaterThanOrEqual(Set(feed.entries.map { $0.pizza.city }).count, 2)
        XCTAssertTrue(feed.entries.contains { $0.pizza.ingredients?.isEmpty == false })
    }

    func testCityIdentityAndPriceCorrections() throws {
        let first = try pizza()
        let correction = try pizza(city: " koln ", price: 999)
        XCTAssertEqual(first.identity, correction.identity)
        XCTAssertThrowsError(try feed([entry("one", first), entry("two", correction)]))
        let differentCity = try pizza(city: "Bonn")
        XCTAssertNoThrow(try feed([entry("one", first), entry("two", differentCity)]))
        XCTAssertThrowsError(try feed([entry("same", first), entry("same", differentCity)]))
    }

    func testPromotionDisappearsAtExactExpiry() throws {
        let expiry = start.addingTimeInterval(60)
        let catalog = try feed([entry("regular", pizza()), entry("promo", pizza(price: 550, expires: expiry))])
        XCTAssertEqual(catalog.visible(at: expiry.addingTimeInterval(-1), matching: "koln margh").map(\.id), ["promo", "regular"])
        XCTAssertEqual(catalog.visible(at: expiry).map(\.id), ["regular"])
        XCTAssertTrue(catalog.visible(at: expiry, matching: "Bonn").isEmpty)
    }

    func testRejectsBadDatesSourceAndSchema() throws {
        XCTAssertThrowsError(try PublicPizzaCatalog.decode(Data(#"{"schemaVersion":2,"entries":[]}"#.utf8)))
        XCTAssertThrowsError(try feed([entry("bad-source", pizza(source: "http://example.org/menu"))]))
        XCTAssertThrowsError(try feed([entry("past", pizza(expires: start))]))
        XCTAssertThrowsError(try feed([entry("bad id", pizza())]))
        XCTAssertThrowsError(try PublicPizzaCatalog.decode(Data(#"{"schemaVersion":1,"entries":[],"privateBackup":{}}"#.utf8)))
    }

    func testOptionalMenuIngredientsAreValidatedAndDoNotDefineIdentity() throws {
        let original = try pizza()
        let sourced = PublicPizzaDetails(variety: original.variety, shop: original.shop, city: original.city,
                                        branch: original.branch, size: original.size, priceCents: original.priceCents,
                                        source: original.source, ingredients: ["Tomatensauce", "Mozzarella"])
        XCTAssertEqual(sourced.identity, original.identity)
        XCTAssertEqual(try feed([entry("menu", sourced)]).entries.first?.pizza.ingredients, ["Tomatensauce", "Mozzarella"])
        let invalid = PublicPizzaDetails(variety: original.variety, shop: original.shop, city: original.city,
                                         branch: original.branch, size: original.size, priceCents: original.priceCents,
                                         source: original.source, ingredients: [" "])
        XCTAssertThrowsError(try feed([entry("menu", invalid)]))
    }

    func testProposalExportsOnlyPublicFields() throws {
        let export = try PublicPizzaCatalog.proposalJSON(for: pizza(), replacesID: "existing")
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(export.utf8)) as? [String: Any])
        XCTAssertEqual(Set(object.keys), ["schemaVersion", "replacesID", "pizza"])
        let fields = try XCTUnwrap(object["pizza"] as? [String: Any])
        XCTAssertEqual(Set(fields.keys), ["variety", "shop", "city", "branch", "size", "priceCents", "source"])
    }
}
