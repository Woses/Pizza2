// Native, deterministic Finder background; only text, shapes and an arrow.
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
