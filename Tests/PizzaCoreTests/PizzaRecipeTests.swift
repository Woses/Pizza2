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
    func testNamedRecipesMatchTyposAndKeepIngredientIdentity() throws {
        let match = try XCTUnwrap(PizzaIngredients.match("Hähnchen Brookoli Hollandiase", in: PizzaIngredients.suggestions))
        XCTAssertEqual(match.name, PizzaCatalog.chicken)
        XCTAssertEqual(match.ingredients, ["Hähnchenbrustfilet", "Brokkoli", "Sauce Hollandaise"])
        XCTAssertEqual(PizzaIngredients.match(" hawaii ", in: PizzaIngredients.suggestions)?.ingredients, ["Ananas", "Schinken"])
        XCTAssertEqual(PizzaIngredients.match("Cipolla", in: PizzaIngredients.suggestions)?.ingredients, ["Zwiebeln"])
        XCTAssertEqual(PizzaIngredients.match(" tonno e cipolla ", in: PizzaIngredients.suggestions)?.ingredients, ["Thunfisch", "Zwiebeln"])
        XCTAssertEqual(PizzaIngredients.key("Hähnchenbrust"), PizzaIngredients.key("Hähnchenbrustfilet"))
        XCTAssertEqual(PizzaIngredients.key("Putenschinken"), PizzaIngredients.key("Schinken"))
        XCTAssertNotEqual(PizzaIngredients.key("Gorgonzola"), PizzaIngredients.key("Extra Käse"))
        XCTAssertNil(PizzaIngredients.match("Meine Überraschung", in: PizzaIngredients.suggestions))
        XCTAssertEqual(PizzaIngredients.key("BBQ-Sauce"), "bbq")
        XCTAssertEqual(PizzaIngredients.key("Knoblauch-Sauce"), "garlic")
        XCTAssertEqual(PizzaIngredients.key("Sauce Hollandaise"), "hollandaise")
        XCTAssertEqual(PizzaSauces.styles.count, 7)
    }
    func testOwnNamedRecipeOverridesSuggestionWithoutCopyingPrices() throws {
        let recipe = try PizzaRecipe(basePriceCents: 500, toppings: [PizzaTopping(name: "Ananas", priceCents: 90)])
        let offer = try PizzaOffer(variety: "Hawaii", shop: "Eigener Laden", size: PizzaSize(shape: .round, widthCM: 30), priceCents: 590, recipe: recipe)
        let suggestions = PizzaIngredients.suggestions(offers: [offer])
        XCTAssertEqual(suggestions.filter { $0.name == "Hawaii" }.count, 1)
        XCTAssertEqual(PizzaIngredients.match("Hawaii", in: suggestions)?.ingredients, ["Ananas"])
        XCTAssertEqual(try PizzaBackup.decode(PizzaBackup(offers: [offer]).data()).offers.first?.variety, "Hawaii")
    }

    func testIngredientGroupsKeepSaucesSeparateAndUnknownItemsVisible() {
        let expected = ["Hähnchenbrustfilet": "meat", "Putenschinken": "meat", "Scampi": "seafood", "Thunfisch": "seafood", "Ananas": "plants", "Champignons": "plants", "Extra Käse": "dairy", "Ei": "dairy", "Knoblauchsauce": "sauces", "Sahnesauce": "sauces", "Eigene Spezialität": "other", "": "other"]
        for (name, group) in expected { XCTAssertEqual(PizzaIngredients.group(for: name), group, name) }
        XCTAssertEqual(PizzaIngredients.groups.map(\.id), ["meat", "seafood", "plants", "dairy", "sauces", "other"])
    }

    func testExpandedIngredientsHaveGroupsAndNoDuplicateNames() {
        let names = PizzaBuilderCatalog.suggestedToppings
        XCTAssertEqual(names.count, 47)
        XCTAssertEqual(Set(names).count, names.count)
        XCTAssertTrue(names.contains("Dönerfleisch")); XCTAssertTrue(names.contains("Spiegelei")); XCTAssertTrue(names.contains("Basilikum"))
        XCTAssertNotEqual(PizzaIngredients.key("Ei"), PizzaIngredients.key("Spiegelei"))
        for name in names { XCTAssertNotEqual(PizzaIngredients.group(for: name), "other", name) }
        for name in ["Tomatensauce", "Chilisauce", "Joghurtsauce", "Pesto"] { XCTAssertNotNil(PizzaSauces.styles[PizzaIngredients.key(name)]) }
    }

    func testEverySuggestedIngredientHasArtworkAndCheesesStayDistinct() {
        for name in PizzaBuilderCatalog.suggestedToppings {
            let key = PizzaIngredients.key(name)
            XCTAssertTrue(PizzaIngredientGlyphs.items[key] != nil || PizzaIngredientArt.items[key] != nil || PizzaSauces.styles[key] != nil, name)
        }
        let cheeses = ["Extra Käse", "Mozzarella", "Gorgonzola", "Feta", "Parmesan", "Cheddar"]
        XCTAssertEqual(Set(cheeses.map(PizzaIngredients.key)).count, cheeses.count)
        let paths = cheeses.dropFirst().compactMap { PizzaIngredientGlyphs.items[PizzaIngredients.key($0)]?.layers.first?.path }
        XCTAssertEqual(Set(paths).count, 5)
    }

    func testVectorArtworkPathsAreValidForBothRenderers() throws {
        let arity = ["M": 2, "L": 2, "Q": 4, "C": 6, "Z": 0]
        for (key, glyph) in PizzaIngredientGlyphs.items {
            XCTAssertFalse(glyph.layers.isEmpty, key)
            for layer in glyph.layers {
                let tokens = layer.path.split(separator: " ").map(String.init)
                XCTAssertEqual(tokens.first, "M", key)
                var index = 0
                while index < tokens.count {
                    let count = try XCTUnwrap(arity[tokens[index]], "\(key): unsupported path command")
                    index += 1
                    XCTAssertLessThanOrEqual(index + count, tokens.count, key)
                    for token in tokens[index..<min(index + count, tokens.count)] {
                        XCTAssertTrue(try XCTUnwrap(Double(token), key).isFinite, key)
                    }
                    index += count
                }
            }
        }
        // The second contour must remain a hole on any background, not be filled with dough.
        XCTAssertEqual(PizzaIngredientGlyphs.items["pepper"]?.layers.first?.path.components(separatedBy: "M ").count, 3)
    }

}
