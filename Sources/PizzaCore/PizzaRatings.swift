import Foundation

public struct PizzaRatingSummary: Equatable, Sendable {
    /// Arithmetic mean over all rated offers, or `nil` when there are no ratings.
    public let average: Double?
    public let count: Int

    public init(average: Double?, count: Int) {
        self.average = average
        self.count = count
    }
}

public enum PizzaRatings {
    /// Unweighted arithmetic mean over every rated offer, optionally limited to one shop.
    /// Unrated offers are ignored. Shop matching is case-insensitive.
    public static func summary(for offers: [PizzaOffer], shop: String? = nil) -> PizzaRatingSummary {
        let rated = offers.filter { offer in
            guard let rating = offer.rating, (1...5).contains(rating) else { return false }
            if let shop { return offer.shop.localizedCaseInsensitiveCompare(shop) == .orderedSame }
            return true
        }
        guard !rated.isEmpty else { return PizzaRatingSummary(average: nil, count: 0) }
        let total = rated.reduce(0) { $0 + ($1.rating ?? 0) }
        return PizzaRatingSummary(average: Double(total) / Double(rated.count), count: rated.count)
    }
}

extension PizzaFormat {
    /// German rating format with one decimal place, e.g. "4,3".
    public static func rating(_ value: Double) -> String {
        // Locale-independent rounding; Linux Foundation ignores fraction limits for .decimal styles.
        String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
    }
}
