import Foundation

public struct PizzaNameSuggestion: Identifiable, Encodable, Sendable {
    public var id: String { name }
    public let name: String
    public let ingredients: [String]
    public let hasRecipe: Bool
    public init(name: String, ingredients: [String], hasRecipe: Bool = true) { self.name = name; self.ingredients = ingredients; self.hasRecipe = hasRecipe }
}

public enum PizzaIngredients {
    public static func folded(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber }).joined(separator: " ")
            .replacingOccurrences(of: "hollandiase", with: "hollandaise")
            .replacingOccurrences(of: "brookoli", with: "brokkoli")
    }
    public static func key(_ name: String) -> String {
        let n = folded(name)
        if n.contains("bbq") || n.contains("barbecue") { return "bbq" }
        if n.contains("knoblauchsauce") || n.contains("knoblauch sauce") || n.contains("aioli") { return "garlic" }
        if n.contains("gorgonzola") { return "gorgonzola" }
        if n.contains("mozzarella") { return "mozzarella" }
        if n.contains("hahnchen") || n.contains("chicken") { return "chicken" }
        if n.contains("schinken") || n == "prosciutto" { return "ham" }
        if n.contains("salami") || n == "sucuk" { return "salami" }
        if n.contains("champignon") || n.contains("pilz") || n == "funghi" { return "mushroom" }
        if n.contains("brokkoli") { return "broccoli" }
        if n.contains("ananas") { return "pineapple" }
        if n.contains("hollandaise") { return "hollandaise" }
        if n.contains("paprika") { return "pepper" }
        if n.contains("zwiebel") { return "onion" }
        if n.contains("spinat") || n == "spinaci" { return "spinach" }
        if n.contains("thunfisch") || n == "tonno" { return "tuna" }
        if n.contains("krabbe") || n.contains("scampi") || n.contains("garnele") { return "shrimp" }
        if n.contains("kase") || n.contains("mozzarella") || n.contains("gorgonzola") { return "cheese" }
        if n.contains("mais") { return "corn" }
        return n
    }
    /// Symbolic recipes for suggestions, not a claim about a restaurant's exact recipe.
    public static let suggestions: [PizzaNameSuggestion] = [
        .init(name: "Margherita", ingredients: []),
        .init(name: "Salami", ingredients: ["Salami"]),
        .init(name: "Prosciutto", ingredients: ["Schinken"]),
        .init(name: "Funghi", ingredients: ["Champignons"]),
        .init(name: "Tonno", ingredients: ["Thunfisch", "Zwiebeln"]),
        .init(name: "Hawaii", ingredients: ["Ananas", "Schinken"]),
        .init(name: "Vegetariana", ingredients: ["Brokkoli", "Champignons", "Paprika"]),
        .init(name: "Spinaci", ingredients: ["Spinat"]),
        .init(name: PizzaCatalog.chicken, ingredients: ["Hähnchenbrustfilet", "Brokkoli", "Sauce Hollandaise"])
    ]
    public static func suggestions(offers: [PizzaOffer]) -> [PizzaNameSuggestion] {
        var result = suggestions
        // The latest own recipe takes precedence, prices are never copied between businesses.
        for offer in offers where offer.recipe != nil && folded(offer.variety) != "beleger" {
            let item = PizzaNameSuggestion(name: offer.variety, ingredients: offer.recipe!.toppings.map(\.name))
            result.removeAll { folded($0.name) == folded(item.name) }; result.append(item)
        }
        for offer in offers where folded(offer.variety) != "beleger" && !result.contains(where: { folded($0.name) == folded(offer.variety) }) {
            result.append(.init(name: offer.variety, ingredients: [], hasRecipe: false))
        }
        return result
    }
    public static func match(_ name: String, in suggestions: [PizzaNameSuggestion]) -> PizzaNameSuggestion? {
        suggestions.first { folded($0.name) == folded(name) }
    }
}
