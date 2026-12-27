import Foundation

public enum PizzaDataError: LocalizedError {
    case tooLarge, duplicateIDs, unknownFormat, invalidOrder
    public var errorDescription: String? {
        switch self {
        case .tooLarge: "Die Datei ist zu groß. Unterstützt werden bis zu 5 MB und 5.000 Angebote."
        case .duplicateIDs: "Die Datei enthält doppelte Angebotskennungen. Es wurde nichts übernommen."
        case .unknownFormat: "Das ist keine unterstützte Pizza²-Sicherung. Die vorhandenen Angebote bleiben erhalten."
        case .invalidOrder: "Bitte wähle 1 bis 100 Pizzen und Lieferkosten zwischen 0 und 1.000 €."
        }
    }
}

public enum PizzaCollection {
    public static let maximumBytes = 5_000_000
    public static func validate(_ offers: [PizzaOffer]) throws {
        guard offers.count <= 5_000 else { throw PizzaDataError.tooLarge }
        guard Set(offers.map(\.id)).count == offers.count else { throw PizzaDataError.duplicateIDs }
    }
    public static func read(_ url: URL) throws -> Data {
        // Bounded streaming also protects against missing or misleading file-size metadata.
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        let data = try handle.read(upToCount: maximumBytes + 1) ?? Data()
        guard data.count <= maximumBytes else { throw PizzaDataError.tooLarge }
        return data
    }
}

public struct PizzaBackup: Codable, Sendable {
    public let format: String
    public let version: Int
    public let createdAt: String
    public let offers: [PizzaOffer]

    public init(offers: [PizzaOffer]) throws {
        try PizzaCollection.validate(offers)
        format = "Pizza2"; version = 1
        createdAt = ISO8601DateFormatter().string(from: Date())
        self.offers = offers
    }
    public func data() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(self)
        guard data.count <= PizzaCollection.maximumBytes else { throw PizzaDataError.tooLarge }
        return data
    }
    public static func decode(_ data: Data) throws -> PizzaBackup {
        guard data.count <= PizzaCollection.maximumBytes else { throw PizzaDataError.tooLarge }
        do {
            let decoder = JSONDecoder()
            if data.first(where: { ![9, 10, 13, 32].contains($0) }) == 91 {
                // Original offers.json files from earlier releases remain importable.
                return try PizzaBackup(offers: decoder.decode([PizzaOffer].self, from: data))
            }
            let backup = try decoder.decode(PizzaBackup.self, from: data)
            guard backup.format == "Pizza2", backup.version == 1 else { throw PizzaDataError.unknownFormat }
            try PizzaCollection.validate(backup.offers)
            return backup
        } catch let error as PizzaDataError { throw error }
        catch { throw PizzaDataError.unknownFormat }
    }
}

public struct PizzaImportPlan {
    public let additions: [PizzaOffer]
    public let unchanged: Int
    public let conflicts: Int
    public init(existing: [PizzaOffer], incoming: [PizzaOffer]) throws {
        try PizzaCollection.validate(existing)
        try PizzaCollection.validate(incoming)
        struct Content: Hashable {
            let variety: String, shop: String
            let size: PizzaSize
            let priceCents: Int
            let isExample: Bool
            let rating: Int?
            let recipe: PizzaRecipe?
            init(_ offer: PizzaOffer) {
                variety = offer.variety; shop = offer.shop; size = offer.size
                priceCents = offer.priceCents; isExample = offer.isExample; rating = offer.rating; recipe = offer.recipe
            }
        }
        let byID = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })
        var contents = Set(existing.map(Content.init))
        var additions: [PizzaOffer] = []
        var unchanged = 0, conflicts = 0
        for offer in incoming {
            if let match = byID[offer.id] {
                if match == offer { unchanged += 1 } else { conflicts += 1 }
            } else if !contents.insert(Content(offer)).inserted { unchanged += 1 }
            else { additions.append(offer) }
        }
        try PizzaCollection.validate(existing + additions)
        self.additions = additions; self.unchanged = unchanged; self.conflicts = conflicts
    }
}

public struct PizzaOrder: Sendable {
    public let offer: PizzaOffer
    public let quantity: Int
    public let deliveryCents: Int
    public init(offer: PizzaOffer, quantity: Int = 1, deliveryCents: Int = 0) throws {
        guard (1...100).contains(quantity), (0...100_000).contains(deliveryCents) else { throw PizzaDataError.invalidOrder }
        self.offer = offer; self.quantity = quantity; self.deliveryCents = deliveryCents
    }
    public var totalCents: Int { offer.priceCents * quantity + deliveryCents }
    public var areaDM2: Double { offer.size.areaDM2 * Double(quantity) }
    public var eurosPerDM2: Double { Double(totalCents) / 100 / areaDM2 }
}
