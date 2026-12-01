// Renders Assets/AppIcon.png (1024×1024) from Assets/background.jpg.
// Run: swift Tools/MakeIcon.swift   (build.sh turns the PNG into AppIcon.icns)
import AppKit

let S: CGFloat = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

// macOS icon grid: 824pt body centred in 1024, ~185pt corner radius, soft drop shadow.
let body = NSRect(x: 100, y: 100, width: 824, height: 824)
let shape = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: NSColor.black.withAlphaComponent(0.45).cgColor)
NSColor.black.setFill(); shape.fill()
ctx.restoreGState()

ctx.saveGState()
shape.addClip()

// Starfield, scaled to fill the body.
if let bg = NSImage(contentsOfFile: "Assets/background.jpg") {
    let scale = max(body.width / bg.size.width, body.height / bg.size.height)
    let w = bg.size.width * scale, h = bg.size.height * scale
    bg.draw(in: NSRect(x: body.midX - w / 2, y: body.midY - h / 2, width: w, height: h))
}
NSGradient(colors: [NSColor.black.withAlphaComponent(0.25), NSColor.black.withAlphaComponent(0.55)])!
    .draw(in: body, angle: -90)

// Paper tape: a cream strip feeding in from the top, torn at the bottom, slightly tilted.
ctx.saveGState()
ctx.translateBy(x: 512, y: 600)
ctx.rotate(by: -0.07)
let tw: CGFloat = 330, top: CGFloat = 360, bottom: CGFloat = -190
let tape = NSBezierPath()
tape.move(to: NSPoint(x: -tw / 2, y: top))
tape.line(to: NSPoint(x: tw / 2, y: top))
tape.line(to: NSPoint(x: tw / 2, y: bottom))
let teeth = 11
for i in 1...teeth {                        // zig-zag torn edge
    let x = tw / 2 - tw * CGFloat(i) / CGFloat(teeth)
    tape.line(to: NSPoint(x: x, y: bottom + (i % 2 == 0 ? 0 : -16)))
}
tape.close()
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: NSColor.black.withAlphaComponent(0.5).cgColor)
NSColor(red: 0.97, green: 0.95, blue: 0.88, alpha: 1).setFill(); tape.fill()
ctx.restoreGState()

func line(_ s: String, y: CGFloat, size: CGFloat, weight: NSFont.Weight, alpha: CGFloat) {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.monospacedSystemFont(ofSize: size, weight: weight),
        .foregroundColor: NSColor.black.withAlphaComponent(alpha)]
    let str = NSAttributedString(string: s, attributes: attrs)
    str.draw(at: NSPoint(x: tw / 2 - 34 - str.size().width, y: y))
}
func rule(_ y: CGFloat) {
    NSColor.black.withAlphaComponent(0.12).setFill()
    NSRect(x: -tw / 2 + 24, y: y, width: tw - 48, height: 3).fill()
}
line("12×4", y: 240, size: 50, weight: .regular, alpha: 0.42)
line("=48",  y: 178, size: 62, weight: .semibold, alpha: 0.85)
rule(160)
line("48+2", y: 70,  size: 50, weight: .regular, alpha: 0.42)
line("=50",  y: 8,   size: 62, weight: .semibold, alpha: 0.85)
rule(-10)
ctx.restoreGState()

// Orange "=" key, bottom right, overlapping the tape.
let key = NSRect(x: 590, y: 168, width: 230, height: 230)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 20, color: NSColor.black.withAlphaComponent(0.55).cgColor)
NSColor.orange.setFill(); NSBezierPath(roundedRect: key, xRadius: 58, yRadius: 58).fill()
ctx.restoreGState()
NSColor.black.withAlphaComponent(0.85).setFill()
for dy in [-30.0, 30.0] {
    NSBezierPath(roundedRect: NSRect(x: key.midX - 62, y: key.midY + dy - 14, width: 124, height: 28),
                 xRadius: 14, yRadius: 14).fill()
}

ctx.restoreGState()
// Hairline highlight around the body edge.
NSColor.white.withAlphaComponent(0.14).setStroke()
let edge = NSBezierPath(roundedRect: body.insetBy(dx: 1.5, dy: 1.5), xRadius: 184, yRadius: 184)
edge.lineWidth = 3; edge.stroke()

NSGraphicsContext.current = nil
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "Assets/AppIcon.png"))
print("Wrote Assets/AppIcon.png")
