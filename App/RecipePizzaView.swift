import SwiftUI
import PizzaCore

private struct IngredientGlyphPath: Shape {
    let source: String
    func path(in rect: CGRect) -> Path {
        let tokens = source.split(separator: " ")
        var index = 0
        func point() -> CGPoint {
            let x = Double(tokens[index]) ?? 0, y = Double(tokens[index + 1]) ?? 0
            index += 2
            return CGPoint(x: x / 100 * rect.width, y: y / 100 * rect.height)
        }
        return Path { path in
            while index < tokens.count {
                let command = tokens[index]; index += 1
                switch command {
                case "M": path.move(to: point())
                case "L": path.addLine(to: point())
                case "Q":
                    let control = point(), end = point()
                    path.addQuadCurve(to: end, control: control)
                case "C":
                    let c1 = point(), c2 = point(), end = point()
                    path.addCurve(to: end, control1: c1, control2: c2)
                case "Z": path.closeSubpath()
                default: return
                }
            }
        }
    }
}
private struct IngredientGlyphView: View {
    let glyph: PizzaIngredientGlyph
    private func color(_ hex: String) -> Color {
        let value = UInt32(hex.dropFirst(), radix: 16) ?? 0
        return Color(red: Double(value >> 16 & 255) / 255, green: Double(value >> 8 & 255) / 255, blue: Double(value & 255) / 255)
    }
    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            ZStack {
                ForEach(Array(glyph.layers.enumerated()), id: \.offset) { _, layer in
                    let shape = IngredientGlyphPath(source: layer.path)
                    if layer.fill != "none" {
                        shape.fill(LinearGradient(colors: [color(layer.fill), color(layer.shade)], startPoint: .topLeading, endPoint: .bottomTrailing), style: FillStyle(eoFill: true))
                    }
                    shape.stroke(color(layer.stroke), style: StrokeStyle(lineWidth: size * layer.width / 100, lineCap: .round, lineJoin: .round))
                }
            }.frame(width: size, height: size).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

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
            } else if let glyph = PizzaIngredientGlyphs.items[PizzaIngredients.key(name)] {
                IngredientGlyphView(glyph: glyph)
            } else if let art = PizzaIngredientArt.items[PizzaIngredients.key(name)] {
                let c = art.crop, scale = min(proxy.size.width / c[2], proxy.size.height / c[3])
                Image(art.asset).resizable().frame(width: 320 * scale, height: 320 * scale)
                    .offset(x: -c[0] * scale, y: -c[1] * scale)
                    .frame(width: c[2] * scale, height: c[3] * scale, alignment: .topLeading)
                    .mask(IngredientOutline(points: art.outline))
                    .frame(width: proxy.size.width, height: proxy.size.height)
            } else {
                Image(systemName: "leaf.fill").resizable().scaledToFit().foregroundStyle(PizzaTheme.tomato).padding(5)
            }
        }.accessibilityHidden(true)
    }
}
struct PizzaArtworkView: View {
    let variety: String
    let size: CGFloat

    var body: some View {
        let bounds = PizzaCatalog.artworkBounds(for: variety)
        let imageWidth = size * CGFloat(bounds.sourceSize / bounds.width)
        let imageHeight = size * CGFloat(bounds.sourceSize / bounds.height)
        Image(PizzaCatalog.artwork(for: variety)).resizable().interpolation(.high)
            .frame(width: imageWidth, height: imageHeight)
            .offset(x: -size * CGFloat(bounds.minX / bounds.width), y: -size * CGFloat(bounds.minY / bounds.height))
            .frame(width: size, height: size, alignment: .topLeading)
            .accessibilityHidden(true)
    }
}

struct RecipePizzaView: View {
    let ingredients: [String]
    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle().fill(Color(red: 0.96, green: 0.66, blue: 0.27))
                Circle().strokeBorder(Color(red: 0.42, green: 0.22, blue: 0.10), lineWidth: size * 0.025)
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
