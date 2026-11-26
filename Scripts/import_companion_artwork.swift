// Pack the generated 2×2 sheet into four transparent asset catalog images.
// Usage: swift Scripts/import_companion_artwork.swift /path/to/generated-sheet.png
import AppKit
import ImageIO
import UniformTypeIdentifiers

let arguments = CommandLine.arguments
precondition(arguments.count == 2, "Supply the generated 2×2 PNG sheet")
let sourceURL = URL(fileURLWithPath: arguments[1])
guard let source = CGImageSourceCreateWithURL(sourceURL as CFURL, nil),
      let sheet = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
    fatalError("Cannot decode sprite sheet")
}
let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
for (index, name) in ["goose", "donkey", "dog", "cat"].enumerated() {
    let column = index % 2, row = index / 2
    let x0 = column * sheet.width / 2, x1 = (column + 1) * sheet.width / 2
    let y0 = row * sheet.height / 2, y1 = (row + 1) * sheet.height / 2
    // A transparent gutter excludes stray pixels from the upper row of the generated sheet.
    let topInset = row == 1 ? 12 : 0
    guard let cell = sheet.cropping(to: CGRect(x: x0, y: y0 + topInset, width: x1-x0, height: y1-y0-topInset)),
          let context = CGContext(data: nil, width: 512, height: 512, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
        fatalError("Cannot pack \(name)")
    }
    let scale = min(512 / CGFloat(cell.width), 512 / CGFloat(cell.height))
    let width = CGFloat(cell.width) * scale, height = CGFloat(cell.height) * scale
    context.interpolationQuality = .high
    context.draw(cell, in: CGRect(x: (512-width)/2, y: (512-height)/2, width: width, height: height))
    let folder = root.appendingPathComponent("Assets.xcassets/Animal-\(name).imageset")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let url = folder.appendingPathComponent("Animal-\(name).png")
    guard let image = context.makeImage(),
          let output = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fatalError("Cannot encode \(name)")
    }
    CGImageDestinationAddImage(output, image, nil)
    precondition(CGImageDestinationFinalize(output))
    let metadata: [String: Any] = ["images": [["filename": url.lastPathComponent, "idiom": "universal"]],
                                   "info": ["author": "xcode", "version": 1]]
    try JSONSerialization.data(withJSONObject: metadata, options: [.prettyPrinted, .sortedKeys])
        .write(to: folder.appendingPathComponent("Contents.json"))
    print("Packed \(name): 512×512 RGBA")
}
