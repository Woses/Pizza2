import XCTest
@testable import PizzaCore

final class PizzaBuilderIdeasTests: XCTestCase {
    func testEditorialIdeasAreUniqueAndUseKnownToppings() {
        let ideas = PizzaIngredients.builderIdeas
        let names = ideas.map { PizzaIngredients.folded($0.name) }
        let toppings = Set(PizzaBuilderCatalog.suggestedToppings)
        XCTAssertEqual(ideas.count, 60)
        XCTAssertEqual(Set(names).count, ideas.count)
        XCTAssertEqual(Set(ideas.map { $0.ingredients.map(PizzaIngredients.key).sorted() }).count, ideas.count)
        XCTAssertTrue(ideas.allSatisfy {
            $0.hasRecipe && (2...5).contains($0.ingredients.count) && Set($0.ingredients).isSubset(of: toppings)
            && Set($0.ingredients.map(PizzaIngredients.key)).count == $0.ingredients.count
        })
        let all = PizzaIngredients.suggestions.map { PizzaIngredients.folded($0.name) }
        XCTAssertEqual(Set(all).count, all.count)
        XCTAssertTrue((50...80).contains(all.count))
    }

    func testSortedTemplateListIsAlphabeticalDeduplicatedAndComplete() {
        let templates = PizzaIngredients.sortedTemplateList
        let names = templates.map { PizzaIngredients.folded($0.name) }
        XCTAssertEqual(Set(names).count, names.count)
        XCTAssertGreaterThanOrEqual(templates.count, 60)
        XCTAssertEqual(templates.map(\.name), templates.map(\.name).sorted { $0.localizedStandardCompare($1) == .orderedAscending })
        for variety in PizzaCatalog.varieties where PizzaIngredients.folded(variety) != "beleger" {
            XCTAssertTrue(names.contains(PizzaIngredients.folded(variety)), variety)
        }
        for idea in PizzaIngredients.builderIdeas {
            XCTAssertTrue(names.contains(PizzaIngredients.folded(idea.name)), idea.name)
        }
        XCTAssertEqual(PizzaIngredients.summary(for: PizzaIngredients.match("Margherita", in: templates)!), "Margherita-Basis")
        XCTAssertEqual(PizzaIngredients.summary(for: PizzaIngredients.match("Hawaii", in: templates)!), "Ananas, Schinken")
        let ananas = PizzaIngredients.matchingTemplates("ananas")
        XCTAssertTrue(ananas.contains { $0.name == "Hawaii" })
        XCTAssertTrue(ananas.allSatisfy { $0.ingredients.contains { $0.localizedCaseInsensitiveContains("ananas") } || $0.name.localizedCaseInsensitiveContains("ananas") })
        XCTAssertTrue(PizzaIngredients.matchingTemplates("quattro formaggi").contains { $0.name == "Quattro Formaggi" })
        XCTAssertTrue(PizzaIngredients.matchingTemplates("schinken").contains { $0.name == "Hawaii" })
        XCTAssertEqual(PizzaIngredients.matchingTemplates(" ").map(\.name), templates.map(\.name))
    }
}
