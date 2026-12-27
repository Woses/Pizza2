import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct PublicPizzaEntry: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let pizza: PublicPizzaDetails
    public let addedAt: Date
    public let updatedAt: Date

    public init(id: String, pizza: PublicPizzaDetails, addedAt: Date, updatedAt: Date) {
        self.id = id
        self.pizza = pizza
        self.addedAt = addedAt
        self.updatedAt = updatedAt
    }
}

/// The exact public fields. Never serializes a private offer, recipe, backup or local ID.
public struct PublicPizzaDetails: Codable, Hashable, Sendable {
    public let variety: String
    public let shop: String
    public let city: String
    public let branch: String
    public let size: PizzaSize
    public let priceCents: Int
    public let source: URL
    public let expiresAt: Date?
    public let ingredients: [String]?

    public init(variety: String, shop: String, city: String, branch: String, size: PizzaSize,
                priceCents: Int, source: URL, expiresAt: Date? = nil, ingredients: [String]? = nil) {
        self.variety = variety.trimmingCharacters(in: .whitespacesAndNewlines)
        self.shop = shop.trimmingCharacters(in: .whitespacesAndNewlines)
        self.city = city.trimmingCharacters(in: .whitespacesAndNewlines)
        self.branch = branch.trimmingCharacters(in: .whitespacesAndNewlines)
        self.size = size
        self.priceCents = priceCents
        self.source = source
        self.expiresAt = expiresAt
        self.ingredients = ingredients
    }

    public var eurosPerDM2: Double { Double(priceCents) / 100 / size.areaDM2 }

    // Price and dates are deliberately not identity: correcting a price updates an existing entry.
    public var identity: [String] {
        let locale = Locale(identifier: "en_US_POSIX")
        let labels = [city, shop, branch, variety].map {
            $0.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: locale)
                .split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        }
        let sides = size.shape == .rectangle
            ? [size.widthCM, size.heightCM].sorted() : [size.widthCM]
        return labels + [size.shape.rawValue] + sides.map { String($0) }
            + [expiresAt == nil ? "regular" : "promotion"]
    }

    public func validate() throws {
        guard [variety, shop, city, branch].allSatisfy({
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.count <= 120
                 && $0.rangeOfCharacter(from: .controlCharacters) == nil
        }), (1...10_000_000).contains(priceCents),
              source.scheme?.lowercased() == "https", let host = source.host, host.contains("."),
              source.user == nil, source.password == nil, source.absoluteString.count <= 2048,
              ingredients.map({ list in
                  !list.isEmpty && list.count <= 32 && list.allSatisfy {
                      !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                      && $0.count <= 125 && $0.rangeOfCharacter(from: .controlCharacters) == nil
                  }
              }) ?? true else {
            throw PublicPizzaCatalogError.invalidDetails
        }
    }
}

public enum PublicPizzaCatalogError: LocalizedError {
    case invalidDetails, invalidFeed, downloadFailed

    public var errorDescription: String? {
        switch self {
        case .invalidDetails: return "Bitte prüfe Sorte, Geschäft, Stadt, Filiale, Preis und den öffentlichen HTTPS-Quelllink."
        case .invalidFeed: return "Der öffentliche Katalog hat ein ungültiges Format."
        case .downloadFailed: return "Der öffentliche Katalog konnte nicht geladen werden."
        }
    }
}

public struct PublicPizzaCatalog: Codable, Sendable {
    public static let publishedURL = URL(string: "https://woses.github.io/Pizza2/catalog/pizza-prices-v2.txt")!
    public static let githubURL = URL(string: "https://github.com/Woses/Pizza2/issues/new?template=pizza-price.yml")!
    public static let guideURL = URL(string: "https://github.com/Woses/Pizza2/blob/main/catalog/README.md")!
    public static let maxBytes = 2_000_000

    public let schemaVersion: Int
    public let entries: [PublicPizzaEntry]

    public static func decode(_ data: Data) throws -> Self {
        guard data.count <= maxBytes,
              let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let version = root["schemaVersion"] as? Int else { throw PublicPizzaCatalogError.invalidFeed }
        let feed = version == 2 ? try decodeCompact(root) : try decodeLegacy(root, data: data)
        var ids = Set<String>()
        var identities = Set<[String]>()
        for entry in feed.entries {
            try entry.pizza.validate()
            guard entry.id.range(of: #"^[a-z0-9][a-z0-9-]{0,95}$"#, options: .regularExpression) == (entry.id.startIndex..<entry.id.endIndex),
                  ids.insert(entry.id).inserted, identities.insert(entry.pizza.identity).inserted,
                  entry.addedAt <= entry.updatedAt,
                  entry.pizza.expiresAt.map({ $0 > entry.updatedAt }) ?? true else {
                throw PublicPizzaCatalogError.invalidFeed
            }
        }
        return feed
    }

    /// Schema v1: `{"schemaVersion":1,"entries":[{"id":…,"pizza":{…},"addedAt":…,"updatedAt":…}]}`.
    private static func decodeLegacy(_ root: [String: Any], data: Data) throws -> Self {
        guard Set(root.keys) == ["schemaVersion", "entries"],
              let rows = root["entries"] as? [[String: Any]] else { throw PublicPizzaCatalogError.invalidFeed }
        // Synthesize Codable only after rejecting unknown fields, including accidentally pasted private data.
        for row in rows {
            guard Set(row.keys) == ["id", "pizza", "addedAt", "updatedAt"],
                  let pizza = row["pizza"] as? [String: Any],
                  Set(pizza.keys).subtracting(["expiresAt", "ingredients"]) == ["variety", "shop", "city", "branch", "size", "priceCents", "source"],
                  let size = pizza["size"] as? [String: Any],
                  Set(size.keys) == ["shape", "widthCM", "heightCM"] else { throw PublicPizzaCatalogError.invalidFeed }
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let feed = try decoder.decode(Self.self, from: data)
        guard feed.schemaVersion == 1 else { throw PublicPizzaCatalogError.invalidFeed }
        return feed
    }

    /// Schema v2, compact catalog for the full city coverage: a string and date table plus positional rows.
    /// Row: [id, variety, shop, city, branch, shape(0 round/1 rectangle), widthCM, heightCM, priceCents,
    ///       source, addedAt, updatedAt, ingredients(string indices, [] = none), expiresAt(date index or null)]
    private static func decodeCompact(_ root: [String: Any]) throws -> Self {
        guard Set(root.keys) == ["schemaVersion", "strings", "dates", "entries"],
              let strings = root["strings"] as? [String],
              let dates = root["dates"] as? [String],
              let rows = root["entries"] as? [[Any]],
              strings.count <= 1_000_000, dates.count <= 1_000, rows.count <= 1_000_000 else {
            throw PublicPizzaCatalogError.invalidFeed
        }
        let formatter = ISO8601DateFormatter()
        let parsedDates = try dates.map { value -> Date in
            guard let date = formatter.date(from: value) else { throw PublicPizzaCatalogError.invalidFeed }
            return date
        }
        func string(_ value: Any) throws -> String {
            guard let index = value as? Int, index >= 0, index < strings.count else { throw PublicPizzaCatalogError.invalidFeed }
            return strings[index]
        }
        func date(_ value: Any) throws -> Date {
            guard let index = value as? Int, index >= 0, index < parsedDates.count else { throw PublicPizzaCatalogError.invalidFeed }
            return parsedDates[index]
        }
        var entries: [PublicPizzaEntry] = []
        entries.reserveCapacity(rows.count)
        for row in rows {
            guard row.count == 14,
                  let shapeValue = row[5] as? Int, shapeValue == 0 || shapeValue == 1,
                  let width = row[6] as? Double, let height = row[7] as? Double,
                  let price = row[8] as? Int,
                  let ingredientIndices = row[12] as? [Int] else { throw PublicPizzaCatalogError.invalidFeed }
            let size = try PizzaSize(shape: shapeValue == 1 ? .rectangle : .round, widthCM: width, heightCM: height)
            var ingredients: [String]? = ingredientIndices.isEmpty ? nil : []
            if !ingredientIndices.isEmpty {
                ingredients = try ingredientIndices.map { index in
                    guard index >= 0, index < strings.count else { throw PublicPizzaCatalogError.invalidFeed }
                    return strings[index]
                }
            }
            let sourceText = try string(row[9])
            guard let source = URL(string: sourceText) else { throw PublicPizzaCatalogError.invalidFeed }
            let expiryIndex = row[13]
            let expiry: Date? = expiryIndex is NSNull ? nil : try date(expiryIndex)
            let details = PublicPizzaDetails(variety: try string(row[1]), shop: try string(row[2]),
                                            city: try string(row[3]), branch: try string(row[4]),
                                            size: size, priceCents: price, source: source,
                                            expiresAt: expiry, ingredients: ingredients)
            entries.append(PublicPizzaEntry(id: try string(row[0]), pizza: details,
                                            addedAt: try date(row[10]), updatedAt: try date(row[11])))
        }
        return PublicPizzaCatalog(schemaVersion: 2, entries: entries)
    }

    /// Optional sort order for the public catalog. Free-text matching always still applies.
    public enum PublicPriceSort: String, CaseIterable, Sendable {
        case unitPrice, city, variety

        public var title: String {
            switch self {
            case .unitPrice: return "Preis pro dm²"
            case .city: return "Ort"
            case .variety: return "Pizza"
            }
        }
    }

    public func visible(at date: Date = .now, matching query: String = "",
                       sort: PublicPriceSort = .unitPrice) -> [PublicPizzaEntry] {
        let words = query.split(whereSeparator: { $0.isWhitespace })
        return entries.filter { entry in
            let pizza = entry.pizza
            guard pizza.expiresAt.map({ date < $0 }) ?? true else { return false }
            let text = [pizza.variety, pizza.shop, pizza.city, pizza.branch].joined(separator: " ")
            return words.allSatisfy { text.range(of: String($0), options: [.caseInsensitive, .diacriticInsensitive]) != nil }
        }.sorted(by: Self.order(sort))
    }

    /// Filters by a postal code: exact matches in the branch, plus entries within `radiusKM` of the
    /// given code using the bundled GeoNames index. Unknown codes simply yield no proximity match.
    public func visible(at date: Date = .now, matching query: String = "",
                       postalCode: String? = nil, radiusKM: Double = 0,
                       index: PostalCodeIndex? = nil,
                       sort: PublicPriceSort = .unitPrice) -> [PublicPizzaEntry] {
        let needle = postalCode?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let resolvedIndex = index ?? PostalCodeIndex.bundled
        var nearbyPlaces: Set<String> = []
        if needle.count == 5, radiusKM > 0, let resolvedIndex {
            nearbyPlaces = resolvedIndex.normalizedPlaces(within: radiusKM, of: needle)
        }
        let words = query.split(whereSeparator: { $0.isWhitespace })
        return entries.filter { entry in
            let pizza = entry.pizza
            guard pizza.expiresAt.map({ date < $0 }) ?? true else { return false }
            let text = [pizza.variety, pizza.shop, pizza.city, pizza.branch].joined(separator: " ")
            guard words.allSatisfy({ text.range(of: String($0), options: [.caseInsensitive, .diacriticInsensitive]) != nil }) else { return false }
            guard !needle.isEmpty else { return true }
            if Self.postalCodes(in: pizza.branch).contains(needle) { return true }
            guard needle.count == 5, radiusKM > 0, let resolvedIndex else { return false }
            for code in Self.postalCodes(in: pizza.branch) {
                guard let a = resolvedIndex.entry(for: needle), let b = resolvedIndex.entry(for: code) else { continue }
                if PostalCodeIndex.distanceKM(lat1: a.lat, lon1: a.lon, lat2: b.lat, lon2: b.lon) <= radiusKM { return true }
            }
            if nearbyPlaces.contains(PostalCodeIndex.normalizedPlace(pizza.city)) { return true }
            return false
        }.sorted(by: Self.order(sort))
    }

    private static let fiveDigitPattern = try? NSRegularExpression(pattern: #"(?<!\d)\d{5}(?!\d)"#)

    private static func postalCodes(in text: String) -> [String] {
        guard let regex = fiveDigitPattern else { return [] }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.matches(in: text, range: range).compactMap { Range($0.range, in: text).map { String(text[$0]) } }
    }

    private static func order(_ sort: PublicPriceSort) -> (PublicPizzaEntry, PublicPizzaEntry) -> Bool {
        let locale = Locale(identifier: "en_US_POSIX")
        func key(_ value: String) -> String {
            value.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: locale)
        }
        return { a, b in
            switch sort {
            case .city:
                let ac = key(a.pizza.city), bc = key(b.pizza.city)
                if ac != bc { return ac < bc }
                let av = key(a.pizza.variety), bv = key(b.pizza.variety)
                if av != bv { return av < bv }
            case .variety:
                let av = key(a.pizza.variety), bv = key(b.pizza.variety)
                if av != bv { return av < bv }
                let ac = key(a.pizza.city), bc = key(b.pizza.city)
                if ac != bc { return ac < bc }
            case .unitPrice:
                break
            }
            if a.pizza.eurosPerDM2 != b.pizza.eurosPerDM2 { return a.pizza.eurosPerDM2 < b.pizza.eurosPerDM2 }
            return a.id < b.id
        }
    }

    public static func proposalJSON(for pizza: PublicPizzaDetails, replacesID: String? = nil) throws -> String {
        try pizza.validate()
        struct Proposal: Encodable {
            let schemaVersion = 1
            let replacesID: String?
            let pizza: PublicPizzaDetails
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        return String(decoding: try encoder.encode(Proposal(replacesID: replacesID, pizza: pizza)), as: UTF8.self)
    }
}

public enum PublicPizzaDelivery {
    private static func cacheURL() throws -> URL {
        try FileManager.default.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("pizza2-public-prices-v1.txt")
    }

    public static func cached() -> PublicPizzaCatalog? {
        guard let url = try? cacheURL(), let data = try? Data(contentsOf: url) else { return nil }
        return try? PublicPizzaCatalog.decode(data)
    }

    public static func cachedDownloadDate() -> Date? {
        guard let url = try? cacheURL(),
              let attributes = try? FileManager.default.attributesOfItem(atPath: url.path) else { return nil }
        return attributes[.modificationDate] as? Date
    }

    public static func refresh() async throws -> PublicPizzaCatalog {
        var request = URLRequest(url: PublicPizzaCatalog.publishedURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue("text/plain", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw PublicPizzaCatalogError.downloadFailed
        }
        let feed = try PublicPizzaCatalog.decode(data)
        try Task.checkCancellation()
        if let url = try? cacheURL() { try? data.write(to: url, options: .atomic) }
        return feed
    }
}
