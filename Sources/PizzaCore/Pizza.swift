import Foundation

public enum PizzaError: LocalizedError {
    case invalidSize, invalidPrice, missingName, invalidRating

    public var errorDescription: String? {
        switch self {
        case .invalidSize: return "Bitte gib Maße zwischen 0,1 und 1.000 cm ein."
        case .invalidPrice: return "Bitte gib einen Preis zwischen 0,01 € und 100.000 € mit höchstens zwei Nachkommastellen ein."
        case .missingName: return "Bitte gib eine Pizzasorte und ein Geschäft an."
        case .invalidRating: return "Bitte vergib 1 bis 5 Sterne oder keine Bewertung."
        }
    }
}

public enum PizzaShape: String, Codable, CaseIterable, Identifiable, Sendable {
    case round, rectangle
    public var id: String { rawValue }
    public var title: String { self == .round ? "Rund" : "Blech" }
}

public struct PizzaSize: Codable, Hashable, Sendable {
    public let shape: PizzaShape
    /// Diameter for a round pizza, width for a rectangular pizza, in cm.
    public let widthCM: Double
    public let heightCM: Double

    public init(shape: PizzaShape, widthCM: Double, heightCM: Double = 0) throws {
        guard widthCM.isFinite, widthCM >= 0.1, widthCM <= 1_000,
              shape == .round || (heightCM.isFinite && heightCM >= 0.1 && heightCM <= 1_000)
        else { throw PizzaError.invalidSize }
        self.shape = shape
        self.widthCM = widthCM
        self.heightCM = shape == .round ? 0 : heightCM
    }

    public var areaDM2: Double {
        // 1 dm² = 100 cm²; input is always measured in centimetres.
        shape == .round ? .pi * pow(widthCM / 2, 2) / 100 : widthCM * heightCM / 100
    }

    public var label: String {
        shape == .round ? "Ø \(PizzaFormat.number(widthCM)) cm"
            : "\(PizzaFormat.number(widthCM)) × \(PizzaFormat.number(heightCM)) cm"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(shape: c.decode(PizzaShape.self, forKey: .shape),
                      widthCM: c.decode(Double.self, forKey: .widthCM),
                      heightCM: c.decode(Double.self, forKey: .heightCM))
    }
}

public struct PizzaOffer: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public let variety: String
    public let shop: String
    public let size: PizzaSize
    /// Integer cents preserve the entered monetary value without rounding errors.
    public let priceCents: Int
    public let isExample: Bool
    public let exampleSnapshot: String?
    public var isFavorite: Bool
    /// Integer stars from 1 to 5, or `nil` when the offer has not been rated.
    public var rating: Int?
    public let recipe: PizzaRecipe?

    public init(id: UUID = UUID(), variety: String, shop: String, size: PizzaSize,
                priceCents: Int, isExample: Bool = false, exampleSnapshot: String? = nil, isFavorite: Bool = false, rating: Int? = nil, recipe: PizzaRecipe? = nil) throws {
        let variety = variety.trimmingCharacters(in: .whitespacesAndNewlines)
        let shop = shop.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !variety.isEmpty, !shop.isEmpty else { throw PizzaError.missingName }
        guard priceCents > 0, priceCents <= 10_000_000 else { throw PizzaError.invalidPrice }
        guard recipe == nil || recipe?.priceCents == priceCents else { throw PizzaError.invalidPrice }
        if let rating { guard (1...5).contains(rating) else { throw PizzaError.invalidRating } }
        self.recipe = recipe
        self.id = id
        self.variety = variety
        self.shop = shop
        self.size = size
        self.priceCents = priceCents
        self.isFavorite = isFavorite
        self.rating = rating
        self.isExample = isExample
        self.exampleSnapshot = isExample ? exampleSnapshot : nil
    }

    public var priceEUR: Double { Double(priceCents) / 100 }
    public var eurosPerDM2: Double { priceEUR / size.areaDM2 }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(id: c.decode(UUID.self, forKey: .id),
                      variety: c.decode(String.self, forKey: .variety),
                      shop: c.decode(String.self, forKey: .shop),
                      size: c.decode(PizzaSize.self, forKey: .size),
                      priceCents: c.decode(Int.self, forKey: .priceCents),
                      isExample: c.decode(Bool.self, forKey: .isExample),
                      exampleSnapshot: c.decodeIfPresent(String.self, forKey: .exampleSnapshot),
                      isFavorite: c.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false,
                      rating: c.decodeIfPresent(Int.self, forKey: .rating),
                      recipe: c.decodeIfPresent(PizzaRecipe.self, forKey: .recipe))
    }
}

public enum OfferScope: String, CaseIterable, Identifiable {
    case all, own, examples
    public var id: String { rawValue }
    public var title: String { switch self { case .all: "Alle"; case .own: "Eigene"; case .examples: "Beispiele" } }
}

public enum OfferSort: String, CaseIterable, Identifiable {
    case unitPrice, totalPrice, area
    public var id: String { rawValue }
    public var title: String {
        switch self { case .unitPrice: "Flächenpreis"; case .totalPrice: "Gesamtpreis"; case .area: "Größte Fläche" }
    }
}

public enum PizzaComparison {
    public static func ranked(_ offers: [PizzaOffer], variety: String? = nil, shop: String? = nil, query: String = "", favoritesOnly: Bool = false,
                              scope: OfferScope = .all, maximumPriceCents: Int? = nil, sort: OfferSort = .unitPrice,
                              minimumRating: Int? = nil) -> [PizzaOffer] {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return offers.filter {
            (variety == nil || $0.variety.localizedCaseInsensitiveCompare(variety!) == .orderedSame)
                && (shop == nil || $0.shop.localizedCaseInsensitiveCompare(shop!) == .orderedSame)
                && (!favoritesOnly || $0.isFavorite)
                && (scope == .all || (scope == .examples ? $0.isExample : !$0.isExample))
                && (maximumPriceCents == nil || $0.priceCents <= maximumPriceCents!)
                && (minimumRating == nil || ($0.rating.map { $0 >= minimumRating! } ?? false))
                && (query.isEmpty || ($0.variety + " " + $0.shop + " " + ($0.recipe?.summary ?? "")).range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil)
        }.sorted {
            if sort == .totalPrice && $0.priceCents != $1.priceCents { return $0.priceCents < $1.priceCents }
            if sort == .area && $0.size.areaDM2 != $1.size.areaDM2 { return $0.size.areaDM2 > $1.size.areaDM2 }
            if $0.eurosPerDM2 != $1.eurosPerDM2 { return $0.eurosPerDM2 < $1.eurosPerDM2 }
            if $0.priceCents != $1.priceCents { return $0.priceCents < $1.priceCents }
            return $0.id.uuidString < $1.id.uuidString
        }
    }
}

public enum PizzaInput {
    /// Accept German decimal commas or decimal points, but no grouped or ambiguous prices.
    public static func cents(_ text: String) throws -> Int {
        let cents = try nonnegativeCents(text)
        guard cents > 0 else { throw PizzaError.invalidPrice }
        return cents
    }
    public static func nonnegativeCents(_ text: String) throws -> Int {
        let normalized = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard normalized.range(of: #"^[0-9]{1,6}(\.[0-9]{1,2})?$"#, options: .regularExpression) != nil
        else { throw PizzaError.invalidPrice }
        let parts = normalized.split(separator: ".")
        guard let euros = Int(parts[0]) else { throw PizzaError.invalidPrice }
        let fraction = parts.count == 2 ? String(parts[1]) : ""
        let cents = euros * 100 + (Int(fraction.padding(toLength: 2, withPad: "0", startingAt: 0)) ?? 0)
        guard cents <= 10_000_000 else { throw PizzaError.invalidPrice }
        return cents
    }

    public static func dimension(_ text: String) throws -> Double {
        let normalized = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard normalized.range(of: #"^[0-9]+(\.[0-9]+)?$"#, options: .regularExpression) != nil,
              let value = Double(normalized), value.isFinite, value >= 0.1, value <= 1_000
        else { throw PizzaError.invalidSize }
        return value
    }
}

public enum PizzaFormat {
    public static func number(_ value: Double, digits: Int = 1) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = digits
        return f.string(from: NSNumber(value: value)) ?? "?"
    }
    public static func money(_ value: Double) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.numberStyle = .currency
        f.currencyCode = "EUR"
        return f.string(from: NSNumber(value: value)) ?? "? €"
    }
    public static func unitPrice(_ value: Double) -> String { money(value) + "/dm²" }
}

public struct OfferFile {
    public let url: URL
    public init(url: URL) { self.url = url }
    public var previousURL: URL { url.deletingPathExtension().appendingPathExtension("previous.json") }
    public func load() throws -> [PizzaOffer] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let offers = try JSONDecoder().decode([PizzaOffer].self, from: PizzaCollection.read(url))
        try PizzaCollection.validate(offers)
        return offers
    }
    public func restorePrevious() throws -> [PizzaOffer] {
        guard FileManager.default.fileExists(atPath: previousURL.path) else { throw PizzaDataError.unknownFormat }
        let offers = try OfferFile(url: previousURL).load()
        try restore(offers)
        return offers
    }
    public func restore(_ offers: [PizzaOffer]) throws {
        try PizzaCollection.validate(offers)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(offers)
        guard data.count <= PizzaCollection.maximumBytes else { throw PizzaDataError.tooLarge }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if FileManager.default.fileExists(atPath: url.path) {
            let recovery = url.deletingLastPathComponent().appendingPathComponent("offers.recovery-" + UUID().uuidString + ".json")
            try FileManager.default.copyItem(at: url, to: recovery)
        }
        try data.write(to: url, options: .atomic)
    }
    public func save(_ offers: [PizzaOffer]) throws {
        try PizzaCollection.validate(offers)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(offers)
        guard data.count <= PizzaCollection.maximumBytes else { throw PizzaDataError.tooLarge }
        if FileManager.default.fileExists(atPath: url.path) {
            _ = try load() // Never overwrite unreadable existing data.
            let previous = try PizzaCollection.read(url)
            if previous == data { return }
            try previous.write(to: previousURL, options: .atomic)
        }
        try data.write(to: url, options: .atomic)
    }
}
