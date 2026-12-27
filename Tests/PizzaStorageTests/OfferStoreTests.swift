import XCTest
import PizzaCore
@testable import PizzaStorage

final class OfferStoreTests: XCTestCase {
    private func offer(_ name: String = "A", rating: Int? = nil, id: UUID = UUID()) throws -> PizzaOffer {
        try PizzaOffer(id: id, variety: "Margherita", shop: name, size: PizzaSize(shape: .round, widthCM: 30), priceCents: 900, rating: rating)
    }
    @MainActor func testRemoveUndoAndRestartPersistence() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let file = OfferFile(url: dir.appendingPathComponent("offers.json"))
        let store = OfferStore(file: file)
        let a = try offer()
        XCTAssertTrue(store.save(a)); store.remove(a)
        XCTAssertTrue(store.offers.isEmpty); XCTAssertTrue(store.canUndo)
        store.undoRemoval()
        XCTAssertEqual(store.offers, [a]); XCTAssertFalse(store.canUndo)
        XCTAssertEqual(OfferStore(file: file).offers, [a])
    }
    @MainActor func testFailedSaveDoesNotChangeMemory() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = OfferFile(url: dir.appendingPathComponent("offers.json"))
        let store = OfferStore(file: file)
        let a = try offer(); XCTAssertTrue(store.save(a))
        // An external damaged write must never be replaced by a later UI action.
        try Data("broken".utf8).write(to: file.url)
        XCTAssertFalse(store.save(try offer("B")))
        XCTAssertEqual(store.offers, [a]); XCTAssertNotNil(store.errorMessage)
        XCTAssertEqual(try String(contentsOf: file.url), "broken")
    }
    @MainActor func testImportIsIdempotentAndUndoable() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = OfferStore(file: OfferFile(url: dir.appendingPathComponent("offers.json")))
        let a = try offer(), b = try offer("B")
        XCTAssertTrue(store.save(a))
        let backup = try PizzaBackup(offers: [a, b])
        XCTAssertTrue(store.importBackup(backup)); XCTAssertEqual(store.offers, [a, b])
        XCTAssertTrue(store.importBackup(backup)); XCTAssertEqual(store.offers, [a, b])
        store.undoRemoval(); XCTAssertEqual(store.offers, [a])
    }
    @MainActor func testUnreadableStoreBlocksEditsAndCanRestoreSnapshot() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let file = OfferFile(url: dir.appendingPathComponent("offers.json"))
        let a = try offer()
        try file.save([a]); try file.save([])
        try Data("broken".utf8).write(to: file.url)
        let store = OfferStore(file: file)
        XCTAssertTrue(store.loadFailed); XCTAssertFalse(store.save(a)); XCTAssertTrue(store.hasPrevious)
        XCTAssertTrue(store.restorePrevious()); XCTAssertFalse(store.loadFailed)
        XCTAssertEqual(store.offers, [a]); XCTAssertNil(store.errorMessage)
    }
    @MainActor func testSetRatingPersistsFiltersAndKeepsFavorite() async throws {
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
        XCTAssertEqual(PizzaComparison.ranked(store.offers, minimumRating: 5).count, 1)
        XCTAssertFalse(store.setRating(a, to: 0))
        XCTAssertFalse(store.setRating(a, to: 6))
        XCTAssertEqual(store.offers.first?.rating, 5)
        XCTAssertNotNil(store.errorMessage)
        XCTAssertEqual(store.errorMessage, PizzaError.invalidRating.errorDescription)
        XCTAssertTrue(store.setRating(a, to: nil))
        XCTAssertNil(store.offers.first?.rating)
        XCTAssertEqual(store.offers.first?.isFavorite, true)
        XCTAssertNil(OfferStore(file: file).offers.first?.rating)
    }
    @MainActor func testBackupPreservesRatingAcrossExportImportAndConflicts() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let file = OfferFile(url: dir.appendingPathComponent("offers.json"))
        let store = OfferStore(file: file)
        let rated = try offer("A", rating: 4)
        let backup = try PizzaBackup(offers: [rated])
        let decoded = try PizzaBackup.decode(backup.data())
        XCTAssertEqual(decoded.offers.first?.rating, 4)
        XCTAssertTrue(store.importBackup(decoded))
        XCTAssertEqual(store.offers.first?.rating, 4)
        XCTAssertEqual(OfferStore(file: file).offers.first?.rating, 4)

        // A changed rating on the same ID is a conflict, not an unchanged duplicate.
        let changed = try offer("A", rating: 5, id: rated.id)
        let plan = try PizzaImportPlan(existing: [rated], incoming: [changed])
        XCTAssertEqual(plan.conflicts, 1)
        XCTAssertTrue(plan.additions.isEmpty)
        XCTAssertEqual(try PizzaImportPlan(existing: [rated], incoming: [rated]).unchanged, 1)

        // Same content but a different rating is a new offer, not a silent duplicate.
        let fresh = try offer("A", rating: 2)
        let freshPlan = try PizzaImportPlan(existing: [rated], incoming: [fresh])
        XCTAssertEqual(freshPlan.additions.map(\.rating), [2])
        XCTAssertEqual(freshPlan.unchanged, 0)
    }

    @MainActor func testRecoveryFromExportWhenNoSnapshotExists() async throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = OfferFile(url: dir.appendingPathComponent("offers.json"))
        try Data("unreadable original".utf8).write(to: file.url)
        let store = OfferStore(file: file)
        XCTAssertTrue(store.loadFailed); XCTAssertFalse(store.hasPrevious)
        let backup = try PizzaBackup(offers: [offer()])
        XCTAssertEqual(try store.importPlan(backup).additions.count, 1)
        XCTAssertTrue(store.restoreBackup(backup)); XCTAssertFalse(store.loadFailed)
        XCTAssertEqual(store.offers, backup.offers)
        XCTAssertEqual(try file.load(), backup.offers)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil).filter { $0.lastPathComponent.hasPrefix("offers.recovery-") }.count, 1)
    }

}
