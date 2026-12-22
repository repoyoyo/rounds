// Square, solid versions of the app icon: phones round the corners themselves. Usage: icons.swift <icon.png> <folder>
import AppKit
let src = NSImage(contentsOfFile: CommandLine.arguments[1])!.cgImage(forProposedRect: nil, context: nil, hints: nil)!
for (name, size, crop) in [("icon-192", 192, 780.0), ("icon-512", 512, 780.0), ("apple-touch-icon", 180, 780.0), ("icon-mask", 512, 1024.0)] {
  let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
  c.setFillColor(CGColor(srgbRed: 24/255, green: 26/255, blue: 38/255, alpha: 1)); c.fill(CGRect(x: 0, y: 0, width: size, height: size))
  c.interpolationQuality = .high; let z = Double(size) / crop, w = 1024 * z, o = (Double(size) - w) / 2
  c.draw(src, in: CGRect(x: o, y: o, width: w, height: w))
  try! NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[2] + "/" + name + ".png"))
}
