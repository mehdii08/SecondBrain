import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let sourceURL = root.appendingPathComponent("assets/branding/second_brain_icon.png")
guard let source = CGImageSourceCreateWithURL(sourceURL as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
else {
  fatalError("Could not load icon source at \(sourceURL.path)")
}

func exportPNG(size: Int, relativePath: String) throws {
  let destinationURL = root.appendingPathComponent(relativePath)
  try FileManager.default.createDirectory(
    at: destinationURL.deletingLastPathComponent(),
    withIntermediateDirectories: true
  )

  let bitmapInfo = CGBitmapInfo.byteOrder32Big.union(
    CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
  )
  guard let context = CGContext(
    data: nil,
    width: size,
    height: size,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: bitmapInfo.rawValue
  ) else {
    fatalError("Could not create a \(size)px render context")
  }

  context.interpolationQuality = .high
  context.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))
  guard let rendered = context.makeImage(),
        let destination = CGImageDestinationCreateWithURL(
          destinationURL as CFURL,
          UTType.png.identifier as CFString,
          1,
          nil
        )
  else {
    fatalError("Could not encode \(destinationURL.path)")
  }
  CGImageDestinationAddImage(destination, rendered, nil)
  guard CGImageDestinationFinalize(destination) else {
    fatalError("Could not finish writing \(destinationURL.path)")
  }
}

let webIcons = [
  (64, "web/favicon.png"),
  (192, "web/icons/Icon-192.png"),
  (512, "web/icons/Icon-512.png"),
  (192, "web/icons/Icon-maskable-192.png"),
  (512, "web/icons/Icon-maskable-512.png"),
]
for (size, path) in webIcons {
  try exportPNG(size: size, relativePath: path)
}

let androidDensities = [
  ("mdpi", 48, 108),
  ("hdpi", 72, 162),
  ("xhdpi", 96, 216),
  ("xxhdpi", 144, 324),
  ("xxxhdpi", 192, 432),
]
for (density, legacySize, adaptiveSize) in androidDensities {
  let directory = "android/app/src/main/res/mipmap-\(density)"
  try exportPNG(size: legacySize, relativePath: "\(directory)/ic_launcher.png")
  try exportPNG(size: legacySize, relativePath: "\(directory)/ic_launcher_round.png")
  try exportPNG(
    size: adaptiveSize,
    relativePath: "\(directory)/ic_launcher_foreground.png"
  )
}

print("Generated web, PWA, and Android launcher icons from \(sourceURL.path)")
