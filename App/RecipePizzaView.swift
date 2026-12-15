import SwiftUI
import PizzaCore

private struct IngredientOutline: Shape {
    let points: [[Double]]
    func path(in rect: CGRect) -> Path {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: CGPoint(x: first[0] / 100 * rect.width, y: first[1] / 100 * rect.height))
            for point in points.dropFirst() { path.addLine(to: CGPoint(x: point[0] / 100 * rect.width, y: point[1] / 100 * rect.height)) }
            path.closeSubpath()
        }
    }
}
private struct SaucePath: Shape {
    func path(in rect: CGRect) -> Path {
        let points = PizzaSauces.drizzle.map { CGPoint(x: $0[0] / 100 * rect.width, y: $0[1] / 100 * rect.height) }
        return Path { path in
            guard let first = points.first else { return }
            path.move(to: first)
            for i in stride(from: 1, to: points.count - 2, by: 3) { path.addCurve(to: points[i + 2], control1: points[i], control2: points[i + 1]) }
        }
    }
}
private struct SauceDrizzle: View {
    let key: String
    var body: some View {
        GeometryReader { proxy in
            if let style = PizzaSauces.styles[key] {
                let size = min(proxy.size.width, proxy.size.height)
                ZStack {
                    SaucePath().stroke(Color(red: style.outlineRGB[0], green: style.outlineRGB[1], blue: style.outlineRGB[2]), style: StrokeStyle(lineWidth: size * 0.032, lineCap: .round, lineJoin: .round))
                    SaucePath().stroke(Color(red: style.rgb[0], green: style.rgb[1], blue: style.rgb[2]), style: StrokeStyle(lineWidth: size * 0.022, lineCap: .round, lineJoin: .round))
                }
            }
        }
    }
}
struct IngredientSymbol: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            if PizzaSauces.styles[PizzaIngredients.key(name)] != nil {
                SauceDrizzle(key: PizzaIngredients.key(name)).background(Color(red: 1, green: 0.87, blue: 0.55), in: RoundedRectangle(cornerRadius: 5))
            } else if ["egg", "friedEgg"].contains(PizzaIngredients.key(name)) {
                ZStack {
                    Ellipse().fill(Color(red: 1, green: 0.96, blue: 0.84)).overlay(Ellipse().stroke(Color.brown, lineWidth: 1))
                    if PizzaIngredients.key(name) == "friedEgg" { Circle().fill(Color.orange).padding(7) }
                }.padding(3)
            } else if let art = PizzaIngredientArt.items[PizzaIngredients.key(name) == "basil" ? "spinach" : ["gorgonzola", "mozzarella", "feta", "parmesan", "cheddar"].contains(PizzaIngredients.key(name)) ? "cheese" : PizzaIngredients.key(name)] {
                let c = art.crop, scale = min(proxy.size.width / c[2], proxy.size.height / c[3])
                Image(art.asset).resizable().frame(width: 320 * scale, height: 320 * scale)
                    .offset(x: -c[0] * scale, y: -c[1] * scale)
                    .frame(width: c[2] * scale, height: c[3] * scale, alignment: .topLeading)
                    .mask(IngredientOutline(points: art.outline))
                    .frame(width: proxy.size.width, height: proxy.size.height)
            } else if PizzaIngredients.key(name) == "corn" {
                HStack(spacing: 1) { ForEach(0..<3) { _ in Capsule().fill(Color.yellow).overlay(Capsule().stroke(Color.brown, lineWidth: 1)) } }.padding(4)
            } else {
                Image(systemName: "leaf.fill").resizable().scaledToFit().foregroundStyle(PizzaTheme.tomato).padding(5)
            }
        }.accessibilityHidden(true)
    }
}
struct RecipePizzaView: View {
    let ingredients: [String]
    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle().fill(Color(red: 0.96, green: 0.66, blue: 0.27))
                Circle().stroke(Color(red: 0.42, green: 0.22, blue: 0.10), lineWidth: size * 0.025)
                Circle().fill(Color(red: 0.84, green: 0.27, blue: 0.13)).padding(size * 0.065)
                Circle().fill(Color(red: 1, green: 0.85, blue: 0.43)).padding(size * 0.09)
                ForEach(0..<4) { i in
                    Rectangle().fill(Color(red: 0.42, green: 0.22, blue: 0.10)).frame(width: size * 0.009, height: size * 0.97).rotationEffect(.degrees(Double(i) * 45))
                }
                let names = Array(ingredients.filter { PizzaSauces.styles[PizzaIngredients.key($0)] == nil }.prefix(50))
                ForEach(0..<(names.isEmpty ? 0 : max(8, names.count)), id: \.self) { i in
                    let angle = Double(i) * 2.3999632297, radius = size * (i % 3 == 0 ? 0.17 : 0.32)
                    IngredientSymbol(name: names[i % names.count]).frame(width: size * 0.17, height: size * 0.17)
                        .rotationEffect(.degrees(Double(i % 5) * 16 - 24))
                        .offset(x: cos(angle) * radius, y: sin(angle) * radius)
                }
                let sauces = ingredients.filter { PizzaSauces.styles[PizzaIngredients.key($0)] != nil }
                ForEach(Array(sauces.enumerated()), id: \.offset) { index, sauce in
                    SauceDrizzle(key: PizzaIngredients.key(sauce)).rotationEffect(.degrees(Double(index) * 13 - 5))
                        .mask(Circle().padding(size * 0.10))
                }
            }.frame(width: size, height: size).frame(maxWidth: .infinity, maxHeight: .infinity)
        }.accessibilityLabel("Selbst zusammengestellte Pizza")
    }
}
