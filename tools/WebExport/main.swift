import Foundation
#if canImport(CryptoKit)
import CryptoKit
#else
/// SHA-256 only runs as a Linux fallback for the deterministic example UUIDs;
/// Apple platforms keep using CryptoKit unchanged.
private func sha256ForLinux(_ data: Data) -> [UInt8] {
    let k: [UInt32] = [
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
        0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
        0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
        0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
        0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
        0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
        0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
        0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ]
    var h: [UInt32] = [
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    ]
    var message = [UInt8](data)
    let bitLength = UInt64(message.count) * 8
    message.append(0x80)
    while message.count % 64 != 56 { message.append(0) }
    for shift in stride(from: 56, through: 0, by: -8) {
        message.append(UInt8((bitLength >> UInt64(shift)) & 0xff))
    }
    func rotateRight(_ value: UInt32, _ amount: UInt32) -> UInt32 {
        (value >> amount) | (value << (32 - amount))
    }
    var w = [UInt32](repeating: 0, count: 64)
    for chunk in stride(from: 0, to: message.count, by: 64) {
        for i in 0..<16 {
            let j = chunk + i * 4
            w[i] = (UInt32(message[j]) << 24) | (UInt32(message[j + 1]) << 16)
                | (UInt32(message[j + 2]) << 8) | UInt32(message[j + 3])
        }
        for i in 16..<64 {
            let s0 = rotateRight(w[i - 15], 7) ^ rotateRight(w[i - 15], 18) ^ (w[i - 15] >> 3)
            let s1 = rotateRight(w[i - 2], 17) ^ rotateRight(w[i - 2], 19) ^ (w[i - 2] >> 10)
            w[i] = w[i - 16] &+ s0 &+ w[i - 7] &+ s1
        }
        var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7]
        for i in 0..<64 {
            let s1 = rotateRight(e, 6) ^ rotateRight(e, 11) ^ rotateRight(e, 25)
            let ch = (e & f) ^ (~e & g)
            let temp1 = hh &+ s1 &+ ch &+ k[i] &+ w[i]
            let s0 = rotateRight(a, 2) ^ rotateRight(a, 13) ^ rotateRight(a, 22)
            let maj = (a & b) ^ (a & c) ^ (b & c)
            let temp2 = s0 &+ maj
            hh = g; g = f; f = e; e = d &+ temp1; d = c; c = b; b = a; a = temp1 &+ temp2
        }
        h[0] = h[0] &+ a; h[1] = h[1] &+ b; h[2] = h[2] &+ c; h[3] = h[3] &+ d
        h[4] = h[4] &+ e; h[5] = h[5] &+ f; h[6] = h[6] &+ g; h[7] = h[7] &+ hh
    }
    var output: [UInt8] = []
    for value in h {
        output.append(UInt8((value >> 24) & 0xff)); output.append(UInt8((value >> 16) & 0xff))
        output.append(UInt8((value >> 8) & 0xff)); output.append(UInt8(value & 0xff))
    }
    return output
}
private func sha256Hash(_ data: Data) -> [UInt8] { sha256ForLinux(data) }
#endif
import PizzaCore

private func sha256Prefix16(_ data: Data) -> [UInt8] {
    #if canImport(CryptoKit)
    return Array(SHA256.hash(data: data).prefix(16))
    #else
    return Array(sha256Hash(data).prefix(16))
    #endif
}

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
    var bytes = sha256Prefix16(Data(seed.utf8))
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
                   priceCents: offer.priceCents, isExample: true, exampleSnapshot: offer.exampleSnapshot, isFavorite: offer.isFavorite, rating: offer.rating)
}
let vectors = try ([24.0, 26, 28, 28.5, 30, 32, 34, 36, 40, 45, 48].map {
    try PizzaSize(shape: .round, widthCM: $0)
} + [try PizzaSize(shape: .rectangle, widthCM: 33, heightCM: 46), try PizzaSize(shape: .rectangle, widthCM: 40, heightCM: 60)]).map { size in
    let offer = try PizzaOffer(variety: "Test", shop: "Test", size: size, priceCents: 990)
    return Vector(shape: size.shape, widthCM: size.widthCM, heightCM: size.heightCM,
                  priceCents: offer.priceCents, areaDM2: size.areaDM2, eurosPerDM2: offer.eurosPerDM2)
}
let artwork = Dictionary(uniqueKeysWithValues: PizzaCatalog.varieties.map { ($0, PizzaCatalog.artwork(for: $0)) })
let catalog = Catalog(snapshotDate: PizzaExamples.latestSnapshotDate, diameters: PizzaCatalog.diameters,
                      varieties: PizzaCatalog.varieties, artwork: artwork, examples: examples, vectors: vectors,
                      builderPresets: try PizzaBuilderCatalog.presets(), suggestedToppings: PizzaBuilderCatalog.suggestedToppings, ingredientGroups: PizzaIngredients.groups, editorHelp: PizzaEditorHelp.topics, sauceStyles: PizzaSauces.styles, sauceDrizzle: PizzaSauces.drizzle, ingredientGlyphs: PizzaIngredientGlyphs.items, ingredientArtwork: PizzaIngredientArt.items, nameSuggestions: PizzaIngredients.suggestions, builderSnapshot: PizzaBuilderCatalog.snapshotDate)
let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
let destination = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "web/data/catalog.json")
try encoder.encode(catalog).write(to: destination, options: .atomic)
print("Exported \(examples.count) examples, \(artwork.count) illustrations and \(vectors.count) native calculation vectors.")
