import Foundation

public struct PizzaTopping: Codable, Hashable, Sendable, Identifiable {
    public var id: String { name }
    public let name: String
    public let priceCents: Int
    public init(name: String, priceCents: Int) throws {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, (0...10_000_000).contains(priceCents) else { throw PizzaError.invalidPrice }
        self.name = name; self.priceCents = priceCents
    }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(name: c.decode(String.self, forKey: .name), priceCents: c.decode(Int.self, forKey: .priceCents))
    }
}

public struct PizzaRecipe: Codable, Hashable, Sendable {
    public let basePriceCents: Int
    public let toppings: [PizzaTopping]
    public var priceCents: Int { basePriceCents + toppings.reduce(0) { $0 + $1.priceCents } }
    public var summary: String { toppings.isEmpty ? "Margherita-Basis, ohne weitere Beläge" : "Margherita + " + toppings.map(\.name).joined(separator: ", ") }
    public init(basePriceCents: Int, toppings: [PizzaTopping]) throws {
        guard (1...10_000_000).contains(basePriceCents), toppings.count <= 50,
              Set(toppings.map { $0.name.lowercased() }).count == toppings.count else { throw PizzaError.invalidPrice }
        let sum = basePriceCents + toppings.reduce(0) { $0 + $1.priceCents }
        guard sum <= 10_000_000 else { throw PizzaError.invalidPrice }
        self.basePriceCents = basePriceCents; self.toppings = toppings
    }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(basePriceCents: c.decode(Int.self, forKey: .basePriceCents), toppings: c.decode([PizzaTopping].self, forKey: .toppings))
    }
}

public struct PizzaBuilderPreset: Identifiable, Encodable, Sendable {
    public let id: String
    public let shop: String
    public let size: PizzaSize
    public let basePriceCents: Int
    public let toppings: [PizzaTopping]
    public let note: String
}
public enum PizzaBuilderCatalog {
    public static let snapshotDate = "15.12.2026"
    public static let suggestedToppings = ["Salami", "Schinken", "Hähnchenbrustfilet", "Speck", "Sucuk", "Rinderhack", "Dönerfleisch", "Parmaschinken", "Thunfisch", "Lachs", "Krabben", "Sardellen", "Muscheln", "Calamari", "Ananas", "Champignons", "Brokkoli", "Paprika", "Zwiebeln", "Mais", "Spinat", "Tomaten", "Cherrytomaten", "Oliven", "Artischocken", "Rucola", "Jalapeños", "Peperoni", "Zucchini", "Aubergine", "Knoblauch", "Basilikum", "Extra Käse", "Mozzarella", "Gorgonzola", "Feta", "Parmesan", "Cheddar", "Ei", "Spiegelei", "Sauce Hollandaise", "BBQ-Sauce", "Knoblauchsauce", "Tomatensauce", "Chilisauce", "Pesto", "Joghurtsauce"]
    public static func presets() throws -> [PizzaBuilderPreset] {
        let regular = ["Brokkoli", "Champignons", "Paprika", "Zwiebeln", "Spinat", "Mais", "Putensalami", "Putenschinken", "Thunfisch"]
        let premium = ["Extra Käse", "Hähnchenbrustfilet", "Krabben"]
        var result: [PizzaBuilderPreset] = []
        for (diameter, base, extra, special) in [(24,450,75,150),(28,690,100,200),(40,1390,200,400)] {
            let toppings = try regular.map { try PizzaTopping(name: $0, priceCents: extra) }
                + premium.map { try PizzaTopping(name: $0, priceCents: special) }
            result.append(PizzaBuilderPreset(id: "g-\(diameter)", shop: "Beispiel Pizzeria G",
                size: try PizzaSize(shape: .round, widthCM: Double(diameter)), basePriceCents: base, toppings: toppings,
                note: "Margherita mit Tomatensauce und Käse. Aufpreise hängen von Größe und Zutat ab. Für Hollandaise nennt diese Quelle keinen separaten Zuschlag, bitte einen eigenen Preis ergänzen."))
        }
        let regularH = ["Rindersalami", "Truthahnschinken", "Champignons", "Brokkoli", "Paprika", "Zwiebeln", "Mais", "Spinat", "Sauce Hollandaise"]
        let toppingsH = try regularH.map { try PizzaTopping(name: $0, priceCents: 150) }
            + [try PizzaTopping(name: "Hähnchenbrust", priceCents: 200), try PizzaTopping(name: "Gorgonzola", priceCents: 200)]
        result.append(PizzaBuilderPreset(id: "h-32", shop: "Beispiel Pizzeria H", size: try PizzaSize(shape: .round, widthCM: 32),
            basePriceCents: 850, toppings: toppingsH,
            note: "Basis ist die Margherita Deluxe mit Mozzarella laut Karte. Allgemeine Zusatzbeläge kosten 1,50 €, Hähnchen und Gorgonzola 2,00 €. Eine berechnete Kombination ist kein unveränderter Menüartikel."))
        return result
    }
}
