import XCTest
@testable import PizzaCore

final class PizzaRecipeTests: XCTestCase {
    func testBelegerAddsEachSelectedToppingOnceAndOrdersMultiplyWholePizza() throws {
        let recipe = try PizzaRecipe(basePriceCents: 690, toppings: [PizzaTopping(name: "Brokkoli", priceCents: 100), PizzaTopping(name: "Hähnchenbrustfilet", priceCents: 200)])
        XCTAssertEqual(recipe.priceCents, 990)
        let offer = try PizzaOffer(variety: "Beleger", shop: "A", size: PizzaSize(shape: .round, widthCM: 28), priceCents: recipe.priceCents, recipe: recipe)
        XCTAssertEqual(try PizzaOrder(offer: offer, quantity: 2, deliveryCents: 300).totalCents, 2280)
        XCTAssertEqual(PizzaComparison.ranked([offer], query: "brokkoli"), [offer])
    }
    func testRecipeRejectsDuplicateNamesNegativeSurchargesAndMismatchedTotals() throws {
        XCTAssertThrowsError(try PizzaTopping(name: "", priceCents: 0))
        XCTAssertThrowsError(try PizzaTopping(name: "Salami", priceCents: -1))
        let salami = try PizzaTopping(name: "Salami", priceCents: 150)
        XCTAssertThrowsError(try PizzaRecipe(basePriceCents: 850, toppings: [salami, PizzaTopping(name: "salami", priceCents: 150)]))
        let recipe = try PizzaRecipe(basePriceCents: 850, toppings: [salami])
        XCTAssertThrowsError(try PizzaOffer(variety: "Beleger", shop: "A", size: PizzaSize(shape: .round, widthCM: 32), priceCents: 850, recipe: recipe))
        XCTAssertEqual(try PizzaRecipe(basePriceCents: 850, toppings: [PizzaTopping(name: "Knoblauch", priceCents: 0)]).priceCents, 850)
    }
    func testRecipesRoundTripThroughBackupsAndRemainDistinctWhenMerging() throws {
        let size = try PizzaSize(shape: .round, widthCM: 32)
        let a = try PizzaRecipe(basePriceCents: 850, toppings: [PizzaTopping(name: "Brokkoli", priceCents: 150)])
        let b = try PizzaRecipe(basePriceCents: 850, toppings: [PizzaTopping(name: "Champignons", priceCents: 150)])
        let offerA = try PizzaOffer(variety: "Beleger", shop: "A", size: size, priceCents: 1000, recipe: a)
        let offerB = try PizzaOffer(variety: "Beleger", shop: "A", size: size, priceCents: 1000, recipe: b)
        XCTAssertEqual(try PizzaBackup.decode(PizzaBackup(offers: [offerA]).data()).offers, [offerA])
        XCTAssertEqual(try PizzaImportPlan(existing: [offerA], incoming: [offerB]).additions, [offerB])
    }
    func testRealTemplatesUseTheirOwnSizeSpecificPrices() throws {
        let presets = try PizzaBuilderCatalog.presets()
        XCTAssertEqual(presets.count, 4)
        let g24 = try XCTUnwrap(presets.first { $0.id == "g-24" }), g40 = try XCTUnwrap(presets.first { $0.id == "g-40" }), h32 = try XCTUnwrap(presets.first { $0.id == "h-32" })
        XCTAssertEqual(g24.basePriceCents, 450); XCTAssertEqual(g40.basePriceCents, 1390)
        XCTAssertEqual(g24.toppings.first { $0.name == "Brokkoli" }?.priceCents, 75)
        XCTAssertEqual(g40.toppings.first { $0.name == "Brokkoli" }?.priceCents, 200)
        XCTAssertFalse(g24.toppings.contains { $0.name == "Sauce Hollandaise" })
        XCTAssertEqual(h32.basePriceCents, 850)
        XCTAssertEqual(h32.toppings.first { $0.name == "Hähnchenbrust" }?.priceCents, 200)
    }
}
