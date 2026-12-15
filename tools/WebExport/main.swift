import Foundation
import CryptoKit
import PizzaCore

struct Catalog: Encodable {
    let schema = 1
    let snapshotDate: String
    let diameters: [Int]
    let varieties: [String]
    let artwork: [String: String]
    let examples: [PizzaOffer]
    let vectors: [Vector]
    let builderPresets: [PizzaBuilderPreset]
    let suggestedToppings: [String]
    let ingredientGroups: [PizzaIngredientGroup]
    let editorHelp: [String: PizzaEditorHelpTopic]
    let sauceStyles: [String: PizzaSauceStyle]
    let sauceDrizzle: [[Double]]
    let ingredientGlyphs: [String: PizzaIngredientGlyph]
    let ingredientArtwork: [String: PizzaIngredientArtwork]
    let nameSuggestions: [PizzaNameSuggestion]
    let builderSnapshot: String
}
struct Vector: Encodable {
    let shape: PizzaShape
    let widthCM: Double
    let heightCM: Double
    let priceCents: Int
    let areaDM2: Double
    let eurosPerDM2: Double
}
func stableID(_ offer: PizzaOffer) -> UUID {
    // UUIDv8 with a deterministic hash of the curated menu key, independent of price.
    let seed = "\(offer.shop)|\(offer.variety)|\(offer.size.shape.rawValue)|\(offer.size.widthCM)|\(offer.size.heightCM)"
    var bytes = Array(SHA256.hash(data: Data(seed.utf8)).prefix(16))
    bytes[6] = (bytes[6] & 0x0f) | 0x80
    bytes[8] = (bytes[8] & 0x3f) | 0x80
    let hex = bytes.map { String(format: "%02x", $0) }.joined()
    let chunks = [0..<8, 8..<12, 12..<16, 16..<20, 20..<32].map { range in
        String(hex[hex.index(hex.startIndex, offsetBy: range.lowerBound)..<hex.index(hex.startIndex, offsetBy: range.upperBound)])
    }
    return UUID(uuidString: chunks.joined(separator: "-"))!
}
if CommandLine.arguments.count > 2, CommandLine.arguments[1] == "--verify-backup" {
    let data = try PizzaCollection.read(URL(fileURLWithPath: CommandLine.arguments[2]))
    let backup = try PizzaBackup.decode(data)
    print("Validated \(backup.offers.count) offers, total \(backup.offers.reduce(0) { $0 + $1.priceCents }) cents")
    exit(0)
}
let examples = try PizzaExamples.makeOffers().map { offer in
    try PizzaOffer(id: stableID(offer), variety: offer.variety, shop: offer.shop, size: offer.size,
                   priceCents: offer.priceCents, isExample: true, exampleSnapshot: offer.exampleSnapshot, isFavorite: offer.isFavorite)
}
let vectors = try ([24.0, 26, 28, 28.5, 30, 32, 34, 36, 40, 45, 48].map {
    try PizzaSize(shape: .round, widthCM: $0)
} + [try PizzaSize(shape: .rectangle, widthCM: 33, heightCM: 46), try PizzaSize(shape: .rectangle, widthCM: 40, heightCM: 60)]).map { size in
    let offer = try PizzaOffer(variety: "Test", shop: "Test", size: size, priceCents: 990)
    return Vector(shape: size.shape, widthCM: size.widthCM, heightCM: size.heightCM,
                  priceCents: offer.priceCents, areaDM2: size.areaDM2, eurosPerDM2: offer.eurosPerDM2)
}
let artwork = Dictionary(uniqueKeysWithValues: PizzaCatalog.varieties.map { ($0, PizzaCatalog.artwork(for: $0)) })
let catalog = Catalog(snapshotDate: PizzaExamples.snapshotDate, diameters: PizzaCatalog.diameters,
                      varieties: PizzaCatalog.varieties, artwork: artwork, examples: examples, vectors: vectors,
                      builderPresets: try PizzaBuilderCatalog.presets(), suggestedToppings: PizzaBuilderCatalog.suggestedToppings, ingredientGroups: PizzaIngredients.groups, editorHelp: PizzaEditorHelp.topics, sauceStyles: PizzaSauces.styles, sauceDrizzle: PizzaSauces.drizzle, ingredientGlyphs: PizzaIngredientGlyphs.items, ingredientArtwork: PizzaIngredientArt.items, nameSuggestions: PizzaIngredients.suggestions, builderSnapshot: PizzaBuilderCatalog.snapshotDate)
let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
let destination = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "web/data/catalog.json")
try encoder.encode(catalog).write(to: destination, options: .atomic)
print("Exported \(examples.count) examples, \(artwork.count) illustrations and \(vectors.count) native calculation vectors.")
