import Foundation

/// Windows onto existing 320-unit pizza illustrations. The original bitmap files remain unchanged.
public struct PizzaIngredientArtwork: Encodable, Sendable {
    public let asset: String
    public let crop: [Double]
    public let outline: [[Double]]
}
public enum PizzaIngredientArt {
    public static let items: [String: PizzaIngredientArtwork] = [
        "salami": .init(asset: "PizzaSalami", crop: [108,63,42,42], outline: [[50,0],[80,10],[100,45],[90,80],[50,100],[15,85],[0,50],[12,15]]),
        "mushroom": .init(asset: "PizzaFunghi", crop: [105,63,47,45], outline: [[4,55],[5,30],[25,8],[60,0],[89,16],[100,45],[86,64],[65,60],[76,90],[48,100],[35,66],[15,72]]),
        "broccoli": .init(asset: "PizzaVegetariana", crop: [105,60,51,50], outline: [[5,35],[14,15],[40,3],[65,0],[92,19],[100,43],[80,62],[76,94],[48,100],[39,72],[13,69],[0,48]]),
        "ham": .init(asset: "PizzaProsciutto", crop: [105,70,51,43], outline: [[0,27],[45,0],[68,9],[83,35],[100,62],[95,83],[43,100],[21,75],[18,45]]),
        "pineapple": .init(asset: "PizzaHawaii", crop: [121,69,34,36], outline: [[0,18],[42,0],[100,7],[79,100],[52,92]]),
        "chicken": .init(asset: "PizzaChicken", crop: [106,64,47,32], outline: [[0,69],[11,28],[46,0],[72,5],[100,41],[91,66],[49,85],[12,100]]),
        "hollandaise": .init(asset: "PizzaChicken", crop: [167,85,47,28], outline: [[0,60],[8,37],[34,39],[65,0],[100,0],[100,16],[73,21],[46,60],[20,59],[6,100],[0,90]]),
        "pepper": .init(asset: "PizzaVegetariana", crop: [63,102,50,49], outline: [[35,0],[67,3],[78,19],[97,32],[100,62],[80,77],[62,99],[34,95],[18,78],[0,64],[0,35],[16,21]]),
        "onion": .init(asset: "PizzaTonno", crop: [114,63,46,36], outline: [[0,90],[2,50],[20,16],[60,0],[100,10],[100,28],[60,25],[31,40],[19,70],[20,100]]),
        "spinach": .init(asset: "PizzaSpinaci", crop: [98,79,44,43], outline: [[0,0],[45,5],[79,35],[100,100],[64,84],[18,51]]),
        "tuna": .init(asset: "PizzaTonno", crop: [120,90,35,29], outline: [[0,20],[38,0],[56,20],[100,0],[82,45],[100,59],[59,77],[30,100],[14,72]]),
        "shrimp": .init(asset: "PizzaFruttiDiMare", crop: [104,57,51,57], outline: [[0,43],[12,17],[40,0],[72,2],[96,25],[100,59],[79,85],[42,100],[25,85],[45,65],[17,69],[0,55]]),
        "cheese": .init(asset: "PizzaQuattroFormaggi", crop: [72,108,41,46], outline: [[0,30],[51,0],[100,27],[100,74],[52,100],[0,72]])
    ]
}

public struct PizzaSauceStyle: Encodable, Sendable {
    public let rgb: [Double]
    public let outlineRGB: [Double]
}
public enum PizzaSauces {
    public static let styles: [String: PizzaSauceStyle] = [
        "hollandaise": .init(rgb: [1, 0.94, 0.64], outlineRGB: [0.76, 0.58, 0.22]),
        "bbq": .init(rgb: [0.39, 0.14, 0.07], outlineRGB: [0.24, 0.08, 0.03]),
        "tomatoSauce": .init(rgb: [0.83, 0.18, 0.09], outlineRGB: [0.48, 0.10, 0.04]),
        "chiliSauce": .init(rgb: [0.95, 0.26, 0.07], outlineRGB: [0.60, 0.12, 0.03]),
        "yogurtSauce": .init(rgb: [0.98, 0.98, 0.93], outlineRGB: [0.72, 0.70, 0.54]),
        "pesto": .init(rgb: [0.29, 0.49, 0.13], outlineRGB: [0.16, 0.29, 0.06]),
        "garlic": .init(rgb: [1, 0.99, 0.93], outlineRGB: [0.73, 0.67, 0.50])
    ]
    // One move point followed by cubic Bézier control points. Deliberately uneven strokes.
    public static let drizzle: [[Double]] = [
        [26,19], [49,15], [69,23], [77,26],
        [94,33], [36,29], [22,37],
        [5,44], [69,41], [84,49],
        [97,58], [29,52], [18,61],
        [9,70], [66,63], [78,72],
        [86,80], [44,77], [34,83]
    ]
}
