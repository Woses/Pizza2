// Packages the generated artwork into Apple-required sizes; does not redesign it.
// Run on macOS: swift tools/GenerateIcon.swift
import AppKit

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let transparentURL = root.appendingPathComponent("Branding/Pizza2-Logo-transparent.png")
let opaqueURL = root.appendingPathComponent("Branding/Pizza2-Icon-opaque.png")
guard let transparent = NSImage(contentsOf: transparentURL), let opaque = NSImage(contentsOf: opaqueURL) else {
    fatalError("Both original PNGs must exist in Branding/ before exporting app icons.")
}
let assets = root.appendingPathComponent("Assets.xcassets")
let folder = assets.appendingPathComponent("AppIcon.appiconset")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
let info: [String: Any] = ["info": ["author": "xcode", "version": 1]]
try JSONSerialization.data(withJSONObject: info, options: .prettyPrinted).write(to: assets.appendingPathComponent("Contents.json"))

func render(_ image: NSImage, name: String, pixels: Int, alpha: Bool) throws {
    let alphaInfo = alpha ? CGImageAlphaInfo.premultipliedLast : CGImageAlphaInfo.noneSkipLast
    guard let bitmap = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8,
                                 bytesPerRow: pixels * 4, space: CGColorSpaceCreateDeviceRGB(),
                                 bitmapInfo: alphaInfo.rawValue) else { fatalError("Cannot create icon bitmap") }
    NSGraphicsContext.saveGraphicsState()
    let context = NSGraphicsContext(cgContext: bitmap, flipped: false)
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    context.cgContext.clear(CGRect(x: 0, y: 0, width: pixels, height: pixels))
    image.draw(in: NSRect(x: 0, y: 0, width: pixels, height: pixels), from: .zero,
               operation: .sourceOver, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()
    guard let cgImage = bitmap.makeImage() else { fatalError("Cannot export icon bitmap") }
    let rep = NSBitmapImageRep(cgImage: cgImage)
    try rep.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent(name))
}

var images: [[String: String]] = []
try render(opaque, name: "AppIcon-1024.png", pixels: 1024, alpha: false)
images.append(["idiom": "universal", "platform": "ios", "size": "1024x1024", "filename": "AppIcon-1024.png"])
let watchFolder = assets.appendingPathComponent("WatchAppIcon.appiconset")
try FileManager.default.createDirectory(at: watchFolder, withIntermediateDirectories: true)
try Data(contentsOf: folder.appendingPathComponent("AppIcon-1024.png")).write(to: watchFolder.appendingPathComponent("WatchIcon-1024.png"))
let watchContents: [String: Any] = ["images": [["idiom": "universal", "platform": "ios", "size": "1024x1024", "filename": "WatchIcon-1024.png"], ["idiom": "universal", "platform": "watchos", "size": "1024x1024", "filename": "WatchIcon-1024.png"]], "info": ["author": "xcode", "version": 1]]
try JSONSerialization.data(withJSONObject: watchContents, options: [.prettyPrinted, .sortedKeys]).write(to: watchFolder.appendingPathComponent("Contents.json"))
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = "AppIcon-mac-\(size)@\(scale)x.png"
        try render(transparent, name: name, pixels: size * scale, alpha: true)
        images.append(["idiom": "mac", "size": "\(size)x\(size)", "scale": "\(scale)x", "filename": name])
    }
}
let contents: [String: Any] = ["images": images, "info": ["author": "xcode", "version": 1]]
try JSONSerialization.data(withJSONObject: contents, options: [.prettyPrinted, .sortedKeys]).write(to: folder.appendingPathComponent("Contents.json"))
let logoFolder = assets.appendingPathComponent("PizzaLogo.imageset")
try FileManager.default.createDirectory(at: logoFolder, withIntermediateDirectories: true)
try Data(contentsOf: transparentURL).write(to: logoFolder.appendingPathComponent("PizzaLogo.png"))
let logo: [String: Any] = ["images": [["idiom": "universal", "filename": "PizzaLogo.png"]], "info": ["author": "xcode", "version": 1]]
try JSONSerialization.data(withJSONObject: logo, options: .prettyPrinted).write(to: logoFolder.appendingPathComponent("Contents.json"))
print("Packaged transparent Pizza² logo, transparent Mac icons, and opaque iPhone/Watch icon")
