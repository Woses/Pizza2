import XCTest
import PizzaCore
@testable import PizzaStorage

final class OfferStoreTests: XCTestCase {
    private func offer(_ name: String = "A") throws -> PizzaOffer {
        try PizzaOffer(variety: "Margherita", shop: name, size: PizzaSize(shape: .round, widthCM: 30), priceCents: 900)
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
