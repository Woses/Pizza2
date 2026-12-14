import XCTest
@testable import PizzaCore

final class PizzaReleaseTests: XCTestCase {
    private func offer(_ shop: String = "A", price: Int = 900, diameter: Double = 30) throws -> PizzaOffer {
        try PizzaOffer(variety: "Salami", shop: shop, size: PizzaSize(shape: .round, widthCM: diameter), priceCents: price, isFavorite: true)
    }
    func testOrderIncludesDeliveryOnceForWholeOrder() throws {
        let pizza = try offer()
        let order = try PizzaOrder(offer: pizza, quantity: 3, deliveryCents: 250)
        XCTAssertEqual(order.totalCents, 2950)
        XCTAssertEqual(order.areaDM2, pizza.size.areaDM2 * 3, accuracy: 1e-10)
        XCTAssertEqual(order.eurosPerDM2, 29.5 / order.areaDM2, accuracy: 1e-10)
        XCTAssertEqual(pizza.priceCents, 900)
    }
    func testDeliveryCanChangeWhichOfferIsBest() throws {
        let cheap = try offer("A", price: 800)
        let other = try offer("B", price: 900)
        XCTAssertLessThan(cheap.eurosPerDM2, other.eurosPerDM2)
        XCTAssertGreaterThan(try PizzaOrder(offer: cheap, deliveryCents: 300).eurosPerDM2,
                             try PizzaOrder(offer: other).eurosPerDM2)
    }
    func testOrderRejectsInvalidQuantityAndFees() throws {
        for quantity in [0, -1, 101, Int.max] { XCTAssertThrowsError(try PizzaOrder(offer: offer(), quantity: quantity)) }
        for fee in [-1, 100_001, Int.max] { XCTAssertThrowsError(try PizzaOrder(offer: offer(), deliveryCents: fee)) }
        XCTAssertEqual(try PizzaInput.nonnegativeCents("0,00"), 0)
        XCTAssertThrowsError(try PizzaInput.cents("0,00"))
    }
    func testDifferentSortOrdersKeepCorrectMath() throws {
        let a = try offer("A", price: 800, diameter: 26)
        let b = try offer("B", price: 1000, diameter: 40)
        XCTAssertEqual(PizzaComparison.ranked([a, b]), [b, a])
        XCTAssertEqual(PizzaComparison.ranked([a, b], sort: .totalPrice), [a, b])
        XCTAssertEqual(PizzaComparison.ranked([a, b], sort: .area), [b, a])
    }
    func testBackupRoundTripAndLegacyImport() throws {
        let offers = try [offer(), offer("B")]
        let data = try PizzaBackup(offers: offers).data()
        XCTAssertEqual(try PizzaBackup.decode(data).offers, offers)
        XCTAssertEqual(try PizzaBackup.decode(JSONEncoder().encode(offers)).offers, offers)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object["version"] = 2
        XCTAssertThrowsError(try PizzaBackup.decode(JSONSerialization.data(withJSONObject: object)))
        object["version"] = 1; object["format"] = "OtherApp"
        XCTAssertThrowsError(try PizzaBackup.decode(JSONSerialization.data(withJSONObject: object)))
    }
    func testBackupRejectsCorruptOversizedAndDuplicateData() throws {
        XCTAssertThrowsError(try PizzaBackup.decode(Data("not json".utf8)))
        XCTAssertThrowsError(try PizzaBackup.decode(Data(repeating: 32, count: PizzaCollection.maximumBytes + 1)))
        let a = try offer()
        XCTAssertThrowsError(try PizzaBackup(offers: [a, a]))
        XCTAssertThrowsError(try PizzaBackup.decode(JSONEncoder().encode([a, a])))
    }
    func testMergeSkipsDuplicatesAndProtectsConflictingExistingOffers() throws {
        let a = try offer()
        var changed = a; changed.isFavorite = false
        let duplicate = try offer()
        let new = try offer("B")
        let plan = try PizzaImportPlan(existing: [a], incoming: [changed, duplicate, new])
        XCTAssertEqual(plan.additions, [new])
        XCTAssertEqual(plan.unchanged, 1)
        XCTAssertEqual(plan.conflicts, 1)
    }
    func testSnapshotAndRecoveryPreserveDamagedOriginal() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let file = OfferFile(url: dir.appendingPathComponent("offers.json"))
        let a = try offer(), b = try offer("B")
        try file.save([a]); try file.save([a, b])
        XCTAssertEqual(try OfferFile(url: file.previousURL).load(), [a])
        let damaged = Data("damaged original".utf8)
        try damaged.write(to: file.url)
        XCTAssertThrowsError(try file.save([b]))
        XCTAssertEqual(try Data(contentsOf: file.url), damaged)
        XCTAssertEqual(try file.restorePrevious(), [a])
        XCTAssertEqual(try file.load(), [a])
        let recovery = try XCTUnwrap(FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil).first { $0.lastPathComponent.hasPrefix("offers.recovery-") })
        XCTAssertEqual(try Data(contentsOf: recovery), damaged)
    }
}
