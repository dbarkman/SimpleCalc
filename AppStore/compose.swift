import AppKit

// Usage: swift compose.swift <window.png> <out.png> <headline> <subhead>
let args = CommandLine.arguments
let window = NSImage(contentsOfFile: args[1])!
let outPath = args[2], headline = args[3], subhead = args[4]

let W = 2880, H = 1800
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: W, height: H)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

// Background: warm mesa gradient.
NSGradient(colors: [NSColor(red: 0.42, green: 0.16, blue: 0.10, alpha: 1),
                    NSColor(red: 0.12, green: 0.07, blue: 0.08, alpha: 1)])!
    .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -90)

func draw(_ text: String, size: CGFloat, weight: NSFont.Weight, alpha: CGFloat, centerY: CGFloat) {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: NSColor.white.withAlphaComponent(alpha),
    ]
    let s = NSAttributedString(string: text, attributes: attrs)
    let sz = s.size()
    s.draw(at: NSPoint(x: (CGFloat(W) - sz.width) / 2, y: centerY - sz.height / 2))
}
draw(headline, size: 120, weight: .bold, alpha: 1, centerY: CGFloat(H) - 190)
draw(subhead, size: 60, weight: .regular, alpha: 0.75, centerY: CGFloat(H) - 320)

// Window at 1:1 pixels, bottom-aligned with a soft shadow.
let px = window.representations.first!
let ww = CGFloat(px.pixelsWide), wh = CGFloat(px.pixelsHigh)
let rect = NSRect(x: (CGFloat(W) - ww) / 2, y: 90, width: ww, height: wh)
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.55)
shadow.shadowBlurRadius = 60
shadow.shadowOffset = NSSize(width: 0, height: -20)
shadow.set()
window.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1)

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: outPath))
print("wrote \(outPath)")
