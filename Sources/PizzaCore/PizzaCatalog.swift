import Foundation

public enum PizzaCatalog {
    /// Common menu sizes, not a claim that restaurants follow a single size standard.
    public static let diameters = [24, 26, 28, 29, 30, 32, 34, 36, 40, 45, 48]
    public static let chicken = "Hähnchen Brokkoli Hollandaise"
    public static let varieties = [
        "Margherita", "Salami", "Prosciutto", "Funghi", "Tonno", "Hawaii",
        "Vegetariana", "Quattro Formaggi", "Quattro Stagioni", "Diavola",
        "Sucuk", "Spinaci", "Napoli", "Frutti di Mare", chicken, "Beleger"
    ]
    public static func artwork(for variety: String) -> String {
        let assets = ["Margherita", "Salami", "Prosciutto", "Funghi", "Tonno", "Hawaii",
                      "Vegetariana", "QuattroFormaggi", "QuattroStagioni", "Diavola", "Sucuk",
                      "Spinaci", "Napoli", "FruttiDiMare", "Chicken", "Margherita"]
        guard let index = varieties.firstIndex(where: { $0.localizedCaseInsensitiveCompare(variety) == .orderedSame }) else { return "PizzaLogo" }
        return "Pizza" + assets[index]
    }
}

public enum PizzaExamples {
    public static let snapshotDate = "14.12.2026"

    /// Curated public menu facts. Original business names and contacts never enter the app.
    /// See EXAMPLE_SOURCES.md for source links, retrieval date and limitations.
    public static func makeOffers() throws -> [PizzaOffer] {
        typealias Size = (width: Double, height: Double)
        typealias Row = (variety: String, prices: [Int])
        let menus: [(shop: String, sizes: [Size], rows: [Row])] = [
            ("Beispiel Pizzeria A", [(24, 0), (28, 0), (33, 46), (40, 60)], [
                ("Margherita", [690, 890, 1690, 2390]),
                ("Salami", [750, 950, 1890, 2590]),
                ("Hawaii", [790, 990, 2090, 2790])
            ]),
            ("Beispiel Pizzeria B", [(28, 0), (32, 0), (45, 0)], [
                ("Margherita", [800, 950, 1950]),
                ("Salami", [900, 1140, 2200]),
                ("Funghi", [900, 1140, 2200]),
                ("Hawaii", [920, 1180, 2250])
            ]),
            ("Beispiel Pizzeria C", [(34, 0), (48, 0)], [
                ("Margherita", [1190, 2090]),
                ("Salami", [1490, 2610]),
                ("Funghi", [1430, 2510])
            ]),
            ("Beispiel Pizzeria D", [(29, 0), (36, 0), (40, 60)], [
                ("Margherita", [750, 1200, 2400]),
                ("Salami", [900, 1300, 2900]),
                ("Funghi", [900, 1300, 2900]),
                ("Tonno", [900, 1300, 2900])
            ]),
            ("Beispiel Pizzeria E", [(26, 0), (32, 0)], [
                ("Margherita", [950, 1000]),
                ("Salami", [1100, 1200]),
                ("Funghi", [1100, 1200])
            ]),
            ("Beispiel Pizzeria F", [(28, 0), (32, 0), (40, 0)], [
                (PizzaCatalog.chicken, [690, 950, 1350])
            ])
        ]
        var offers: [PizzaOffer] = []
        for menu in menus {
            for row in menu.rows {
                guard row.prices.count == menu.sizes.count else { throw PizzaError.invalidPrice }
                for (dimensions, price) in zip(menu.sizes, row.prices) {
                    let size = try PizzaSize(shape: dimensions.height == 0 ? .round : .rectangle,
                                             widthCM: dimensions.width, heightCM: dimensions.height)
                    offers.append(try PizzaOffer(variety: row.variety, shop: menu.shop, size: size,
                                                 priceCents: price, isExample: true, exampleSnapshot: snapshotDate, isFavorite: row.variety == PizzaCatalog.chicken))
                }
            }
        }
        return offers
    }

    public static func replacingExamples(in offers: [PizzaOffer]) throws -> [PizzaOffer] {
        let existing = offers.filter(\.isExample)
        let fresh = try makeOffers().map { offer in
            var offer = offer
            if let previous = existing.first(where: { $0.shop == offer.shop && $0.variety == offer.variety && $0.size == offer.size }) {
                offer.isFavorite = previous.isFavorite
            }
            return offer
        }
        return offers.filter { !$0.isExample } + fresh
    }
}
