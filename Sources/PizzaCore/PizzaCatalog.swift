import Foundation

public enum PizzaCatalog {
    /// Common menu sizes, not a claim that restaurants follow a single size standard.
    public static let diameters = [24, 26, 28, 29, 30, 32, 34, 36, 40, 45, 48]
    public static let chicken = "Hähnchen Brokkoli Hollandaise"
    public static let varieties = [
        "Margherita", "Salami", "Prosciutto", "Funghi", "Tonno", "Hawaii",
        "Vegetariana", "Quattro Formaggi", "Quattro Stagioni", "Diavola",
        "Sucuk", "Spinaci", "Napoli", "Frutti di Mare", chicken, "Cipolla", "Tonno e Cipolla", "Beleger"
    ]

    public struct ArtworkBounds: Sendable, Equatable {
        public let sourceSize: Double
        public let minX: Double
        public let minY: Double
        public let width: Double
        public let height: Double

        public static let full = ArtworkBounds(sourceSize: 1, minX: 0, minY: 0, width: 1, height: 1)
    }

    private static let nativeArtworkSize = 1254.0
    private static let artworkBoundsByAsset: [String: ArtworkBounds] = [
        "PizzaSalami": .init(sourceSize: nativeArtworkSize, minX: 83, minY: 78, width: 1082, height: 1087),
        "PizzaSucuk": .init(sourceSize: nativeArtworkSize, minX: 83, minY: 84, width: 1085, height: 1090),
        "PizzaFunghi": .init(sourceSize: nativeArtworkSize, minX: 84, minY: 86, width: 1079, height: 1087),
        "PizzaDiavola": .init(sourceSize: nativeArtworkSize, minX: 92, minY: 92, width: 1058, height: 1066),
        "PizzaVegetariana": .init(sourceSize: nativeArtworkSize, minX: 102, minY: 95, width: 1041, height: 1060),
        "PizzaQuattroStagioni": .init(sourceSize: nativeArtworkSize, minX: 104, minY: 96, width: 1044, height: 1062),
        "PizzaNapoli": .init(sourceSize: nativeArtworkSize, minX: 104, minY: 100, width: 1042, height: 1054),
        "PizzaFruttiDiMare": .init(sourceSize: nativeArtworkSize, minX: 106, minY: 100, width: 1038, height: 1053),
        "PizzaChicken": .init(sourceSize: nativeArtworkSize, minX: 108, minY: 107, width: 1034, height: 1045),
        "PizzaMargherita": .init(sourceSize: nativeArtworkSize, minX: 109, minY: 106, width: 1020, height: 1035),
        "PizzaSpinaci": .init(sourceSize: nativeArtworkSize, minX: 111, minY: 112, width: 1022, height: 1036),
        "PizzaHawaii": .init(sourceSize: nativeArtworkSize, minX: 116, minY: 121, width: 1012, height: 1011),
        "PizzaQuattroFormaggi": .init(sourceSize: nativeArtworkSize, minX: 118, minY: 119, width: 1009, height: 1019),
        "PizzaTonno": .init(sourceSize: nativeArtworkSize, minX: 121, minY: 123, width: 1004, height: 1015),
        "PizzaProsciutto": .init(sourceSize: nativeArtworkSize, minX: 124, minY: 114, width: 996, height: 1014),
        "PizzaCipolla": .init(sourceSize: nativeArtworkSize, minX: 112, minY: 115, width: 1020, height: 1020),
        "PizzaTonnoECipolla": .init(sourceSize: nativeArtworkSize, minX: 112, minY: 115, width: 1020, height: 1020)
    ]

    public static func artwork(for variety: String) -> String {
        let assets = ["Margherita", "Salami", "Prosciutto", "Funghi", "Tonno", "Hawaii",
                      "Vegetariana", "QuattroFormaggi", "QuattroStagioni", "Diavola", "Sucuk",
                      "Spinaci", "Napoli", "FruttiDiMare", "Chicken", "Cipolla", "TonnoECipolla", "Margherita"]
        guard let index = varieties.firstIndex(where: { $0.localizedCaseInsensitiveCompare(variety) == .orderedSame }) else { return "PizzaLogo" }
        return "Pizza" + assets[index]
    }

    public static func artworkBounds(for variety: String) -> ArtworkBounds {
        artworkBoundsByAsset[artwork(for: variety)] ?? .full
    }
}

public enum PizzaExamples {
    public static let snapshotDate = "14.12.2026"

    public static var latestSnapshotDate: String {
        researchedMenuRows.isEmpty ? snapshotDate : researchedSnapshotDate
    }

    /// Curated public menu facts. Original business names and contacts never enter the app.
    /// See EXAMPLE_SOURCES.md for source links, retrieval date and limitations.
    public static func makeOffers() throws -> [PizzaOffer] {
        typealias Size = (width: Double, height: Double)
        typealias Row = (variety: String, prices: [Int], ratings: [Int?])
        let menus: [(shop: String, sizes: [Size], rows: [Row])] = [
            ("Beispiel Pizzeria A", [(24, 0), (28, 0), (33, 46), (40, 60)], [
                ("Margherita", [690, 890, 1690, 2390], [5, 5, 5, nil]),
                ("Salami", [750, 950, 1890, 2590], [4, 5, 4, 4]),
                ("Hawaii", [790, 990, 2090, 2790], [5, 4, nil, 4])
            ]),
            ("Beispiel Pizzeria B", [(28, 0), (32, 0), (45, 0)], [
                ("Margherita", [800, 950, 1950], [4, 5, 4]),
                ("Salami", [900, 1140, 2200], [4, 4, 5]),
                ("Funghi", [900, 1140, 2200], [5, 4, 4]),
                ("Hawaii", [920, 1180, 2250], [4, 4, 5])
            ]),
            ("Beispiel Pizzeria C", [(34, 0), (48, 0)], [
                ("Margherita", [1190, 2090], [5, 4]),
                ("Salami", [1490, 2610], [4, 4]),
                ("Funghi", [1430, 2510], [3, nil])
            ]),
            ("Beispiel Pizzeria D", [(29, 0), (36, 0), (40, 60)], [
                ("Margherita", [750, 1200, 2400], [5, 5, 5]),
                ("Salami", [900, 1300, 2900], [5, 5, 4]),
                ("Funghi", [900, 1300, 2900], [4, 4, 5]),
                ("Tonno", [900, 1300, 2900], [5, nil, nil])
            ]),
            ("Beispiel Pizzeria E", [(26, 0), (32, 0)], [
                ("Margherita", [950, 1000], [5, 4]),
                ("Salami", [1100, 1200], [4, 3]),
                ("Funghi", [1100, 1200], [3, 2])
            ]),
            ("Beispiel Pizzeria F", [(28, 0), (32, 0), (40, 0)], [
                (PizzaCatalog.chicken, [690, 950, 1350], [5, 5, 5])
            ])
        ]
        var offers: [PizzaOffer] = []
        for menu in menus {
            for row in menu.rows {
                guard row.prices.count == menu.sizes.count, row.ratings.count == menu.sizes.count else { throw PizzaError.invalidPrice }
                for ((dimensions, price), rating) in zip(zip(menu.sizes, row.prices), row.ratings) {
                    let size = try PizzaSize(shape: dimensions.height == 0 ? .round : .rectangle,
                                             widthCM: dimensions.width, heightCM: dimensions.height)
                    var offer = try PizzaOffer(variety: row.variety, shop: menu.shop, size: size,
                                               priceCents: price, isExample: true, exampleSnapshot: snapshotDate, isFavorite: row.variety == PizzaCatalog.chicken)
                    offer.rating = rating
                    offers.append(offer)
                }
            }
        }
        for row in researchedMenuRows {
            let size = try PizzaSize(shape: row.height == 0 ? .round : .rectangle, widthCM: row.width, heightCM: row.height)
            offers.append(try PizzaOffer(variety: row.variety, shop: row.shop, size: size,
                                         priceCents: row.priceCents, isExample: true, exampleSnapshot: researchedSnapshotDate))
        }
        return offers
    }

    public static func replacingExamples(in offers: [PizzaOffer]) throws -> [PizzaOffer] {
        let existing = offers.filter(\.isExample)
        let fresh = try makeOffers().map { offer in
            var offer = offer
            if let previous = existing.first(where: { $0.shop == offer.shop && $0.variety == offer.variety && $0.size == offer.size }) {
                offer.isFavorite = previous.isFavorite
                offer.rating = previous.rating
            }
            return offer
        }
        return offers.filter { !$0.isExample } + fresh
    }
}
