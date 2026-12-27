import Foundation

/// One postal code centre from GeoNames DE with its federal states and place names.
public struct PostalCodeEntry: Codable, Hashable, Sendable {
    public let lat: Double
    public let lon: Double
    public let states: [String]
    public let places: [String]

    public init(lat: Double, lon: Double, states: [String], places: [String]) {
        self.lat = lat
        self.lon = lon
        self.states = states
        self.places = places
    }
}

/// Bundled postal-code index for optional proximity search in the public price catalog.
/// Source: GeoNames DE (`https://download.geonames.org/export/zip/`), CC BY 4.0.
/// Postal codes crossing a state border keep every state; places are never invented.
public struct PostalCodeIndex: Codable, Sendable {
    public let schemaVersion: Int
    public let source: String
    public let license: String?
    public let note: String?
    public let generatedAt: String?
    public let postalCodes: [String: PostalCodeEntry]

    public static let bundled: PostalCodeIndex? = {
        guard let url = Bundle.module.url(forResource: "postal-codes-de", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? decode(data)
    }()

    public static func decode(_ data: Data) throws -> PostalCodeIndex {
        try JSONDecoder().decode(PostalCodeIndex.self, from: data)
    }

    public func entry(for postalCode: String) -> PostalCodeEntry? {
        postalCodes[postalCode.trimmingCharacters(in: .whitespacesAndNewlines)]
    }

    /// Postal codes whose centre lies within `radiusKM` of the given postal code.
    public func postalCodes(within radiusKM: Double, of postalCode: String) -> Set<String> {
        guard radiusKM > 0, let origin = entry(for: postalCode) else { return [] }
        return Set(postalCodes.compactMap { code, entry in
            Self.distanceKM(lat1: origin.lat, lon1: origin.lon,
                            lat2: entry.lat, lon2: entry.lon) <= radiusKM ? code : nil
        })
    }

    /// Normalized place names of every postal code within `radiusKM`.
    public func normalizedPlaces(within radiusKM: Double, of postalCode: String) -> Set<String> {
        guard radiusKM > 0, let origin = entry(for: postalCode) else { return [] }
        var result = Set<String>()
        for entry in postalCodes.values {
            guard Self.distanceKM(lat1: origin.lat, lon1: origin.lon,
                                  lat2: entry.lat, lon2: entry.lon) <= radiusKM else { continue }
            for place in entry.places {
                result.insert(Self.normalizedPlace(place))
            }
        }
        return result
    }

    public static func normalizedPlace(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive],
                     locale: Locale(identifier: "en_US_POSIX"))
            .split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
    }

    /// Great-circle distance in kilometres.
    public static func distanceKM(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let earthRadiusKM = 6371.0
        let dLat = (lat2 - lat1) * .pi / 180
        let dLon = (lon2 - lon1) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat1 * .pi / 180) * cos(lat2 * .pi / 180) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * earthRadiusKM * asin(min(1, sqrt(a)))
    }
}
