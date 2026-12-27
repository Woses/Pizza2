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
}
