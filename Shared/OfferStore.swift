import Foundation
import Combine
import PizzaCore

@MainActor
final class OfferStore: ObservableObject {
    @Published private(set) var offers: [PizzaOffer] = []
    @Published var errorMessage: String?
    private let file: OfferFile
    private var loadFailed = false

    init() {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Pizza2", isDirectory: true)
        file = OfferFile(url: folder.appendingPathComponent("offers.json"))
        do { offers = try file.load() }
        catch {
            loadFailed = true
            errorMessage = "Deine Angebote konnten nicht geladen werden. Die gespeicherte Datei bleibt unverändert. \(error.localizedDescription)"
        }
    }

    @discardableResult
    private func persist(_ updated: [PizzaOffer]) -> Bool {
        guard !loadFailed else {
            errorMessage = "Die vorhandene Angebotsdatei konnte nicht gelesen werden. Bitte sichere und prüfe sie, bevor du neue Angebote speicherst."
            return false
        }
        do {
            try file.save(updated)
            offers = updated
            return true
        } catch {
            errorMessage = "Speichern fehlgeschlagen: \(error.localizedDescription)"
            return false
        }
    }

    func save(_ offer: PizzaOffer) -> Bool {
        var updated = offers
        if let index = updated.firstIndex(where: { $0.id == offer.id }) { updated[index] = offer }
        else { updated.append(offer) }
        return persist(updated)
    }

    func toggleFavorite(_ offer: PizzaOffer) {
        var updated = offer
        updated.isFavorite.toggle()
        _ = save(updated)
    }

    func remove(_ offer: PizzaOffer) { _ = persist(offers.filter { $0.id != offer.id }) }
    func removeExamples() { _ = persist(offers.filter { !$0.isExample }) }

    func addExamples() {
        do {
            _ = persist(try PizzaExamples.replacingExamples(in: offers))
        } catch { errorMessage = error.localizedDescription }
    }
}
