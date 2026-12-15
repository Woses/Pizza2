// Native Finder background with decorative ingredients from the shared app catalog.
// Usage: swift tools/RenderInstallerBackground.swift /output/background.tiff version
import AppKit

guard CommandLine.arguments.count == 3 else {
    fatalError("Expected an output TIFF path and version")
}
let destination = URL(fileURLWithPath: CommandLine.arguments[1])
let version = CommandLine.arguments[2]
let width = 760
let height = 500
let cream = NSColor(calibratedRed: 0.995, green: 0.967, blue: 0.904, alpha: 1)
let ink = NSColor(calibratedRed: 0.24, green: 0.16, blue: 0.12, alpha: 1)
let muted = NSColor(calibratedRed: 0.43, green: 0.36, blue: 0.30, alpha: 1)
let tomato = NSColor(calibratedRed: 0.77, green: 0.20, blue: 0.12, alpha: 1)

struct IngredientCatalog: Decodable {
    struct Glyph: Decodable {
        struct Layer: Decodable {
            let path: String
            let fill: String
            let shade: String
            let stroke: String
            let width: Double
        }
        let layers: [Layer]
    }
    let ingredientGlyphs: [String: Glyph]
}
let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let ingredients = try JSONDecoder().decode(IngredientCatalog.self, from: Data(contentsOf: repo.appendingPathComponent("web/data/catalog.json"))).ingredientGlyphs

func color(_ hex: String) -> CGColor {
    let value = UInt32(hex.dropFirst(), radix: 16)!
    return CGColor(red: CGFloat(value >> 16 & 255) / 255, green: CGFloat(value >> 8 & 255) / 255, blue: CGFloat(value & 255) / 255, alpha: 1)
}
func ingredientPath(_ source: String) -> CGPath {
    let tokens = source.split(separator: " ")
    var index = 0
    let path = CGMutablePath()
    func point() -> CGPoint {
        let p = CGPoint(x: Double(tokens[index])!, y: Double(tokens[index + 1])!)
        index += 2
        return p
    }
    while index < tokens.count {
        let command = tokens[index]; index += 1
        switch command {
        case "M": path.move(to: point())
        case "L": path.addLine(to: point())
        case "Q": let c = point(), end = point(); path.addQuadCurve(to: end, control: c)
        case "C": let a = point(), b = point(), end = point(); path.addCurve(to: end, control1: a, control2: b)
        case "Z": path.closeSubpath()
        default: fatalError("Unsupported ingredient path command")
        }
    }
    return path
}
func ingredient(_ key: String, x: CGFloat, top: CGFloat, size: CGFloat, angle: CGFloat, opacity: CGFloat, in context: CGContext) {
    guard let glyph = ingredients[key] else { fatalError("Missing ingredient: \(key)") }
    context.saveGState()
    context.translateBy(x: x, y: CGFloat(height) - top)
    context.rotate(by: -angle * .pi / 180)
    context.scaleBy(x: size / 100, y: -size / 100)
    context.translateBy(x: -50, y: -50)
    context.setAlpha(opacity)
    context.beginTransparencyLayer(auxiliaryInfo: nil)
    for layer in glyph.layers {
        let path = ingredientPath(layer.path)
        if layer.fill != "none" {
            context.saveGState()
            context.addPath(path); context.clip(using: .evenOdd)
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [color(layer.fill), color(layer.shade)] as CFArray, locations: [0, 1])!
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 100, y: 100), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            context.restoreGState()
        }
        context.addPath(path)
        context.setStrokeColor(color(layer.stroke))
        context.setLineWidth(layer.width)
        context.setLineCap(.round); context.setLineJoin(.round)
        context.strokePath()
    }
    context.endTransparencyLayer()
    context.restoreGState()
}

func rect(_ x: CGFloat, _ top: CGFloat, _ w: CGFloat, _ h: CGFloat) -> NSRect {
    NSRect(x: x, y: CGFloat(height) - top - h, width: w, height: h)
}
func text(_ string: String, x: CGFloat, top: CGFloat, width: CGFloat, height: CGFloat,
          size: CGFloat, weight: NSFont.Weight = .regular, color: NSColor) {
    (string as NSString).draw(in: rect(x, top, width, height), withAttributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color
    ])
}
func render(scale: Int) -> NSBitmapImageRep {
    let bitmap = CGContext(data: nil, width: width * scale, height: height * scale,
                          bitsPerComponent: 8, bytesPerRow: width * scale * 4,
                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    bitmap.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: bitmap, flipped: false)
    cream.setFill()
    NSBezierPath(rect: rect(0, 0, CGFloat(width), CGFloat(height))).fill()

    // Quiet, fixed positions keep decorations away from text and draggable icons.
    let decorations: [(String, CGFloat, CGFloat, CGFloat, CGFloat)] = [
        ("basil", 21, 29, 42, -24), ("pepper", 535, 24, 33, 18),
        ("cheddar", 735, 34, 39, 20), ("cherryTomato", 715, 115, 36, -18),
        ("mussel", 26, 142, 35, -30), ("mozzarella", 523, 138, 29, 17),
        ("basil", 643, 141, 29, 32), ("corn", 315, 141, 25, -12),
        ("salmon", 25, 239, 39, -25), ("jalapeno", 735, 214, 37, 15),
        ("doner", 27, 345, 39, 24), ("artichoke", 736, 331, 41, -21),
        ("pepper", 94, 394, 27, 13), ("basil", 479, 393, 27, -32),
        ("parmesan", 670, 394, 28, 16), ("olive", 730, 447, 33, 25),
        ("cherryTomato", 25, 483, 28, -21)
    ]
    for (key, x, top, size, angle) in decorations {
        ingredient(key, x: x, top: top, size: size, angle: angle, opacity: 0.28, in: bitmap)
    }

    text("Pizza² installieren", x: 48, top: 37, width: 490, height: 45, size: 34, weight: .bold, color: ink)
    text("Zieh die App in deinen Programme-Ordner.", x: 49, top: 96, width: 660, height: 26, size: 17, color: muted)
    NSColor(calibratedRed: 0.77, green: 0.20, blue: 0.12, alpha: 0.08).setFill()
    NSBezierPath(roundedRect: rect(574, 46, 138, 27), xRadius: 13, yRadius: 13).fill()
    text("VORABVERSION", x: 590, top: 52, width: 119, height: 17, size: 11, weight: .semibold, color: tomato)

    NSColor.white.setFill()
    NSBezierPath(roundedRect: rect(64, 158, 632, 222), xRadius: 28, yRadius: 28).fill()
    NSColor(calibratedRed: 0.96, green: 0.92, blue: 0.83, alpha: 1).setFill()
    for x in [CGFloat(200), CGFloat(560)] {
        NSBezierPath(ovalIn: rect(x - 88, 166, 176, 176)).fill()
    }
    // The Finder supplies the real, draggable app and Applications icons at these centers.
    let arrow = NSBezierPath()
    arrow.move(to: NSPoint(x: 323, y: 246))
    arrow.line(to: NSPoint(x: 431, y: 246))
    arrow.lineWidth = 7
    arrow.lineCapStyle = .round
    tomato.setStroke()
    arrow.stroke()
    let head = NSBezierPath()
    head.move(to: NSPoint(x: 445, y: 246))
    head.line(to: NSPoint(x: 422, y: 263))
    head.line(to: NSPoint(x: 422, y: 229))
    head.close()
    tomato.setFill()
    head.fill()

    text("Danach auswerfen und Pizza² aus Programme starten.", x: 48, top: 410, width: 670, height: 22, size: 14, weight: .medium, color: ink)
    text("macOS 14+ · Intel & Apple Silicon · v\(version)", x: 48, top: 438, width: 670, height: 18, size: 12, color: muted)
    text("Start blockiert? Datenschutz & Sicherheit → Dennoch öffnen.", x: 48, top: 464, width: 670, height: 20, size: 12, color: muted)
    NSGraphicsContext.restoreGraphicsState()
    let rep = NSBitmapImageRep(cgImage: bitmap.makeImage()!)
    rep.size = NSSize(width: width, height: height)
    return rep
}

let reps = [render(scale: 1), render(scale: 2)]
try FileManager.default.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
let data = NSBitmapImageRep.representationOfImageReps(in: reps, using: .tiff, properties: [:])!
try data.write(to: destination)
try reps[1].representation(using: .png, properties: [:])!.write(to: destination.deletingPathExtension().appendingPathExtension("png"))
print("Rendered 760 × 500 Finder background with Retina representation")
