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
        if n.contains("spiegelei") { return "friedEgg" }
        if n == "ei" || n == "eier" { return "egg" }
        if n.contains("basilikum") { return "basil" }
        if n.contains("tomatensauce") { return "tomatoSauce" }
        if n.contains("chilisauce") { return "chiliSauce" }
        if n.contains("joghurtsauce") { return "yogurtSauce" }
        if n.contains("pesto") { return "pesto" }
        if n.contains("bbq") || n.contains("barbecue") { return "bbq" }
        if n.contains("knoblauchsauce") || n.contains("knoblauch sauce") || n.contains("aioli") { return "garlic" }
        if n.contains("speck") || n.contains("bacon") { return "bacon" }
        if n.contains("sucuk") { return "sucuk" }
        if n.contains("rinderhack") || n.contains("rindfleisch") { return "beef" }
        if n.contains("doner") { return "doner" }
        if n.contains("parmaschinken") { return "parma" }
        if n.contains("lachs") { return "salmon" }
        if n.contains("sardell") { return "anchovy" }
        if n.contains("muschel") { return "mussel" }
        if n.contains("calamari") || n.contains("tintenfisch") { return "calamari" }
        if n.contains("cherrytomate") || n.contains("kirschtomate") { return "cherryTomato" }
        if n.contains("tomate") { return "tomato" }
        if n.contains("olive") { return "olive" }
        if n.contains("artischock") { return "artichoke" }
        if n.contains("rucola") { return "rocket" }
        if n.contains("jalapeno") { return "jalapeno" }
        if n.contains("peperoni") { return "chili" }
        if n.contains("zucchini") { return "zucchini" }
        if n.contains("aubergine") { return "aubergine" }
        if n.contains("knoblauch") { return "garlicClove" }
        if n.contains("feta") { return "feta" }
        if n.contains("parmesan") { return "parmesan" }
        if n.contains("cheddar") { return "cheddar" }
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
        .init(name: PizzaCatalog.chicken, ingredients: ["Hähnchenbrustfilet", "Brokkoli", "Sauce Hollandaise"]),
        .init(name: "Cipolla", ingredients: ["Zwiebeln"]),
        .init(name: "Tonno e Cipolla", ingredients: ["Thunfisch", "Zwiebeln"])
    ] + builderIdeas

    /// Symbolic ingredients for standard menu varieties that were not part of the original
    /// recipe suggestions. They keep the editor menu and searchable picker complete.
    private static let standardIngredients: [String: [String]] = [
        folded("Quattro Formaggi"): ["Mozzarella", "Gorgonzola", "Parmesan", "Feta"],
        folded("Quattro Stagioni"): ["Schinken", "Champignons", "Artischocken", "Oliven"],
        folded("Diavola"): ["Salami", "Peperoni"],
        folded("Sucuk"): ["Sucuk"],
        folded("Napoli"): ["Tomaten", "Sardellen", "Oliven", "Knoblauch"],
        folded("Frutti di Mare"): ["Krabben", "Muscheln", "Calamari", "Thunfisch"]
    ]

    /// Alphabetical template list for the editor menu and the searchable picker.
    /// Reuses `suggestions`, adds missing standard varieties, deduplicates by folded name
    /// and sorts with `localizedStandardCompare`.
    public static let sortedTemplateList: [PizzaNameSuggestion] = {
        var entries = suggestions
        for variety in PizzaCatalog.varieties where folded(variety) != "beleger" {
            guard !entries.contains(where: { folded($0.name) == folded(variety) }) else { continue }
            let ingredients = standardIngredients[folded(variety)] ?? []
            entries.append(PizzaNameSuggestion(name: variety, ingredients: ingredients, hasRecipe: !ingredients.isEmpty))
        }
        var seen = Set<String>()
        return entries.filter { seen.insert(folded($0.name)).inserted }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }()

    /// Human-readable ingredient line shared by the menu, inline suggestions and the picker.
    public static func summary(for suggestion: PizzaNameSuggestion) -> String {
        if suggestion.ingredients.isEmpty {
            return suggestion.hasRecipe ? "Margherita-Basis" : "Beläge selbst auswählen"
        }
        return suggestion.ingredients.joined(separator: ", ")
    }

    /// Case- and diacritic-insensitive search over template name and ingredients.
    public static func matchingTemplates(_ query: String, in templates: [PizzaNameSuggestion] = sortedTemplateList) -> [PizzaNameSuggestion] {
        let words = folded(query).split(separator: " ")
        guard !words.isEmpty else { return templates }
        return templates.filter { item in
            let description = folded(([item.name] + item.ingredients).joined(separator: " "))
            return words.allSatisfy { description.contains($0) }
        }
    }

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

public struct PizzaIngredientGroup: Identifiable, Encodable, Sendable {
    public let id: String
    public let title: String
    public let keys: [String]
    public let words: [String]
}
public extension PizzaIngredients {
    static var groups: [PizzaIngredientGroup] { [
        .init(id: "meat", title: "Fleisch", keys: ["chicken", "ham", "salami", "bacon", "sucuk", "beef", "doner", "parma"], words: ["speck", "bacon", "rind", "schwein", "pute", "doner", "hack"]),
        .init(id: "seafood", title: "Fisch & Meeresfrüchte", keys: ["tuna", "shrimp", "salmon", "anchovy", "mussel", "calamari"], words: ["lachs", "sardell", "muschel", "calamari", "meeresfruchte"]),
        .init(id: "plants", title: "Gemüse & Obst", keys: ["mushroom", "broccoli", "pineapple", "pepper", "onion", "spinach", "corn", "basil", "tomato", "cherryTomato", "olive", "artichoke", "rocket", "jalapeno", "chili", "zucchini", "aubergine", "garlicClove"], words: ["tomate", "olive", "knoblauch", "rucola", "artischock", "jalapeno", "aubergine", "zucchini", "peperoni"]),
        .init(id: "dairy", title: "Käse & weitere tierische Produkte", keys: ["cheese", "gorgonzola", "mozzarella", "egg", "friedEgg", "feta", "parmesan", "cheddar"], words: ["feta", "parmesan", "sahne", "butter", "cheddar", "ei", "eier"]),
        .init(id: "sauces", title: "Saucen", keys: ["hollandaise", "bbq", "garlic", "tomatoSauce", "chiliSauce", "yogurtSauce", "pesto"], words: ["sauce", "sosse", "soße", "dressing"]),
        .init(id: "other", title: "Weitere Zutaten", keys: [], words: [])
    ] }
    static func group(for name: String) -> String {
        let key = key(name), n = folded(name)
        // Sauces take precedence, e.g. Knoblauchsauce belongs with sauces, not vegetables.
        if let sauces = groups.first(where: { $0.id == "sauces" }), sauces.keys.contains(key) || sauces.words.contains(where: { n.contains($0) }) { return "sauces" }
        return groups.first { group in group.keys.contains(key) || group.words.contains { word in
            word == "ei" || word == "eier" ? n.split(separator: " ").contains(Substring(word)) : n.contains(word)
        } }?.id ?? "other"
    }
}
