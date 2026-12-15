import Foundation

/// Shared vector artwork in a 100 × 100 view box, used by SwiftUI and the web.
/// Paths use explicit M, L, Q, C and Z commands; even-odd filling keeps cutouts transparent.
public struct PizzaIngredientGlyph: Encodable, Sendable {
    public struct Layer: Encodable, Sendable {
        public let path: String
        public let fill: String
        public let shade: String
        public let stroke: String
        public let width: Double
        init(_ path: String, _ fill: String, _ shade: String? = nil, stroke: String = "#713e20", width: Double = 3.5) {
            self.path = path; self.fill = fill; self.shade = shade ?? fill
            self.stroke = stroke; self.width = width
        }
    }
    public let layers: [Layer]
    init(_ layers: [Layer]) { self.layers = layers }
}

public enum PizzaIngredientGlyphs {
    private typealias L = PizzaIngredientGlyph.Layer
    public static let items: [String: PizzaIngredientGlyph] = [
        "spinach": .init([
            L("M 30 9 C 52 12 72 39 70 65 Q 67 82 59 91 C 38 83 21 60 22 36 Q 21 19 30 9 Z", "#489b39", "#28732b", stroke: "#245b26"),
            L("M 59 87 L 66 97", "none", stroke: "#245b26", width: 3),
            L("M 32 20 Q 43 51 59 85 M 39 39 L 50 27 M 47 58 L 61 43 M 42 46 L 28 39 M 53 72 L 35 62", "none", stroke: "#a4c952", width: 3)
        ]),
        "mushroom": .init([
            L("M 12 60 C 1 40 22 11 50 11 C 79 10 99 35 91 56 Q 87 67 76 63 L 64 57 L 71 85 Q 73 91 62 94 L 46 96 Q 37 96 34 86 L 31 61 Q 21 70 12 60 Z", "#fff0d0", "#f2cfa5"),
            L("M 19 52 Q 28 42 40 42 L 38 49 Q 30 49 24 57 Q 20 58 19 52 Z M 58 42 Q 73 42 82 52 L 77 57 Q 68 49 60 49 Z", "#a66b42", "#805032", stroke: "#794323", width: 2),
            L("M 25 49 L 28 52 M 33 45 L 34 49 M 65 45 L 64 49 M 73 48 L 71 52", "none", stroke: "#e4b98e", width: 1.8),
            L("M 42 45 Q 48 42 54 45 L 63 84 Q 64 89 57 90 L 47 91 Q 43 90 42 84 Z", "#fff5dc", "#ffe3b7", stroke: "#e1ba8c", width: 1.8),
            L("M 20 36 C 34 17 63 15 79 35", "none", stroke: "#e3bd93", width: 2.3)
        ]),
        "broccoli": .init([
            L("M 44 94 L 41 73 L 23 57 L 18 37 L 30 35 L 35 51 L 45 59 L 43 31 L 56 31 L 57 58 L 69 47 L 72 33 L 84 36 L 79 55 L 62 74 L 66 91 Q 55 99 44 94 Z", "#b3cf4e", "#8ab33d", stroke: "#2d5a26", width: 4),
            L("M 11 45.92 C 0 42.64 3 28.7 13 26.24 C 5 14.76 21 7.38 32 13.94 C 32 3.28 50 1.64 58 10.66 C 69 2.46 84 10.66 83 20.5 C 99 18.86 105 34.44 93 40.18 C 101 51.66 84 59.86 73 51.66 C 64 59.86 51 53.3 49 45.92 C 39 56.58 25 53.3 22 44.28 Q 16 50.84 11 45.92 Z", "#619f39", "#367b2a", stroke: "#245424", width: 4),
            L("M 15 30.34 C 12 20.5 26 16.4 34 23.78 C 36 13.12 53 13.12 58 22.14 C 70 13.94 85 20.5 82 31.16 M 23 40.18 Q 28 31.98 39 36.08 M 54 32.8 Q 61 27.88 69 32.8 M 74 41.82 Q 84 38.54 89 31.98", "none", stroke: "#36732b", width: 2.5),
            L("M 50 88 L 48 70 M 34 54 L 40 60 M 65 58 L 72 51", "none", stroke: "#d2df77", width: 2.5)
        ]),
        "pineapple": .init([
            L("M 17 27 Q 47 7 82 20 L 70 83 Q 55 86 43 93 Z", "#ffe46c", "#ffcb36", stroke: "#c38b1c", width: 3.5),
            L("M 32 26 L 49 76 M 51 23 L 57 74 M 69 25 L 64 73", "none", stroke: "#e5aa22", width: 3)
        ]),
        "tuna": .init([
            L("M 12 48 L 30 37 L 25 28 L 47 30 L 64 17 L 64 32 L 82 25 L 76 42 L 91 39 L 83 55 L 91 58 L 72 66 L 69 81 L 55 74 L 40 88 L 38 71 L 19 75 L 26 60 L 9 61 Z", "#f7c591", "#e9a874", stroke: "#b77a48", width: 3),
            L("M 20 54 L 47 43 L 63 26 M 30 65 L 56 52 L 77 36 M 46 72 L 68 58 L 80 49", "none", stroke: "#cc8c53", width: 2.5)
        ]),
        "chicken": .init([
            L("M 10 65 Q 9 48 27 36 L 45 21 Q 60 12 76 29 Q 89 32 92 44 Q 98 53 83 63 L 61 69 Q 49 67 39 76 Q 19 90 11 76 Z", "#f8cb8f", "#efa75b", stroke: "#a75c29", width: 3.5),
            L("M 22 59 L 40 40 Q 47 27 62 32 L 79 41 Q 85 46 73 51 L 54 57 Q 42 55 31 66 Z", "#ffe1ad", "#f7cd94", stroke: "#dda264", width: 2),
            L("M 34 46 L 38 53 M 47 36 L 52 44 M 61 35 L 66 42 M 68 48 L 72 55", "none", stroke: "#b8783f", width: 2.5)
        ]),
        "onion": .init([
            L("M 17 88 C -2 57 16 22 46 14 Q 69 5 90 21 L 80 38 Q 62 27 44 36 C 26 47 25 66 35 79 Z", "#df8fbe", "#b95197", stroke: "#7b3b64", width: 3.5),
            L("M 24 82 C 8 51 40 16 82 28", "none", stroke: "#f4c9e2", width: 5)
        ]),
        "ham": .init([
            L("M 13 30 Q 23 22 35 12 Q 43 8 51 18 L 82 45 Q 98 53 89 68 L 75 81 L 43 94 Q 34 99 27 89 Q 19 76 16 57 Q 7 44 13 30 Z", "#ff9da7", "#ec7188", stroke: "#b8435c", width: 3.5),
            L("M 13 30 Q 31 41 46 32 Q 61 22 69 35 L 84 48 Q 57 43 40 64 Q 25 74 17 57 Z", "#ffb8bf", "#f18b9e", stroke: "#dc7084", width: 2),
            L("M 38 81 Q 60 64 84 65 Q 92 69 80 77 L 50 90 Q 33 96 38 81 Z", "#e9667b", "#ca425e", stroke: "#b8435c", width: 3)
        ]),
        "pepper": .init([
            L("M 34 19 C 27 3 6 16 15 34 C -1 42 5 66 23 67 C 21 86 43 95 54 80 C 69 96 92 80 82 62 C 102 49 90 26 73 29 C 73 9 47 5 40 22 Z M 37 37 C 33 26 21 32 27 43 C 13 48 20 60 33 56 C 29 73 44 77 50 64 C 61 80 75 66 64 54 C 81 53 78 39 64 43 C 68 27 49 24 46 39 Z", "#ffbd2e", "#ef7f16", stroke: "#a35512")
        ]),
        "mozzarella": .init([
            L("M 14 53 C 7 28 26 14 44 21 C 64 5 87 24 82 41 C 102 61 78 84 60 78 C 39 97 12 78 14 53 Z", "#fffbed", "#e6d9ba"),
            L("M 31 37 Q 45 26 55 34 M 54 64 Q 66 71 75 58", "none", stroke: "#c2af85", width: 3)
        ]),
        "gorgonzola": .init([
            L("M 12 70 L 30 17 Q 35 12 42 16 L 88 47 L 88 76 L 37 90 Z", "#fff0bf", "#dfd5ab"),
            L("M 12 70 L 38 62 L 88 47 M 38 62 L 37 90", "none", stroke: "#a58a58", width: 3),
            L("M 36 29 L 43 42 L 36 50 M 43 42 L 54 40 M 58 26 L 56 34 L 67 40 M 57 64 L 62 75 L 74 68 M 25 72 L 29 78", "none", stroke: "#477969", width: 4)
        ]),
        "feta": .init([
            L("M 11 28 L 36 16 L 60 31 L 58 60 L 33 73 L 10 57 Z", "#fffbed", "#e3dfce"),
            L("M 11 28 L 34 42 L 60 31 M 34 42 L 33 73", "none", stroke: "#ae9b7c", width: 3),
            L("M 47 60 L 69 47 L 90 59 L 90 81 L 69 92 L 47 80 Z", "#fffbed", "#e3dfce"),
            L("M 47 60 L 69 72 L 90 59 M 69 72 L 69 92 M 21 43 L 23 44 M 43 29 L 45 30 M 79 78 L 81 77", "none", stroke: "#ae9b7c", width: 3)
        ]),
        "parmesan": .init([
            L("M 12 76 L 41 13 Q 62 17 89 37 L 87 70 Q 58 87 12 76 Z", "#fff0ac", "#e4bc62"),
            L("M 12 76 L 40 52 L 89 37 M 40 52 L 41 13", "none", stroke: "#b2893c", width: 3),
            L("M 16 76 Q 55 86 87 69 L 87 78 Q 57 94 13 84 Z", "#d39b39", "#b87a29"),
            L("M 47 62 L 51 59 M 60 68 L 64 65 M 69 51 L 73 49 M 53 38 L 56 35", "none", stroke: "#bb963d", width: 3)
        ]),
        "cheddar": .init([
            L("M 12 49 L 69 17 L 88 40 L 88 76 L 31 91 L 12 74 Z", "#ffbf35", "#ef8720"),
            L("M 12 49 L 32 65 L 88 40 M 32 65 L 31 91", "none", stroke: "#a85b1b", width: 3),
            L("M 51 37 C 51 30 62 26 65 32 C 69 38 55 45 51 37 Z M 53 70 C 53 62 65 59 65 66 C 65 74 53 78 53 70 Z M 74 58 C 74 53 81 51 81 56 C 81 62 74 64 74 58 Z", "#d67c18", stroke: "#ad5e16", width: 2)
        ]),
        "bacon": .init([
            L("M 18 13 Q 35 8 45 24 Q 57 40 71 30 L 85 43 Q 66 60 49 45 Q 32 29 23 36 Z M 13 54 Q 32 44 45 61 Q 60 77 76 63 L 88 79 Q 64 98 44 80 Q 28 65 17 76 Z", "#e78364", "#be4d3e"),
            L("M 23 23 Q 35 20 48 34 Q 60 46 75 38 M 19 64 Q 31 59 48 73 Q 62 86 81 73", "none", stroke: "#ffe1b4", width: 6)
        ]),
        "sucuk": .init([
            L("M 13 52 C 13 30 29 17 47 21 C 70 15 87 31 87 52 C 90 73 72 88 51 83 C 27 91 10 76 13 52 Z", "#ce4c29", "#a7301d"),
            L("M 29 35 L 37 39 M 56 30 L 60 36 M 72 47 L 66 51 M 43 56 L 49 61 M 28 68 L 33 65 M 59 73 L 64 70", "none", stroke: "#ffca85", width: 6)
        ]),
        "beef": .init([
            L("M 16 34 L 26 18 L 42 23 L 49 15 L 65 24 L 81 21 L 89 40 L 77 51 L 85 69 L 69 82 L 52 76 L 38 89 L 23 73 L 12 62 L 24 48 Z", "#b7764b", "#8c4c31"),
            L("M 29 34 L 39 40 L 32 52 M 55 31 L 65 42 L 58 55 M 40 66 L 49 61 L 62 70 M 23 62 L 28 67", "none", stroke: "#d99d6b", width: 4)
        ]),
        "doner": .init([
            L("M 17 27 Q 48 13 84 23 L 75 40 Q 48 33 18 48 L 10 40 Z M 23 54 Q 54 34 90 48 L 78 67 Q 49 57 28 74 L 16 67 Z M 32 81 Q 52 62 76 73 L 71 86 L 40 94 Z", "#d79b5e", "#ad693e"),
            L("M 23 31 Q 50 22 75 28 M 31 57 Q 53 45 78 51 M 43 83 L 63 77", "none", stroke: "#f3c78c", width: 4)
        ]),
        "parma": .init([
            L("M 15 29 Q 32 10 51 24 Q 73 7 87 27 Q 93 47 74 56 Q 91 77 68 87 Q 51 93 40 76 Q 17 89 10 66 Q 4 47 24 42 Z", "#edaa91", "#d17a69"),
            L("M 21 30 Q 39 24 46 40 Q 55 52 73 32 M 23 61 Q 41 48 52 66 Q 60 81 72 76", "none", stroke: "#ffe7c6", width: 7)
        ]),
        "salmon": .init([
            L("M 14 34 Q 30 10 56 20 L 85 39 Q 96 57 78 76 Q 58 92 37 76 L 13 58 Z", "#ffa47b", "#e76f51"),
            L("M 24 32 Q 41 34 45 53 Q 49 71 69 73 M 40 22 Q 56 31 59 46 Q 62 60 83 62 M 15 47 Q 27 45 31 61", "none", stroke: "#ffe4bc", width: 5)
        ]),
        "anchovy": .init([
            L("M 14 38 Q 50 16 82 37 L 93 27 L 90 47 L 93 61 L 79 52 Q 46 74 12 49 Q 7 44 14 38 Z", "#b8ba94", "#7d8c78"),
            L("M 24 45 Q 49 37 76 45", "none", stroke: "#e4d7ae", width: 4),
            L("M 21 39 L 22 39", "none", stroke: "#553b29", width: 5)
        ]),
        "mussel": .init([
            L("M 20 80 C 0 59 19 14 49 11 C 80 8 99 40 84 66 Q 65 92 20 80 Z", "#63837f", "#304d51"),
            L("M 23 76 Q 26 36 48 18 M 29 76 Q 48 40 66 22 M 35 78 Q 65 58 81 41", "none", stroke: "#b2b29a", width: 3),
            L("M 22 78 Q 50 86 73 68 Q 50 62 22 78 Z", "#f2b26c", "#cf7d43")
        ]),
        "calamari": .init([
            L("M 12 49 C 7 22 36 10 57 24 C 83 15 99 45 80 65 C 67 88 30 87 17 69 Z M 32 49 C 28 38 41 33 50 41 C 63 31 76 45 65 56 C 57 69 35 66 32 49 Z", "#fff3d4", "#e8c99e"),
            L("M 30 83 Q 62 96 84 73", "none", stroke: "#c69763", width: 5)
        ]),
        "corn": .init([
            L("M 12 29 Q 29 17 35 37 L 33 59 Q 16 71 10 52 Z M 43 18 Q 60 10 66 28 L 64 52 Q 46 65 41 44 Z M 69 48 Q 86 36 92 56 L 90 78 Q 72 92 67 70 Z M 34 68 Q 49 56 55 74 L 54 89 Q 39 99 33 85 Z", "#ffe477", "#efb42c", stroke: "#ae731d")
        ]),
        "tomato": .init([
            L("M 13 53 C 5 29 30 12 49 21 C 71 10 95 30 86 57 C 83 85 53 94 30 79 Q 16 70 13 53 Z", "#f66b38", "#d83a20", stroke: "#9b341c"),
            L("M 48 23 L 31 16 L 39 31 L 23 35 L 43 40 L 49 55 L 56 38 L 75 34 L 60 28 L 64 15 Z", "#6e9a39", "#426927", stroke: "#3a5825", width: 3)
        ]),
        "cherryTomato": .init([
            L("M 9 41 C 9 15 48 12 53 37 C 59 62 12 70 9 41 Z M 51 68 C 48 41 89 37 92 63 C 97 90 55 97 51 68 Z", "#ff7850", "#d83b25", stroke: "#9b341c"),
            L("M 29 24 L 20 18 L 26 30 L 16 33 L 32 36 L 43 28 L 34 28 L 37 17 Z M 72 50 L 63 45 L 66 55 L 56 60 L 72 62 L 83 53 L 75 54 L 79 44 Z", "#7aa144", "#416c30", stroke: "#3e5e2a", width: 2.5)
        ]),
        "olive": .init([
            L("M 22 21 C 44 1 77 18 80 45 C 87 74 59 98 34 85 C 10 75 5 43 22 21 Z M 37 37 C 48 26 64 37 62 51 C 61 68 41 74 34 59 C 29 51 31 43 37 37 Z", "#66764c", "#303f2e", stroke: "#344125")
        ]),
        "artichoke": .init([
            L("M 22 59 L 44 83 L 60 81 L 84 48 L 75 21 L 56 35 L 48 12 L 36 35 L 17 24 Z", "#b9c877", "#7d9a51", stroke: "#4d6333"),
            L("M 22 59 L 36 47 L 48 65 L 57 42 L 67 55 L 84 48 M 36 47 L 36 35 M 57 42 L 56 35 M 48 65 L 44 83", "none", stroke: "#617b3a", width: 3),
            L("M 37 78 Q 52 68 66 77 L 60 90 L 43 91 Z", "#e4dc9e", "#bbc47e", stroke: "#617b3a", width: 3)
        ]),
        "rocket": .init([
            L("M 25 87 L 39 64 L 23 60 L 41 49 L 31 37 L 52 37 L 48 22 L 65 27 L 80 10 L 86 29 L 74 42 L 84 53 L 63 57 L 65 70 L 48 70 L 34 92 Z", "#86b34a", "#4d812f", stroke: "#355923"),
            L("M 29 87 L 75 24", "none", stroke: "#c0d174", width: 3)
        ]),
        "jalapeno": .init([
            L("M 12 42 C 15 14 48 6 73 24 C 97 43 91 75 65 86 C 40 96 8 71 12 42 Z M 33 43 C 32 30 51 26 63 38 C 78 50 63 71 48 67 C 37 64 29 54 33 43 Z", "#87b53d", "#54852c", stroke: "#3b5f25"),
            L("M 28 33 L 32 37 M 65 27 L 63 32 M 76 60 L 70 58 M 46 80 L 48 74", "none", stroke: "#f2df9e", width: 4)
        ]),
        "chili": .init([
            L("M 25 27 Q 52 18 61 48 Q 73 69 89 71 Q 55 96 34 68 Q 18 48 25 27 Z", "#f57437", "#cc3420", stroke: "#95351c"),
            L("M 26 29 L 28 17 Q 37 6 47 12 L 47 19 Q 35 15 37 30 Z", "#6e983e", "#466b2e", stroke: "#3b5526", width: 3),
            L("M 34 41 Q 38 59 52 68", "none", stroke: "#ffb366", width: 4)
        ]),
        "zucchini": .init([
            L("M 12 52 C 12 25 35 14 60 20 C 86 24 97 49 84 71 C 70 95 37 91 20 73 Z", "#6c963f", "#456d2e", stroke: "#3e5929"),
            L("M 22 52 C 20 31 40 24 59 30 C 79 35 83 54 72 69 C 56 86 25 75 22 52 Z", "#e7e5a5", "#c4d488", stroke: "#5c7935", width: 3),
            L("M 39 44 L 42 48 M 56 40 L 54 46 M 62 60 L 57 59 M 42 65 L 45 60", "none", stroke: "#929c52", width: 3)
        ]),
        "aubergine": .init([
            L("M 17 51 C 17 24 46 13 69 25 C 95 39 94 68 72 83 C 49 97 18 80 17 51 Z", "#967294", "#5e3d68", stroke: "#51354e"),
            L("M 27 51 C 25 33 45 23 62 32 C 82 42 82 62 65 73 C 48 85 26 70 27 51 Z", "#f2e6bd", "#d9cca4", stroke: "#866c69", width: 3),
            L("M 43 43 L 46 46 M 58 44 L 56 48 M 45 62 L 48 59 M 62 60 L 59 57", "none", stroke: "#a78d65", width: 3)
        ]),
        "garlicClove": .init([
            L("M 51 12 Q 60 33 77 45 Q 95 65 75 82 Q 48 96 26 76 Q 11 57 30 39 Q 44 27 51 12 Z", "#fff2d6", "#dec9a7"),
            L("M 51 20 Q 36 55 47 79 M 53 27 Q 61 50 72 67", "none", stroke: "#baa17a", width: 3)
        ]),
        "basil": .init([
            L("M 47 83 C 16 81 2 47 17 19 C 48 15 65 44 47 83 Z", "#6aab41", "#367431", stroke: "#315d28"),
            L("M 49 71 C 36 45 58 13 85 13 C 102 42 78 75 49 71 Z", "#81b84a", "#428134", stroke: "#315d28"),
            L("M 48 90 L 29 35 M 47 79 L 73 30 M 37 59 L 23 53 M 58 54 L 76 47", "none", stroke: "#bdd878", width: 3)
        ]),
        "egg": .init([
            L("M 17 52 C 22 26 49 8 65 22 C 83 36 93 71 72 85 C 50 100 8 82 17 52 Z", "#fff9e8", "#e5d6b7"),
            L("M 36 53 C 36 38 57 30 67 47 C 81 69 48 85 38 65 Z", "#ffcc42", "#ef9d22", stroke: "#bd7b24", width: 3)
        ]),
        "friedEgg": .init([
            L("M 12 43 C 5 29 26 14 40 23 C 58 5 79 21 74 37 C 100 41 97 65 79 70 C 82 92 55 97 43 80 C 24 94 4 76 17 61 Q 8 56 12 43 Z", "#fffbed", "#ebdec1"),
            L("M 34 52 C 34 29 68 28 70 49 C 73 74 35 78 34 52 Z", "#ffcb3d", "#f09a22", stroke: "#b97622", width: 3),
            L("M 43 44 Q 47 38 54 40", "none", stroke: "#ffe89a", width: 4)
        ])
    ]
}
