import Foundation
#if canImport(Combine)
import Combine
#else
/// Minimal Linux shims so the persistence layer and its tests can build with
/// SwiftPM on non-Apple hosts. Apple platforms continue to use Combine.
public protocol ObservableObject: AnyObject {}

@propertyWrapper
public struct Published<Value> {
    public var wrappedValue: Value
    public init(wrappedValue: Value) { self.wrappedValue = wrappedValue }
    public var projectedValue: Published<Value> { self }
}
#endif
import PizzaCore

@MainActor
public final class OfferStore: ObservableObject {
    @Published public private(set) var offers: [PizzaOffer] = []
    @Published public var errorMessage: String?
    @Published public private(set) var loadFailed = false
    @Published private var undoOffers: [PizzaOffer]?
    private let file: OfferFile

    public init(file: OfferFile? = nil) {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Pizza2", isDirectory: true)
        self.file = file ?? OfferFile(url: folder.appendingPathComponent("offers.json"))
        do { offers = try self.file.load() }
        catch {
            loadFailed = true
            errorMessage = "Deine Angebote konnten nicht geladen werden. Die gespeicherte Datei bleibt erhalten. Unter Daten & Hilfe kannst du den vorherigen Stand wiederherstellen. \(error.localizedDescription)"
        }
    }

    public var canUndo: Bool { undoOffers != nil }
    public var hasPrevious: Bool { FileManager.default.fileExists(atPath: file.previousURL.path) }

    @discardableResult
    private func persist(_ updated: [PizzaOffer], rememberUndo: Bool = false) -> Bool {
        guard !loadFailed else {
            errorMessage = "Die vorhandene Angebotsdatei ist nicht lesbar. Bitte stelle unter Daten & Hilfe einen gültigen Stand wieder her."
            return false
        }
        do {
            try file.save(updated)
            undoOffers = rememberUndo ? offers : nil
            offers = updated
            return true
        } catch {
            errorMessage = "Speichern fehlgeschlagen: \(error.localizedDescription)"
            return false
        }
    }

    @discardableResult
    public func save(_ offer: PizzaOffer) -> Bool {
        var updated = offers
        if let index = updated.firstIndex(where: { $0.id == offer.id }) { updated[index] = offer }
        else { updated.append(offer) }
        return persist(updated)
    }

    public func toggleFavorite(_ offer: PizzaOffer) {
        var updated = offer
        updated.isFavorite.toggle()
        _ = save(updated)
    }
    /// Stores a rating of 1...5 stars, or `nil` to clear it. Favorites are left untouched.
    @discardableResult
    public func setRating(_ offer: PizzaOffer, to stars: Int?) -> Bool {
        guard stars == nil || (1...5).contains(stars!) else {
            errorMessage = PizzaError.invalidRating.errorDescription
            return false
        }
        var updated = offer
        updated.rating = stars
        return save(updated)
    }
    public func remove(_ offer: PizzaOffer) { _ = persist(offers.filter { $0.id != offer.id }, rememberUndo: true) }
    public func removeExamples() { _ = persist(offers.filter { !$0.isExample }, rememberUndo: true) }
    public func undoRemoval() {
        guard let previous = undoOffers else { return }
        _ = persist(previous)
    }
    public func addExamples() {
        do { _ = persist(try PizzaExamples.replacingExamples(in: offers), rememberUndo: true) }
        catch { errorMessage = error.localizedDescription }
    }
    public func importPlan(_ backup: PizzaBackup) throws -> PizzaImportPlan {
        return try PizzaImportPlan(existing: loadFailed ? [] : offers, incoming: backup.offers)
    }
    @discardableResult
    public func importBackup(_ backup: PizzaBackup) -> Bool {
        do {
            // Recompute at confirmation time, because another window may have changed the library.
            let plan = try importPlan(backup)
            guard !plan.additions.isEmpty else { return true }
            return persist(offers + plan.additions, rememberUndo: true)
        } catch { errorMessage = error.localizedDescription; return false }
    }
    @discardableResult
    public func restoreBackup(_ backup: PizzaBackup) -> Bool {
        guard loadFailed else { return importBackup(backup) }
        do {
            try file.restore(backup.offers)
            offers = backup.offers; undoOffers = nil; loadFailed = false; errorMessage = nil
            return true
        } catch { errorMessage = "Wiederherstellen fehlgeschlagen: \(error.localizedDescription)"; return false }
    }
    @discardableResult
    public func restorePrevious() -> Bool {
        do {
            let restored = try file.restorePrevious()
            offers = restored; undoOffers = nil; loadFailed = false; errorMessage = nil
            return true
        } catch { errorMessage = "Wiederherstellen fehlgeschlagen: \(error.localizedDescription)"; return false }
    }
}
