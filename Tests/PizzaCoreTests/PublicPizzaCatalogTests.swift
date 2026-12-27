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

    func testSortByCityKeepsFreeTextSearch() throws {
        let a = PublicPizzaDetails(variety: "Funghi", shop: "A", city: "Berlin", branch: "Mitte 10115",
                                   size: try PizzaSize(shape: .round, widthCM: 28), priceCents: 700,
                                   source: URL(string: "https://example.org/a")!)
        let b = PublicPizzaDetails(variety: "Margherita", shop: "B", city: "Bonn", branch: "Zentrum 53111",
                                   size: try PizzaSize(shape: .round, widthCM: 28), priceCents: 600,
                                   source: URL(string: "https://example.org/b")!)
        let c = PublicPizzaDetails(variety: "Funghi", shop: "C", city: "Bonn", branch: "Süd 53115",
                                   size: try PizzaSize(shape: .round, widthCM: 28), priceCents: 650,
                                   source: URL(string: "https://example.org/c")!)
        let catalog = try feed([entry("b", b), entry("a", a), entry("c", c)])
        XCTAssertEqual(catalog.visible(at: start, matching: "", sort: .city).map(\.id), ["a", "c", "b"])
        XCTAssertEqual(catalog.visible(at: start, matching: "", sort: .variety).map(\.id), ["a", "c", "b"])
        XCTAssertEqual(catalog.visible(at: start, matching: "Berlin Funghi").map(\.id), ["a"])
        XCTAssertEqual(catalog.visible(at: start, matching: "Funghi", sort: .city).map(\.id), ["a", "c"])
        XCTAssertEqual(catalog.visible(at: start).map(\.id), ["b", "c", "a"])
    }

    func testPostalCodeExactAndProximity() throws {
        let index = PostalCodeIndex.bundled
        XCTAssertNotNil(index, "PLZ-Ressource muss im Modul-Bundle liegen")
        XCTAssertEqual(index?.entry(for: "10115")?.places.contains("Berlin"), true)
        // 10115 und 10117 liegen beide in Berlin-Mitte, wenige hundert Meter auseinander.
        let radius = index?.postalCodes(within: 5, of: "10115") ?? []
        XCTAssertTrue(radius.contains("10117"))
        XCTAssertFalse(radius.contains("80331"))
        let nearbyPlaces = index?.normalizedPlaces(within: 5, of: "10115") ?? []
        XCTAssertTrue(nearbyPlaces.contains("berlin"))
        XCTAssertEqual(PostalCodeIndex.normalizedPlace("München"), "munchen")
        _ = PostalCodeIndex.distanceKM(lat1: 52.532, lon1: 13.384, lat2: 52.517, lon2: 13.389)

        let berlin = PublicPizzaDetails(variety: "Funghi", shop: "A", city: "Berlin", branch: "Mitte 10115",
                                         size: try PizzaSize(shape: .round, widthCM: 28), priceCents: 700,
                                         source: URL(string: "https://example.org/a")!)
        let munich = PublicPizzaDetails(variety: "Funghi", shop: "B", city: "München", branch: "Altstadt 80331",
                                        size: try PizzaSize(shape: .round, widthCM: 28), priceCents: 900,
                                        source: URL(string: "https://example.org/b")!)
        let catalog = try feed([entry("berlin", berlin), entry("munich", munich)])
        XCTAssertEqual(catalog.visible(at: start, postalCode: "10115", sort: .city).map(\.id), ["berlin"])
        XCTAssertEqual(catalog.visible(at: start, postalCode: "10117", radiusKM: 10, index: index).map(\.id), ["berlin"])
        XCTAssertTrue(catalog.visible(at: start, postalCode: "99999", radiusKM: 10, index: index).isEmpty)
        XCTAssertEqual(catalog.visible(at: start, postalCode: "10117", radiusKM: 0, index: index).map(\.id), [])
    }
}
